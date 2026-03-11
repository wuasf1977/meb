<?php
// +----------------------------------------------------------------------
// | CRMEB [ CRMEB赋能开发者，助力企业发展 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2016~2026 https://www.crmeb.com All rights reserved.
// +----------------------------------------------------------------------
// | Licensed CRMEB并不是自由软件，未经许可不能去掉CRMEB相关版权
// +----------------------------------------------------------------------
// | Author: CRMEB Team <admin@crmeb.com>
// +----------------------------------------------------------------------

namespace app\services\order;


use app\dao\order\StoreOrderDao;
use app\dao\order\StoreOrderWriteoffDao;
use app\jobs\store\StaffFinanceJob;
use app\jobs\store\StoreFinanceJob;
use app\services\BaseServices;
use app\services\message\service\StoreServiceServices;
use app\services\pay\PayServices;
use app\services\store\DeliveryServiceServices;
use app\services\store\SystemStoreServices;
use app\services\store\SystemStoreStaffServices;
use app\services\supplier\SystemSupplierServices;
use app\services\system\admin\SystemAdminServices;
use app\services\user\UserServices;
use think\exception\ValidateException;

/**
 * 核销订单
 * Class StoreOrderWriteOffServices
 * @package app\sservices\order
 * @mixin StoreOrderDao
 */
class StoreOrderWriteOffServices extends BaseServices
{
    protected $orderDao;

    /**
     * 构造方法
     * @param StoreOrderWriteoffDao $dao
     * @param StoreOrderDao $orderDao
     */
    public function __construct(StoreOrderWriteoffDao $dao, StoreOrderDao $orderDao)
    {
        $this->dao = $dao;
        $this->orderDao = $orderDao;
    }

    /**
     * 获取核销列表
     * @param $where
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function writeOffList($where)
    {
        [$page, $limit] = $this->getPageValue();

        $list = $this->dao->getList($where, '*', $page, $limit, [
            'userInfo',
            'staffInfo',
            'orderInfo' => function ($query) {
                $query->field('id,order_id,pay_type');
            },
            'cartInfo' => function ($query) {
                $query->field('id,cart_info');
            },
        ]);
        $count = $this->dao->count($where);
        if ($list) {
            $supplierIds = $storeIds = [];
            foreach ($list as $value) {
                switch ($value['type']) {
                    case 0:
                        break;
                    case 1://门店
                        $storeIds[] = $value['relation_id'];
                        break;
                    case 2://供应商
                        $supplierIds[] = $value['relation_id'];
                        break;
                }
            }
            $supplierIds = array_unique($supplierIds);
            $storeIds = array_unique($storeIds);
            $supplierList = $storeList = [];
            if ($supplierIds) {
                /** @var SystemSupplierServices $supplierServices */
                $supplierServices = app()->make(SystemSupplierServices::class);
                $supplierList = $supplierServices->getColumn([['id', 'in', $supplierIds], ['is_del', '=', 0]], 'id,supplier_name', 'id');
            }
            if ($storeIds) {
                /** @var SystemStoreServices $storeServices */
                $storeServices = app()->make(SystemStoreServices::class);
                $storeList = $storeServices->getColumn([['id', 'in', $storeIds], ['is_del', '=', 0]], 'id,name', 'id');
            }
            $systemPayType = PayServices::PAY_TYPE;
            foreach ($list as &$item) {
                $cartInfo = $item['cartInfo'] ?? [];
                $cartInfo = is_string($cartInfo['cart_info']) ? json_decode($cartInfo['cart_info'], true) : $cartInfo['cart_info'];
                $item['productInfo'] = $cartInfo['productInfo'] ?? [];
                $orderInfo = $item['orderInfo'] ?? [];
                $item['order_id'] = $orderInfo['order_id'] ?? '';
                $item['pay_type'] = $orderInfo['pay_type'] ?? '';
                $item['pay_type_name'] = $systemPayType[$item['pay_type']] ?? '其他支付';
                $item['plate_name'] = '平台';
                switch ($item['type']) {
                    case 0:
                        $item['plate_name'] = '平台';
                        break;
                    case 1://门店
                        $item['plate_name'] = '门店：' . ($storeList[$item['relation_id']]['name'] ?? '');
                        break;
                    case 2://供应商
                        $item['plate_name'] = '供应商：' . ($supplierList[$item['relation_id']]['supplier_name'] ?? '');
                        break;
                }
            }
        }

        return compact('list', 'count');
    }

    /**
     * 保存核销记录
     * @param int $oid
     * @param array $cartIds
     * @param array $data
     * @param array $orderInfo
     * @param array $cartInfo
     * @return bool
     */
    public function saveWriteOff(int $oid, int $reservation_oid = 0, array $cartIds = [], array $data = [], array $orderInfo = [], array $cartInfo = [])
    {
        if (!$oid) {
            throw new ValidateException('缺少核销订单信息');
        }
        if (!$orderInfo) {
            /** @var StoreOrderServices $storeOrderServices */
            $storeOrderServices = app()->make(StoreOrderServices::class);
            $orderInfo = $storeOrderServices->get($oid);
        }
        if (!$orderInfo) {
            throw new ValidateException('核销订单不存在');
        }
        $orderInfo = is_object($orderInfo) ? $orderInfo->toArray() : $orderInfo;
        $reservationOrderInfo = [];
        if ($reservation_oid) {//核销的预约单
            /** @var StoreReservationOrderServices $reservationOrderServices */
            $reservationOrderServices = app()->make(StoreReservationOrderServices::class);
            $reservationOrderInfo = $reservationOrderServices->get($reservation_oid);
            if (!$reservationOrderInfo) {
                throw new ValidateException('核销预约单不存在');
            }
            $reservationOrderInfo = $reservationOrderInfo->toArray();
            $writeOffInfo = $this->dao->get(['oid' => $oid, 'reservation_oid' => $reservation_oid], ['id']);
            if ($writeOffInfo) {//预约单已生成核销记录
                return true;
            }
        }
        if (!$cartInfo) {
            $where = [];
            /** @var StoreOrderCartInfoServices $cartInfoServices */
            $cartInfoServices = app()->make(StoreOrderCartInfoServices::class);
            if ($cartIds) {//商城存在部分核销
                $ids = array_unique(array_column($cartIds, 'cart_id'));
                $cartIds = array_combine($ids, $cartIds);
                //订单下原商品信息
                if ($orderInfo['type'] == 11) {
                    $where['cart_type'] = 2;
                }
                $cartInfo = $cartInfoServices->getCartColunm(['oid' => $orderInfo['id'], 'cart_id' => $ids] + $where, '*', 'cart_id');
            } else {//整单核销
                if ($orderInfo['type'] == 11) {
                    $where['is_card'] = '';
                }
                $cartInfo = $cartInfoServices->getCartColunm(['oid' => $orderInfo['id']] + $where, '*', 'cart_id');
            }
        }

        $writeOffDataAll = [];
        $writeOffData = ['uid' => $orderInfo['uid'], 'oid' => $oid, 'reservation_oid' => $reservation_oid, 'writeoff_code' => $reservationOrderInfo['verify_code'] ?? $orderInfo['verify_code'], 'add_time' => time()];
        foreach ($cartInfo as $cart) {
            $write = $cartIds[$cart['cart_id']] ?? [];
            if (!$cartIds || $write) {
                $writeOffData['order_cart_id'] = $cart['id'];
                $writeOffData['writeoff_num'] = $write['cart_num'] ?? $cart['cart_num'];
                $writeOffData['type'] = $cart['type'];
                $writeOffData['relation_id'] = $data['store_id'] ?? $cart['relation_id'] ?? 0;
                $writeOffData['product_id'] = $cart['product_id'];
                $writeOffData['product_type'] = $cart['product_type'];
				$unit_price = bcdiv((string)$cart['pay_price'], (string)$cart['write_times'], 2);
				$writeOffData['writeoff_price'] = (float)bcmul((string)$unit_price, (string)$writeOffData['writeoff_num'], 2);
                $writeOffData['staff_id'] = $data['staff_id'] ?? 0;
                $writeOffData['service_type'] = $data['service_type'] ?? 0;
                $writeOffDataAll[] = $writeOffData;
            }
        }
        if ($writeOffDataAll) {
            $this->dao->saveAll($writeOffDataAll);
        }
        //店员核销给店员写入业绩
        if (isset($data['staff_id']) && $data['staff_id'] && isset($data['price']) && $data['price']) {
            $orderInfo['staff_id'] = $data['staff_id'];
            StaffFinanceJob::dispatch([$orderInfo, 6, $data['price']]);
        }
        if (isset($data['price']) && $data['price']) {
            if(isset($data['staff_id']) && $data['staff_id']) {
                $orderInfo['staff_id'] = $data['staff_id'];
            }
            if(isset($data['store_id']) && $data['store_id']) {
                $orderInfo['store_id'] = $data['store_id'];
            }
            //分配门店账单流水
            StoreFinanceJob::dispatch([$orderInfo, 8, $data['price']]);
        }
        return true;
    }

    /**核销记录
     * @param array $where
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function userOrderWriteOffRecords(array $where = [], int $product_type = 0)
    {
        [$page, $limit] = $this->getPageValue();
        $count = 0;
        $times = [];
        /** @var StoreServiceServices $serviceServices */
        $serviceServices = app()->make(StoreServiceServices::class);
        /** @var SystemAdminServices $adminServices */
        $adminServices = app()->make(SystemAdminServices::class);
        /** @var DeliveryServiceServices $deliverServiceServices */
        $deliverServiceServices = app()->make(DeliveryServiceServices::class);
        /** @var SystemStoreServices $storeServices */
        $storeServices = app()->make(SystemStoreServices::class);
        /** @var SystemStoreStaffServices $storeStaffServices */
        $storeStaffServices = app()->make(SystemStoreStaffServices::class);
        $info = [];
        $with = ['cartInfo'];
        if ($product_type == 4) {
            $where = $where + ['product_type' => 4];
            $with = [];
        }
        $list = $this->dao->getList($where, '*', $page, $limit,$with);
        if($product_type != 4) {
            $count = $this->dao->count($where);
        }
        if ($list) {
            foreach ($list as &$item) {
                $item['time_key'] = $item['time'] = $item['add_time'] ? date('Y-m-d H:i', (int)$item['add_time']) : '';
                $item['add_time'] = $item['add_time'] ? date('Y-m-d H:i', (int)$item['add_time']) : '';
                if($product_type != 4) {
                    $value = is_string($item['cartInfo']['cart_info']) ? json_decode($item['cartInfo']['cart_info'], true) : $item['cartInfo']['cart_info'];
                    $value['productInfo']['store_name'] = $value['productInfo']['store_name'] ?? '';
//                    $value['productInfo']['store_name'] = substrUTf8($value['productInfo']['store_name'], 10, 'UTF-8', '');
                    $item['cartInfo'] = $value;
                    switch ($item['service_type']) {
                        case 1:
                            $service = $serviceServices->getOne(['uid' => $item['staff_id'], 'status' => 1, 'is_del' => 0]);
                            $info['name'] = sys_config('site_name');
                            $info['staff'] = $service ? $service['nickname'] : '客服核销';
                            break;
                        case 2:
                            $admin = $adminServices->get($item['staff_id']);
                            $info['name'] = sys_config('site_name');
                            $info['staff'] = $admin ? $admin['account'] : '管理员核销';
                            break;
                        case 3:
                            $deliver = $deliverServiceServices->get($item['staff_id']);
                            $info['name'] = sys_config('site_name');
                            if ($deliver && $deliver['type'] == 1 && $deliver['relation_id']) {
                                $store = $storeServices->get($deliver['relation_id']);
                                $info['name'] = $store ? $store['name'] : sys_config('site_name');
                                $item['relation_id'] = $deliver['relation_id'];
                            }
                            $info['staff'] = $deliver ? $deliver['nickname'] : '客服核销';
                            break;
                        default:
                            $store = $storeServices->get($item['relation_id']);
                            $staffInfo = $storeStaffServices->getOne(['id' => $item['staff_id'], 'is_del' => 0]);
                            $info['name'] = $store ? $store['name'] : sys_config('site_name');
                            $info['staff'] = $staffInfo ? $staffInfo['staff_name'] : '客服核销';
                    }
                    $item['storeInfo'] = $info;
                }
            }
            if($product_type != 4) {
                $times = array_merge(array_unique(array_column($list, 'time_key')));
            }
        }
        return ['count' => $count, 'list' => $list, 'time' => $times];
    }

    /**
     * 订单详情获取核销记录
     * @param array $where
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getOrderWriteOffRecords(array $where = [])
    {
        $list = $this->dao->getList($where, '*', 0, 0, ['cartInfo']);
        if ($list) {
            /** @var StoreOrderCartInfoServices $cartInfoServices */
            $cartInfoServices = app()->make(StoreOrderCartInfoServices::class);
            /** @var StoreServiceServices $serviceServices */
            $serviceServices = app()->make(StoreServiceServices::class);
            /** @var SystemAdminServices $adminServices */
            $adminServices = app()->make(SystemAdminServices::class);
            /** @var DeliveryServiceServices $deliverServiceServices */
            $deliverServiceServices = app()->make(DeliveryServiceServices::class);
            /** @var SystemStoreServices $storeServices */
            $storeServices = app()->make(SystemStoreServices::class);
            /** @var SystemStoreStaffServices $storeStaffServices */
            $storeStaffServices = app()->make(SystemStoreStaffServices::class);
            foreach ($list as &$item) {
                $item['add_time'] = $item['add_time'] ? date('Y-m-d H:i', (int)$item['add_time']) : '';
				$value = [];
				if (isset($item['cartInfo']['cart_info'])) {
					$value = is_string($item['cartInfo']['cart_info']) ? json_decode($item['cartInfo']['cart_info'], true) : $item['cartInfo']['cart_info'];
				}
                $item['store_name'] = $value['productInfo']['store_name'] ?? '';
//                $item['store_name'] = substrUTf8($store_name, 10, 'UTF-8', '');
                $item['write_surplus_times'] = $cartInfoServices->value(['id' => $item['order_cart_id'], 'oid' => $item['oid'], 'uid' => $item['uid']], 'write_surplus_times');
                $item['image'] = $value['productInfo']['image'] ?? '';
                switch ($item['service_type']) {
                    case 1:
                        $service = $serviceServices->getOne(['uid' => $item['staff_id'], 'status' => 1, 'is_del' => 0]);
                        $item['name'] = sys_config('site_name');
                        $item['staff_name'] = $service ? $service['nickname'] : '客服核销';
                        break;
                    case 2:
                        $admin = $adminServices->get($item['staff_id']);
                        $item['name'] = sys_config('site_name');
                        $item['staff_name'] = $admin ? $admin['account'] : '管理员核销';
                        break;
                    case 3:
                        $deliver = $deliverServiceServices->get($item['staff_id']);
                        $item['name'] = sys_config('site_name');
                        if ($deliver && $deliver['type'] == 1 && $deliver['relation_id']) {
                            $store = $storeServices->get($deliver['relation_id']);
                            $item['name'] = $store ? $store['name'] : sys_config('site_name');
                        }
                        $item['staff_name'] = $deliver ? $deliver['nickname'] : '客服核销';
                        break;
                    default:
                        $store = $storeServices->get($item['relation_id']);
                        $staffInfo = $storeStaffServices->getOne(['id' => $item['staff_id'], 'is_del' => 0]);
                        $item['name'] = $store ? $store['name'] : sys_config('site_name');
                        $item['staff_name'] = $staffInfo ? $staffInfo['staff_name'] : '客服核销';
                }
                unset($item['cartInfo']);
            }
        }
        return $list;
    }

    /**
     * 核销记录
     * @param int $relation_id
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getAllWriteOffRecords(array $where)
    {
        [$page, $limit] = $this->getPageValue();
        $list = $this->dao->getList($where, '*', $page, $limit, ['orderInfo']);
        $count = $this->dao->count($where);
        if ($list) {
            /** @var UserServices $userServices */
            $userServices = app()->make(UserServices::class);
            /** @var StoreServiceServices $serviceServices */
            $serviceServices = app()->make(StoreServiceServices::class);
            /** @var SystemAdminServices $adminServices */
            $adminServices = app()->make(SystemAdminServices::class);
            /** @var DeliveryServiceServices $deliverServiceServices */
            $deliverServiceServices = app()->make(DeliveryServiceServices::class);
            /** @var SystemStoreServices $storeServices */
            $storeServices = app()->make(SystemStoreServices::class);
            /** @var SystemStoreStaffServices $storeStaffServices */
            $storeStaffServices = app()->make(SystemStoreStaffServices::class);
            foreach ($list as &$item) {
                $item['add_time'] = $item['add_time'] ? date('Y-m-d H:i', (int)$item['add_time']) : '';
                $orderInfo = $item['orderInfo'];
                unset($item['orderInfo']);
                $item['order_id'] = $orderInfo['order_id'] ?? '';
                $item['ordering_store'] = '平台';
                if (isset($orderInfo['store_id']) && $orderInfo['store_id']) {
                    $item['ordering_store'] = $storeServices->value(['id' => $orderInfo['store_id']],'name') ?? '门店不存在';
                }
                $item['user'] = [];
                if($item['uid']) {
                    $item['user'] = $userServices->get(['uid'=>$item['uid']],['nickname','avatar','delete_time']);
                }
                switch ($item['service_type']) {
                    case 1:
                        $service = $serviceServices->getOne(['uid' => $item['staff_id'], 'status' => 1]);
                        $item['write_off_store'] = '管理平台';
                        $item['staff_name'] = $service ? $service['nickname'] : '客服核销';
                        break;
                    case 2:
                        $admin = $adminServices->get($item['staff_id']);
                        $item['write_off_store'] = '管理平台';
                        $item['staff_name'] = $admin ? $admin['account'] : '管理员核销';
                        break;
                    case 3:
                        $deliver = $deliverServiceServices->get($item['staff_id']);
                        $item['write_off_store'] = '管理平台';
                        if ($deliver && $deliver['type'] == 1 && $deliver['relation_id']) {
                            $store = $storeServices->get($deliver['relation_id']);
                            $item['write_off_store'] = $store ? $store['name'] : sys_config('site_name');
                        }
                        $item['staff_name'] = $deliver ? $deliver['nickname'] : '配送员核销';
                        break;
                    default:
                        $store = $storeServices->get($item['relation_id']);
                        $staffInfo = $storeStaffServices->getOne(['id' => $item['staff_id']]);
                        $item['write_off_store'] = $store ? $store['name'] : sys_config('site_name');
                        $item['staff_name'] = $staffInfo ? $staffInfo['staff_name'] : '客服核销';
                }
            }
        }
        return ['count' => $count, 'list' => $list];
    }
}
