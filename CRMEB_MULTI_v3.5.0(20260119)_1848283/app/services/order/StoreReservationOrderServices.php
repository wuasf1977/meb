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


use app\dao\order\StoreReservationOrderDao;
use app\jobs\reservation\ReservationOrderJob;
use app\jobs\store\StoreFinanceJob;
use app\services\BaseServices;
use app\services\other\CityAreaServices;
use app\services\product\product\StoreProductReservationServices;
use app\services\product\product\StoreProductServices;
use app\services\product\sku\StoreProductAttrValueServices;
use app\services\product\sku\StoreProductReservationTimeServices;
use app\services\store\SystemStoreServices;
use app\services\store\SystemStoreStaffServices;
use app\services\system\form\SystemFormServices;
use app\services\user\UserCardHolderServices;
use crmeb\traits\OptionTrait;
use think\exception\ValidateException;

/**
 * 预约单
 * Class StoreReservationOrderServices
 * @package app\services\order
 * @mixin StoreReservationOrderDao
 */
class StoreReservationOrderServices extends BaseServices
{
    use OptionTrait;

    /**
     * 预约单状态
     * @var string[]
     */
    public $statusName = [
        -1 => '已取消',
        0 => '待服务',
        1 => '服务中',
        2 => '已完成'
    ];

    /**
     * 预约单状态描述语
     * @var string[]
     */
    public $statusMsg = [
        -1 => '预约已取消，您可以再次预约',
        0 => '您的预约时间已锁定，我们将按时为您服务',
        1 => '服务已开始，我们将全力为您服务',
        2 => '服务已完成，期待再次光临'
    ];


    /**
     * 构造方法
     * StoreReservationOrderServices constructor.
     * @param StoreReservationOrderDao $dao
     */
    public function __construct(StoreReservationOrderDao $dao)
    {
        $this->dao = $dao;
    }

    /**
     * 后台带分页的获取预约单列表
     * @param array $where
     * @param string $field
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getSystemList(array $where, string $field = '*')
    {
        [$page, $limit] = $this->getPageValue();
        if (isset($where['store_id']) && $where['store_id'] <= 0) unset($where['store_id']);
        $list = $this->dao->getList($where, $field, $page, $limit, ['cartInfo']);
        $count = $this->dao->count($where);
        if ($list) {
            $serviceStaffIds = array_unique(array_column($list, 'service_staff_id'));
            $staffInfo = [];
            if ($serviceStaffIds) {
                /** @var SystemStoreStaffServices $staffServices */
                $staffServices = app()->make(SystemStoreStaffServices::class);
                $staffInfo = $staffServices->getColumn([['id', 'in', $serviceStaffIds]], 'id,staff_name,phone', 'id');
            }

            /** @var CityAreaServices $cityServices */
            $cityServices = app()->make(CityAreaServices::class);
            /** @var SystemStoreServices $storeServices */
            $storeServices = app()->make(SystemStoreServices::class);
            foreach ($list as &$item) {
                $item['reservation_create_time'] = $item['reservation_create_time'] ? date('Y-m-d H:i:s', (int)$item['reservation_create_time']) : '';
                $item['reservation_time'] = $item['reservation_time'] ? date('Y-m-d', (int)$item['reservation_time']) : '';
                $cartInfo = isset($item['cart_info']) && is_string($item['cart_info']) ? json_decode($item['cart_info'], true) : ($item['cart_info'] ?? []);
                if ($cartInfo) {//预约单 每一个订单cart_num =1
                    $cartInfo['cart_num'] = 1;
                }
                $item['cart_info'] = $cartInfo;
                $item['status_name'] = $this->statusName[$item['status']] ?? '';
                $item['service_staff_name'] = $item['service_staff_phone'] = '';
                if ($item['service_staff_id']) {//安排了服务人员
                    $item['service_staff_name'] = $staffInfo[$item['service_staff_id']]['staff_name'] ?? '';
                    $item['service_staff_phone'] = $staffInfo[$item['service_staff_id']]['phone'] ?? '';
                }
                //上门地址处理
                $item['reservation_address_city_id'] = [];
                if ($item['reservation_address']) {
                    $item['reservation_address_city_id'] = $cityServices->getCityIdByAddress($item['reservation_address']);
                }
                $item['store_name'] = '';
                if ($item['store_id']) {
                    $item['store_name'] = $storeServices->value(['id' => $item['store_id']], 'name');
                }
            }
        }
        return compact('list', 'count');
    }

    /**
     * 看板数据
     * @param array $where
     * @param string $field
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getNoticeBoardData(array $where, string $field = '*')
    {
        /** @var SystemStoreStaffServices $staffServices */
        $staffServices = app()->make(SystemStoreStaffServices::class);
        $staff = [];
        if ($where['service_staff_id']) {
            $staff['id'] = $where['service_staff_id'];
        }
        $data = $staffServices->getColumn(['store_id' => $where['store_id'], 'status' => 1, 'is_del' => 0] + $staff, 'id,staff_name,phone');
        $count = $this->dao->count($where);
        if (!$where['service_staff_id']) {
            $shift = ['id' => 0, 'staff_name' => '', 'phone' => ''];
            array_unshift($data, $shift);
        }
        foreach ($data as &$item) {
            $where['service_staff_id'] = $item['id'];
            $list = $this->dao->getList($where, $field, 0, 0, ['cartInfo']);
            foreach ($list as &$value) {
                $value['reservation_create_time'] = $value['reservation_create_time'] ? date('Y-m-d H:i:s', (int)$value['reservation_create_time']) : '';
                $value['reservation_time'] = $value['reservation_time'] ? date('Y-m-d', (int)$value['reservation_time']) : '';
                $cartInfo = isset($value['cart_info']) && is_string($value['cart_info']) ? json_decode($value['cart_info'], true) : ($value['cart_info'] ?? []);
                if ($cartInfo) {//预约单 每一个订单cart_num =1
                    $cartInfo['cart_num'] = 1;
                }
                $value['cart_info'] = $cartInfo;
                $value['status_name'] = $this->statusName[$value['status']] ?? '';
            }
            $item['list'] = $list;
        }
        return compact('data', 'count');
    }

    /**
     * 获取预约单列表
     * @param array $where
     * @param string $field
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getReservationOrderList(array $where, string $field = '*')
    {
        [$page, $limit] = $this->getPageValue();
        /** @var SystemStoreServices $storeServices */
        $storeServices = app()->make(SystemStoreServices::class);
        $list = $this->dao->getList($where, $field, $page, $limit, ['cartInfo']);
        if ($list) {
            foreach ($list as &$item) {
                $item['reservation_create_time'] = $item['reservation_create_time'] ? date('Y-m-d H:i:s', (int)$item['reservation_create_time']) : '';
                $item['reservation_time'] = $item['reservation_time'] ? date('Y-m-d', (int)$item['reservation_time']) : '';
                $cartInfo = isset($item['cart_info']) && is_string($item['cart_info']) ? json_decode($item['cart_info'], true) : ($item['cart_info'] ?? []);
                if ($cartInfo) {//预约单 每一个订单cart_num =1
                    $cartInfo['cart_num'] = 1;
                }
                $item['cart_info'] = $cartInfo;
                $item['name'] = $storeServices->value(['id'=>$item['store_id']],'name');
                $item['status_name'] = $this->statusName[$item['status']] ?? '';
            }
        }
        return $list;
    }

    /**
     * 预约单详情
     * @param int $uid
     * @param int $id
     * @return array
     */
    public function getReservationOrderInfo(int $uid, int $id, int $store_id = 0)
    {
        $reservationOrderInfo = [];
        if ($id) {
            $where = ['id' => $id];
            if ($uid) $where['uid'] = $uid;
            if ($store_id) $where['store_id'] = $store_id;
            $reservationOrderInfo = $this->dao->get($where, ['*'], ['cartInfo']);
        }
        if (!$reservationOrderInfo) {
            throw new ValidateException('预约单已取消或删除!');
        }
        $reservationOrderInfo = $reservationOrderInfo->toArray();

        $cartInfo = isset($reservationOrderInfo['cart_info']) && is_string($reservationOrderInfo['cart_info']) ? json_decode($reservationOrderInfo['cart_info'], true) : ($reservationOrderInfo['cart_info'] ?? []);
        if ($cartInfo) {//预约单 每一个订单cart_num =1
            $cartInfo['cart_num'] = 1;
        }
        $reservationOrderInfo['cart_info'] = $cartInfo;

        /** @var StoreOrderServices $storeOrderServices */
        $storeOrderServices = app()->make(StoreOrderServices::class);
        $orderInfo = $storeOrderServices->get($reservationOrderInfo['oid'], ['id', 'order_id', 'total_num']);
        $reservationOrderInfo['store_order_id'] = $orderInfo['order_id'] ?? '';
        $reservationOrderInfo['reservation_create_time'] = $reservationOrderInfo['reservation_create_time'] ? date('Y-m-d H:i:s', (int)$reservationOrderInfo['reservation_create_time']) : '';
        $reservationOrderInfo['reservation_time'] = $reservationOrderInfo['reservation_time'] ? date('Y-m-d', (int)$reservationOrderInfo['reservation_time']) : '';
        $reservationOrderInfo['reservation_show_time'] = $reservationOrderInfo['reservation_start'] . '-' . $reservationOrderInfo['reservation_end'];
        //服务时长
        $reservationOrderInfo['service_span'] = strtotime($reservationOrderInfo['reservation_end']) - strtotime($reservationOrderInfo['reservation_start']);
        $reservationOrderInfo['service_stop_time'] = 0;
        //服务结束时间
        if ($reservationOrderInfo['status'] == 1 && $reservationOrderInfo['service_time']) {
            $reservationOrderInfo['service_stop_time'] = $reservationOrderInfo['service_time'] + $reservationOrderInfo['service_span'];
        }
        $reservationOrderInfo['service_time'] = $reservationOrderInfo['service_time'] ? date('Y-m-d H:i:s', (int)$reservationOrderInfo['service_time']) : '';
        $reservationOrderInfo['service_end_time'] = $reservationOrderInfo['service_end_time'] ? date('Y-m-d H:i:s', (int)$reservationOrderInfo['service_end_time']) : '';
        $storeInfo = [];
        if ($reservationOrderInfo['store_id']) {
            /** @var SystemStoreServices $storeServices */
            $storeServices = app()->make(SystemStoreServices::class);
            $storeInfo = $storeServices->get($reservationOrderInfo['store_id'], ['id', 'name', 'phone']);
        }
        $reservationOrderInfo['storeInfo'] = $storeInfo;
        $reservationOrderInfo['service_staff_name'] = $reservationOrderInfo['service_staff_phone'] = '';
        if ($reservationOrderInfo['service_staff_id']) {//安排了服务人员
            /** @var SystemStoreStaffServices $staffServices */
            $staffServices = app()->make(SystemStoreStaffServices::class);
            $staffInfo = $staffServices->get((int)$reservationOrderInfo['service_staff_id'], ['id', 'staff_name', 'phone']);
            if ($staffInfo) {
                $reservationOrderInfo['service_staff_name'] = $staffInfo['staff_name'];
                $reservationOrderInfo['service_staff_phone'] = $staffInfo['phone'];
            }
        }
        $reservationOrderInfo['reservation_info'] = is_string($reservationOrderInfo['reservation_info']) ? json_decode($reservationOrderInfo['reservation_info'], true) : $reservationOrderInfo['reservation_info'];
        $reservationOrderCount = $this->dao->count(['oid' => $reservationOrderInfo['oid'], 'cart_info_id' => $reservationOrderInfo['cart_info_id'], 'status' => [0, 1, 2], 'is_del' => 0, 'is_system_del' => 0]);
        $reservationOrderInfo['is_reservation'] = ($orderInfo['total_num'] ?? 0) > $reservationOrderCount;

        $productInfo = $cartInfo['productInfo'] ?? [];
        $is_cancel_reservation = 1;
        if ($reservationOrderInfo['status'] != 0) {//待服务状态可以取消
            $is_cancel_reservation = 0;
        } else {
            if (!$productInfo['is_cancel_reservation']) {
                $is_cancel_reservation = 0;
            } else {
                $today = strtotime(date('Y-m-d'));
                $reservationDate = strtotime($reservationOrderInfo['reservation_time']);
                if ($reservationDate < $today) {//今天之前
                    $is_cancel_reservation = 0;
                }
                if ($reservationDate == $today) {//今天
                    $cancelTime = (int)$productInfo['cancel_reservation_time'] ?? 0;
                    $now = (int)date('Hi') + (int)($cancelTime . '00');
                    $start = str_replace(':', '', $reservationOrderInfo['reservation_start']);
                    if ($now > $start) {
                        $is_cancel_reservation = 0;
                    }
                }
            }
        }
        $reservationOrderInfo['is_cancel_reservation'] = $is_cancel_reservation;
        $reservationOrderInfo['status_name'] = $this->statusName[$reservationOrderInfo['status']] ?? '待服务';
        $reservationOrderInfo['status_msg'] = $this->statusMsg[$reservationOrderInfo['status']] ?? '';
        $reservationOrderInfo['status_pic'] = '';
        try {
            $order_details_images = sys_data('order_details_images') ?: [];
            $order_details_images = array_combine(array_column($order_details_images, 'order_status'), $order_details_images);
            $status_type = in_array($reservationOrderInfo['status'], [0, 1]) ? 0 : ($reservationOrderInfo['status'] == -1 ? -1 : 4);
            $reservationOrderInfo['status_pic'] = $order_details_images[$status_type]['pic'] ?? $order_details_images[0]['pic'] ?? '';
        } catch (\Throwable $e) {
        }
        //上门地址处理
        $reservationOrderInfo['reservation_address_city_id'] = [];
        if ($reservationOrderInfo['reservation_address']) {
            /** @var CityAreaServices $cityServices */
            $cityServices = app()->make(CityAreaServices::class);
            $reservationOrderInfo['reservation_address_city_id'] = $cityServices->getCityIdByAddress($reservationOrderInfo['reservation_address']);
        }
        return $reservationOrderInfo;
    }

    /**
     * 创建预约单
     * @param int $uid
     * @param int $oid
     * @param array $reservationInfo
     * @param $orderInfo
     * @param $is_check_reservation_time
     * @param $is_check_custom_form
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function createReservationOrder(int $uid, int $oid, array $reservationInfo, $orderInfo = [], $is_check_reservation_time = true, $is_check_custom_form = true)
    {
        if (!$oid || !$reservationInfo) {
            throw new ValidateException('缺少预约必要信息!');
        }
        extract($reservationInfo);
        $cross_store_verification = (int)sys_config('cross_store_verification', 1);//跨店核销
        if (!isset($cart_num) || !$cart_num) throw new ValidateException('请选择预约数量!');
        if (!isset($reservation_time) || !$reservation_time) throw new ValidateException('请选择预约日期!');
        if (!isset($reservation_time_id) || !$reservation_time_id) throw new ValidateException('请选择预约时段!');
        /** @var StoreOrderServices $orderServices */
        $orderServices = app()->make(StoreOrderServices::class);
        if (!$orderInfo) {
            $orderInfo = $orderServices->get($oid);
        }
        if (!$orderInfo) {
            throw new ValidateException('获取订单信息失败!');
        }
        //先买后约需要验证原订单 下单同步创建不需要验证
        $isCheckOrder = $this->getItem('is_check_order', 0);
        if ($isCheckOrder) {
            if ($orderInfo['paid'] != 1) {
                throw new ValidateException('原订单未支付');
            }
            if ($orderInfo->is_del) {
                throw new ValidateException('原订单已删除!');
            }
        }

        //预约商品信息 验证商品
        $reservationOrderInfo = $this->getOrderInfo($uid, $oid, (int)($cart_info_id ?? 0));
        if ($is_check_custom_form && $reservationOrderInfo['custom_form'] && (!isset($custom_form) || !$custom_form)) {//商品需要补充信息
            throw new ValidateException('请补充预约信息!');
        }
        if ($reservationOrderInfo['cart_num'] < $cart_num) {//超出订单剩余最大预约数量
            throw new ValidateException('已全部预约，无可预约数量!');
        }
        $productId = (int)$reservationOrderInfo['product_id'];
        $unique = (string)$reservationOrderInfo['unique'];
        $store_id = $orderInfo['store_id'];
        if (isset($reservationInfo['store_id']) && $orderInfo['store_id'] != $reservationInfo['store_id'] && !$cross_store_verification) {
            throw new ValidateException('未开启跨店核销，不能切换门店!');
        }
        if (isset($reservationInfo['store_id']) && $orderInfo['store_id'] != $reservationInfo['store_id'] && $cross_store_verification) {
            /** @var StoreProductServices $productServices */
            $productServices = app()->make(StoreProductServices::class);
            $productInfo = $productServices->getOne(['id' => $productId], '*');
            $newProductInfo = $productServices->getOne(['pid' => $productInfo['pid'], 'type' => 1, 'relation_id' => $reservationInfo['store_id']], '*');
            if (!$newProductInfo) {
                throw new ValidateException('这个商品在该门店下不存在或已下架，请联系管理员');
            }
            $productId = $newProductInfo['id'];
            /** @var StoreProductAttrValueServices $attrValueServices */
            $attrValueServices = app()->make(StoreProductAttrValueServices::class);
            $attrInfo_y = $attrValueServices->getOne(['unique' => $unique, 'type' => 0]);
            if (!$unique || !$attrInfo_y) {
                throw new ValidateException('商品sku不存在或已下架，请联系管理员');
            }
            $attrInfo_x = $attrValueServices->getOne(['product_id' => $newProductInfo['id'], 'type' => 0, 'suk' => $attrInfo_y['suk']]);
            if (!$attrInfo_x) {
                throw new ValidateException('商品sku不存在或已下架，请联系管理员');
            }
            $unique = $attrInfo_x['unique'];
            $store_id = $reservationInfo['store_id'];
        }
        /** @var StoreProductReservationServices $productReservationServices */
        $productReservationServices = app()->make(StoreProductReservationServices::class);
        //验证
        $reservationTimeInfo = $productReservationServices->checkReservationProductTimeStock($productId, $unique, (int)$cart_num, (string)$reservation_time, (int)$reservation_time_id, [], $is_check_reservation_time);
        $custom_form = is_string($custom_form) ? json_decode($custom_form, true) : $custom_form;
        $ids = [];
        $data = [
            'uid' => $uid,
            'oid' => $oid,
            'cart_info_id' => $reservationOrderInfo['cart_info_id'],
            'product_id' => $productId,
            'sku_unique' => $unique,
            'sku' => $reservationOrderInfo['sku'],
            'store_id' => $store_id,
            'reservation_type' => $orderInfo['reservation_type'],
            'reservation_time' => strtotime($reservation_time),
            'reservation_time_id' => $reservationTimeInfo['id'],
            'reservation_start' => $reservationTimeInfo['start'],
            'reservation_end' => $reservationTimeInfo['end'],
            'reservation_name' => $orderInfo['real_name'] ?? '',
            'reservation_phone' => $orderInfo['user_phone'] ?? '',
            'reservation_address' => $reservationOrderInfo['user_address'] ?? '',
            'service_staff_id' => $service_staff_id ?? 0,
            'mark' => $reservationOrderInfo['mark'] ?? '',
            'status' => 0,
            'reservation_create_time' => time(),
            'custom_form_title' => $reservationOrderInfo['custom_form_title'] ?? '',
            'add_time' => time()
        ];
        /** @var StoreOrderCreateServices $createOrderServices */
        $createOrderServices = app()->make(StoreOrderCreateServices::class);
        //每一个预约人，一个单独的预约单
        for ($i = 0; $i < $cart_num; $i++) {
            $data['order_id'] = $this->getUniqueId('yy');
            $data['verify_code'] = $createOrderServices->getStoreCode();
            $data['reservation_info'] = json_encode($custom_form[$i] ?? []);
            $res = $this->dao->save($data);
            if (!$res) {
                throw new ValidateException('预约失败!');
            }
            $ids[] = $res->id;
        }
        //扣除订单商品核销剩余次数
        /** @var StoreOrderCartInfoServices $cartServices */
        $cartServices = app()->make(StoreOrderCartInfoServices::class);
        $cartInfo = $cartServices->getOne(['oid' => $oid, 'id' => $reservationOrderInfo['cart_info_id']], 'id,cart_id,oid,product_id,sku_unique,write_times,write_surplus_times');
        $writeSurplusTimes = max((int)bcsub((string)$cartInfo['write_surplus_times'], (string)$cart_num, 0), 0);
        $cartServices->update($cartInfo['id'], ['write_surplus_times' => $writeSurplusTimes]);
        //订单预约状态
        $reservation_status = $this->getOrderReservationStatus($oid, $orderInfo);
        $orderServices->update($oid, ['reservation_status' => $reservation_status]);
        return $ids;
    }

    /**
     * 修改预约单
     * @param int $id
     * @param array $reservationInfo
     * @return bool
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function updateReservationOrder(int $id, array $reservationInfo)
    {
        $reservationOrder = $this->dao->get($id);
        if (!$reservationOrder) {
            throw new ValidateException('预约单不存在!');
        }
        extract($reservationInfo);
        if (!isset($reservation_time) || !$reservation_time) throw new ValidateException('请选择预约日期!');
        if (!isset($reservation_time_id) || !$reservation_time_id) throw new ValidateException('请选择预约时段!');
        if ($reservationOrder['reservation_type'] == 3) {//上门服务
            if (isset($reservation_address) && !$reservation_address) throw new ValidateException('请选择上门地址!');
        }
        /** @var StoreProductReservationTimeServices $reservationTimeServices */
        $reservationTimeServices = app()->make(StoreProductReservationTimeServices::class);
        $reservationTimeInfo = $reservationTimeServices->get(['product_id' => $reservationOrder['product_id'], 'sku_unique' => $reservationOrder['sku_unique'], 'id' => $reservation_time_id]);
        if (!$reservationTimeInfo) {
            throw new ValidateException('选择的时段无效');
        }
        $data = [
            'reservation_time' => strtotime($reservation_time),
            'reservation_time_id' => $reservationTimeInfo['id'],
            'reservation_start' => $reservationTimeInfo['start'],
            'reservation_end' => $reservationTimeInfo['end'],
            'reservation_name' => $reservation_name ?? '',
            'reservation_phone' => $reservation_phone ?? '',
            'service_staff_id' => $service_staff_id ?? 0,
            'status' => 0,
        ];
        if (isset($reservation_address)) {
            $data['reservation_address'] = $reservation_address;
        }
        $this->dao->update($id, $data);
        return true;
    }

    /**
     * 订单信息（售后预约）
     * @param int $uid
     * @param int $id
     * @return array|\think\Response
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getOrderInfo(int $uid, int $id, int $cart_info_id = 0)
    {
        /** @var SystemStoreServices $storeServices */
        $storeServices = app()->make(SystemStoreServices::class);
        /** @var StoreOrderServices $orderServices */
        $orderServices = app()->make(StoreOrderServices::class);
        $order = $orderServices->getUserOrderDetail((string)$id, $uid);
        if (!$order) throw new ValidateException('订单不存在');
        /** @var StoreOrderCartInfoServices $cartServices */
        $cartServices = app()->make(StoreOrderCartInfoServices::class);
        $where = ['oid' => $order['id'], 'product_type' => 6];
        if ($cart_info_id) $where['id'] = $cart_info_id;
        $cartInfo = $cartServices->getOne($where, 'id,cart_num,cart_id,oid,product_id,sku_unique');
        if (!$cartInfo) {
            throw new ValidateException('获取订单商品信息失败');
        }
        $productId = $cartInfo['product_id'] ?? 0;
        $unique = $cartInfo['sku_unique'] ?? '';
        /** @var StoreProductServices $productServices */
        $productServices = app()->make(StoreProductServices::class);
        $productInfo = $productServices->getOne(['id' => $productId], '*');
        if (!$productInfo) {
            throw new ValidateException('商品不存在或已下架，请联系管理员');
        }
        /** @var StoreProductAttrValueServices $attrValueServices */
        $attrValueServices = app()->make(StoreProductAttrValueServices::class);
        $attrInfo = $attrValueServices->getOne(['unique' => $unique, 'type' => 0]);
        if (!$unique || !$attrInfo || $attrInfo['product_id'] != $productId) {
            throw new ValidateException('商品sku不存在或已下架，请联系管理员');
        }
        $customForm = [];
        $customFormTitle = '';
        if ($productInfo['system_form_id']) {
            /** @var SystemFormServices $systemFormServices */
            $systemFormServices = app()->make(SystemFormServices::class);
            $formInfo = $systemFormServices->get(['id' => $productInfo['system_form_id']], ['id', 'name', 'value']);
            if ($formInfo) {
                $customForm = is_string($formInfo['value']) ? json_decode($formInfo['value'], true) : $formInfo['value'];
                $customFormTitle = $formInfo['name'];
            }
        }
        $store_name = $storeServices->value(['id' => $order['store_id']], 'name');
        //获取预约订单剩余预约数量
        $maxCartNum = $this->getReservationOrderSurplusNum((int)$id, (int)$cartInfo['id'], $order);
        $card_product_id = 0;
        if($order['type'] == 11) $card_product_id = $order['activity_id'];
        return [
            'id' => $order['id'],
            'cart_num' => $maxCartNum,
            'reservation_type' => $order['reservation_type'],
            'product_id' => $productId,
            'card_product_id' => $card_product_id,
            'pid' => $productInfo['pid'],
            'unique' => $unique,
            'sku' => $attrInfo['suk'],
            'cart_info_id' => $cartInfo['id'],//订单商品ID
            'cart_id' => $cartInfo['cart_id'],//购物车ID
            'is_show_stock' => $productInfo['is_show_stock'],
            'store_id' => $order['store_id'],
            'store_name' => $store_name,
            'custom_form' => $customForm,
            'custom_form_title' => $customFormTitle,
			'system_from_type' => $productInfo['system_form_type'] ?? 1,
            'mark' => $order['mark'] ?? '',
            'user_address' => $order['user_address'] ?? '',
        ];
    }

    /**
     * 切换门店获取该商品信息
     * @param int $store_id
     * @param int $pid
     * @param string $unique
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getSwitchGoodsInfo(int $store_id, int $pid, string $unique)
    {
        /** @var StoreProductServices $productServices */
        $productServices = app()->make(StoreProductServices::class);
        $productInfo = $productServices->getOne(['pid' => $pid, 'relation_id' => $store_id, 'type' => 1], '*');
        if (!$productInfo) {
            throw new ValidateException('商品不存在或已下架，请联系管理员');
        }
        /** @var StoreProductAttrValueServices $attrValueServices */
        $attrValueServices = app()->make(StoreProductAttrValueServices::class);
        $attrInfo_y = $attrValueServices->getOne(['unique' => $unique, 'type' => 0]);
        if (!$unique || !$attrInfo_y) {
            throw new ValidateException('商品sku不存在或已下架，请联系管理员');
        }
        $attrInfo_x = $attrValueServices->getOne(['product_id' => $productInfo['id'], 'type' => 0, 'suk' => $attrInfo_y['suk']]);
        if (!$attrInfo_x) {
            throw new ValidateException('商品sku不存在或已下架，请联系管理员');
        }

        return [
            'product_id' => $productInfo['id'],
            'unique' => $attrInfo_x['unique'],
            'sku' => $attrInfo_x['suk'],
            'is_show_stock' => $productInfo['is_show_stock'],
        ];
    }

    /**
     * 获取预约订单剩余预约数量
     * @param int $oid
     * @param int $cart_info_id
     * @param $orderInfo
     * @return mixed
     */
    public function getReservationOrderSurplusNum(int $oid, int $cart_info_id = 0, $orderInfo = [])
    {
        if (!$orderInfo) {
            /** @var StoreOrderServices $orderServices */
            $orderServices = app()->make(StoreOrderServices::class);
            $orderInfo = $orderServices->get($oid);
        }
        if (!$orderInfo) {
            throw new ValidateException('获取订单信息失败!');
        }
        //未核销预约单
        $reservationOrderCount = $this->dao->count(['oid' => $oid, 'cart_info_id' => $cart_info_id, 'status' => [0, 1], 'is_del' => 0, 'is_system_del' => 0]);
        //核销
        /** @var StoreOrderWriteOffServices $storeOrderWriteoffServices */
        $storeOrderWriteoffServices = app()->make(StoreOrderWriteOffServices::class);
        $writeoffCount = $storeOrderWriteoffServices->sum(['oid' => $oid, 'order_cart_id' => $cart_info_id], 'writeoff_num');
        /** @var StoreOrderCartInfoServices $cartServices */
        $cartServices = app()->make(StoreOrderCartInfoServices::class);
        $where = ['oid' => $oid, 'product_type' => 6, 'id' => $cart_info_id];
        $cartInfo = $cartServices->getOne($where, 'id,cart_id,oid,product_id,sku_unique,cart_num');
        return max(((int)$cartInfo['cart_num'] - (int)$reservationOrderCount - (int)$writeoffCount), 0);
    }

    /**
     * 获取预约订单：预约状态
     * @param int $oid
     * @param $orderInfo
     * @return int
     */
    public function getOrderReservationStatus(int $oid, $orderInfo = [])
    {
        /** @var StoreOrderServices $orderServices */
        $orderServices = app()->make(StoreOrderServices::class);
        if (!$orderInfo) {
            $orderInfo = $orderServices->get($oid);
        }
        if (!$orderInfo) {
            throw new ValidateException('获取订单信息失败!');
        }
        //一种可预约数量
        /** @var StoreOrderCartInfoServices $cartServices */
        $cartServices = app()->make(StoreOrderCartInfoServices::class);
        $reservationNum = $cartServices->sum(['oid' => $oid, 'product_type' => 6, 'cart_type' => 0], 'cart_num');
        //已经预约数量
        $unServiceCount = (int)$this->dao->count(['oid' => $oid, 'is_del' => 0, 'is_system_del' => 0, 'status' => 0]);
        $inServiceCount = (int)$this->dao->count(['oid' => $oid, 'is_del' => 0, 'is_system_del' => 0, 'status' => 1]);
        $completeCount = (int)$this->dao->count(['oid' => $oid, 'is_del' => 0, 'is_system_del' => 0, 'status' => 2]);
        if (($unServiceCount + $inServiceCount + $completeCount) < $reservationNum) {//存在还未预约
            $reservationStatus = -1;
        } else {
            if ($unServiceCount) {//还有待服务
                $reservationStatus = 0;
            } elseif ($inServiceCount) {//还有服务中
                $reservationStatus = 1;
            } else {
                $reservationStatus = 2;
            }
        }
        return $reservationStatus;
    }

    /**
     * 取消预约
     * @param int $uid
     * @param int $id
     * @param bool $is_check_cancel 收银台操作，不验证取消时间
     * @return bool
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function cancelReservationOrder(int $uid, int $id, bool $is_check_cancel = true)
    {
        $where = ['id' => $id, 'is_del' => 0, 'is_system_del' => 0];
        if ($uid) $where['uid'] = $uid;
        $reservationOrderInfo = $this->dao->get($where, ['*'], ['cartInfo']);
        if (!$reservationOrderInfo) {
            throw new ValidateException('预约单已取消或删除!');
        }
        //待服务状态才可以取消
        if ($reservationOrderInfo['status'] != 0) {
            throw new ValidateException($reservationOrderInfo['status'] == -1 ? '预约单已取消!' : '预约单已开始（完成）不可取消');
        }
        $cartInfo = isset($reservationOrderInfo['cart_info']) && is_string($reservationOrderInfo['cart_info']) ? json_decode($reservationOrderInfo['cart_info'], true) : ($reservationOrderInfo['cart_info'] ?? []);
        $productInfo = $cartInfo['productInfo'] ?? [];
        if ($productInfo && isset($productInfo['is_cancel_reservation']) && $is_check_cancel) {
            if (!$productInfo['is_cancel_reservation']) {
                throw new ValidateException('该商品不支持取消预约!');
            } else {
                $today = strtotime(date('Y-m-d'));
                $reservationDate = $reservationOrderInfo['reservation_time'];
                if ($reservationDate < $today) {//今天之前
                    throw new ValidateException('已过该服务时间');
                }
                if ($reservationDate == $today) {//今天
                    $cancelTime = (int)$productInfo['cancel_reservation_time'] ?? 0;
                    $now = (int)date('Hi') + (int)($cancelTime . '00');
                    $start = str_replace(':', '', $reservationOrderInfo['reservation_start']);
                    if ($now > $start) {
                        throw new ValidateException('服务开启前' . $cancelTime . '小时后不支持取消!');
                    }
                }

            }
        }
        $this->dao->update($id, ['status' => -1]);
        /** @var StoreOrderServices $orderServices */
        $orderServices = app()->make(StoreOrderServices::class);
        $oid = (int)$reservationOrderInfo['oid'];
        //订单预约状态
        $reservation_status = $this->getOrderReservationStatus($oid);
        $orderServices->update($oid, ['reservation_status' => $reservation_status]);
        //回退剩余数量
        /** @var StoreOrderCartInfoServices $cartServices */
        $cartServices = app()->make(StoreOrderCartInfoServices::class);
        $cartInfo = $cartServices->getOne(['oid' => $reservationOrderInfo['oid'], 'id' => $reservationOrderInfo['cart_info_id']], 'id,cart_id,oid,product_id,sku_unique,write_times,write_surplus_times');
        $writeSurplusTimes = (int)bcadd((string)$cartInfo['write_surplus_times'], '1', 0);
        $cartServices->update($cartInfo['id'], ['write_surplus_times' => $writeSurplusTimes]);
        return true;
    }

    /**
     * 删除已取消预约单
     * @param int $uid
     * @param int $id
     * @return bool
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function delReservationOrder(int $uid, int $id)
    {
        $where = ['id' => $id];
        if ($uid) $where['uid'] = $uid;
        $reservationOrderInfo = $this->dao->get($where, ['*'], ['cartInfo']);
        if (!$reservationOrderInfo) {
            throw new ValidateException('获取预约单失败!');
        }
        //待服务状态才可以取消
        if ($reservationOrderInfo['status'] != -1) {
            throw new ValidateException('请先取消预约单');
        }
        $this->dao->update($id, ['is_del' => 1]);
        return true;
    }

    /**
     * 设置预约单服务状态
     * @param int $uid
     * @param int $id
     * @param int $status
     * @param int $staff_id
     * @param array $appendData
     * @return bool
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function setServiceStatus(int $uid, int $id, int $status = 1, int $staff_id = 0, array $appendData = [])
    {
        if (!in_array($status, [1, 2])) {
            throw new ValidateException('预约状态错误');
        }
        $where = ['id' => $id];
        if ($uid) $where['uid'] = $uid;
        $reservationOrderInfo = $this->dao->get($where, ['*'], ['cartInfo']);
        if (!$reservationOrderInfo) {
            throw new ValidateException('获取预约单失败!');
        }
        if (in_array($reservationOrderInfo['status'], [-1, 2])) {
            throw new ValidateException($reservationOrderInfo['status'] == -1 ? '预约单已取消!' : '预约单已完成');
        }
        $oid = (int)$reservationOrderInfo['oid'];
        /** @var StoreOrderServices $storeOrderServices */
        $storeOrderServices = app()->make(StoreOrderServices::class);
        $orderInfo = $storeOrderServices->dao->get($oid, ['id', 'paid', 'is_del']);
        if (!$orderInfo) {
            throw new ValidateException('原订单未能查到!');
        }
        if ($orderInfo['paid'] != 1) {
            throw new ValidateException('原订单未支付');
        }
        if ($orderInfo->is_del) {
            throw new ValidateException('原订单已删除!');
        }
        $cross_store_verification = (int)sys_config('cross_store_verification', 1);//跨店核销

        $update = ['status' => $status];
        if ($cross_store_verification && isset($appendData['store_id'])) {
            $update['store_id'] = $appendData['store_id'];
        }
        if (isset($appendData['store_id'])) {
            unset($appendData['store_id']);
        }
        if ($staff_id) $update['service_staff_id'] = $staff_id;
        if ($status == 1) {//开始服务 生成核销记录
            $update['service_time'] = time();
            $this->dao->update($id, $update);
            //服务时长
            $service_span = strtotime($reservationOrderInfo['reservation_end']) - strtotime($reservationOrderInfo['reservation_start']);
            //开始服务 加入延迟队列结束服务
            ReservationOrderJob::dispatchSece($service_span + 600, 'saveReservationOrderWriteoff', [$id]);

			//分配服务人员
			if ($update['service_staff_id']) {
				/** @var SystemStoreStaffServices $staffServices */
				$staffServices = app()->make(SystemStoreStaffServices::class);
				$staffInfo = $staffServices->getOne(['id'=> $update['service_staff_id']], 'id,uid,staff_name,phone');
				event('notice.notice', [
						[
							'id' => $reservationOrderInfo['id'],
							'store_name' => $reservationOrderInfo['cart_info']['productInfo']['store_name'] ?? '',
							'reservation_time' => date('Y-m-d', $reservationOrderInfo['reservation_time']),
							'reservation_start' => $reservationOrderInfo['reservation_start'],
							'reservation_end' => $reservationOrderInfo['reservation_end'],
							'service_time' => $reservationOrderInfo['reservation_start'] . '-' . $reservationOrderInfo['reservation_end'],
							'reservation_name' => $reservationOrderInfo['reservation_name'],
							'reservation_phone' => $reservationOrderInfo['reservation_phone'],
							'reservation_address' => $reservationOrderInfo['reservation_address'],
							'phone' => $staffInfo['phone'] ?? '',
							'uid' => $staffInfo['uid'] ?? 0,
						],
					'reservation_service_reminder']);
			}
		} else {//结束服务
            $update['service_end_time'] = time();
            if ($appendData) {//服务附录数据
                if (isset($appendData['service_images'])) $appendData['service_images'] = json_encode($appendData['service_images']);
                $update = array_merge($update, $appendData);
            }
            $this->saveReservationOrderWriteoff($id, $update);
        }
        //订单预约状态
        $reservation_status = $this->getOrderReservationStatus($oid);
        /** @var StoreOrderServices $orderServices */
        $orderServices = app()->make(StoreOrderServices::class);
        $orderServices->update($oid, ['reservation_status' => $reservation_status]);
        return true;
    }

    /**
     * 记录预约单核销，修改原订单状态
     * @param int $id
     * @param array $update
     * @return bool
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function saveReservationOrderWriteoff(int $id, array $update = [])
    {
        $reservationOrderInfo = $this->dao->get($id, ['*']);
        if (!$reservationOrderInfo) {
            throw new ValidateException('获取预约单失败!');
        }
        if ($reservationOrderInfo['status'] == 2) {//服务已经结束
            throw new ValidateException('预约单已完成');
        }

        if ($reservationOrderInfo['status'] != 1) {//请先开始服务
            throw new ValidateException($reservationOrderInfo['status'] == -1 ? '预约单已取消!' : '请先开始服务!');
        }
        $oid = $reservationOrderInfo['oid'];
        /** @var StoreOrderCartInfoServices $cartServices */
        $cartServices = app()->make(StoreOrderCartInfoServices::class);
        $cartInfo = $cartServices->getOne(['oid' => $oid, 'id' => $reservationOrderInfo['cart_info_id']], 'id,cart_id,oid,product_id,sku_unique,write_times,write_surplus_times,pay_price');

        /** @var StoreOrderWriteOffServices $storeOrderWriteoffServices */
        $storeOrderWriteoffServices = app()->make(StoreOrderWriteOffServices::class);
        $cart_ids = [['cart_id' => $cartInfo['cart_id'], 'cart_num' => 1]];
        $price = bcdiv((string)$cartInfo['pay_price'], (string)$cartInfo['write_times'], 2);
        if(isset($update['store_id']) && $update['store_id']) {
            $data = ['staff_id' => $reservationOrderInfo['service_staff_id'], 'price' => $price, 'store_id' => $update['store_id']];
            unset($update['store_id']);
        }else{
            $data = ['staff_id' => $reservationOrderInfo['service_staff_id'], 'price' => $price];
        }
        $storeOrderWriteoffServices->saveWriteOff($oid, $id, $cart_ids, $data);
        /** @var StoreOrderServices $storeOrderServices */
        $storeOrderServices = app()->make(StoreOrderServices::class);
        $orderInfo = $storeOrderServices->get($oid);
        //处理卡项总订单
        if ($orderInfo['type'] == 11) {//卡项下的预约核销后处理卡项卡包数据
            $writeoffSum = $cartServices->sum(['oid' => $orderInfo['id'], 'cart_type' => 2], 'write_surplus_times');
            if ($writeoffSum <= 0) {
                $cartData['is_writeoff'] = 1;
                $cartData['write_surplus_times'] = 0;
                $cartServices->update(['oid' => $orderInfo['id'], 'cart_type' => 0], $cartData);
            }
            /** @var UserCardHolderServices $holderServices */
            $holderServices = app()->make(UserCardHolderServices::class);
            $holderServices->update(['oid' => $orderInfo['id']], ['write_surplus_times' => $writeoffSum]);
        }
        //处理当前订单预约
        /** @var StoreOrderWriteOffServices $storeOrderWriteoffServices */
        $storeOrderWriteoffServices = app()->make(StoreOrderWriteOffServices::class);
        $writeoffCount = $storeOrderWriteoffServices->sum(['oid' => $oid, 'order_cart_id' => $reservationOrderInfo['cart_info_id']], 'writeoff_num');
        if ($writeoffCount == $cartInfo['write_times']) {//核销完毕
            $cartData['is_writeoff'] = 1;
            $cartData['write_surplus_times'] = 0;
            $cartServices->update(['id' => $reservationOrderInfo['cart_info_id']], $cartData);
        }
        if (!$cartServices->count(['oid' => (int)$orderInfo['id'], 'is_writeoff' => 0])) {//全部核销
            $data['status'] = 2;
			$data['delivery_time'] = time();
            /** @var StoreOrderTakeServices $storeOrdeTask */
            $storeOrdeTask = app()->make(StoreOrderTakeServices::class);
            $re = $storeOrdeTask->storeProductOrderUserTakeDelivery($orderInfo, false);
            if (!$re) {
                throw new ValidateException('Write off failure');
            }
        } else {//部分核销
            $data['status'] = 5;
        }
        //订单预约状态
        $reservation_status = $this->getOrderReservationStatus($oid);
        $data['reservation_status'] = $reservation_status;
        $storeOrderServices->update($oid, $data);
        $update = array_merge(['status' => 2, 'service_end_time' => time()], $update);
        //结束服务时间
        $this->dao->update($id, $update);
        return true;
    }


}
