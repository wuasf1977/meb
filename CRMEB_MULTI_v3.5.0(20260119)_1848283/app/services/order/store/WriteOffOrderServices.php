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

namespace app\services\order\store;


use app\dao\order\StoreOrderDao;
use app\jobs\store\StoreFinanceJob;
use app\services\message\service\StoreServiceServices;
use app\services\order\StoreOrderCartInfoServices;
use app\services\order\StoreOrderCreateServices;
use app\services\order\StoreOrderRefundServices;
use app\services\order\StoreOrderTakeServices;
use app\services\activity\combination\StorePinkServices;
use app\services\BaseServices;
use app\services\order\StoreReservationOrderServices;
use app\services\store\SystemStoreStaffServices;
use app\services\store\DeliveryServiceServices;
use app\services\user\UserCardHolderServices;
use app\services\user\UserServices;
use crmeb\services\CacheService;
use crmeb\services\FormBuilder as Form;
use think\exception\ValidateException;

/**
 * 核销订单
 * Class StoreOrderWriteOffServices
 * @package app\sservices\order
 * @mixin StoreOrderDao
 */
class WriteOffOrderServices extends BaseServices
{

    /**
     * 构造方法
     * StoreOrderWriteOffServices constructor.
     * @param StoreOrderDao $dao
     */
    public function __construct(StoreOrderDao $dao)
    {
        $this->dao = $dao;
    }

    /**
     * 检测用户核销订单、预约单权限
     * @param int $id
     * @param int $oid
     * @param string $userType
     * @param string $orderType
     * @param $orderInfo
     * @return int
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function checkWriteoffAuth(int $id, int $oid, string $userType = 'user', string $orderType = 'order',array $orderInfo = [],int $auth = 0)
    {
        if (!$id && !$oid) {
            throw new ValidateException('核销单不存在');
        }
        if (!$orderInfo) {
            switch ($orderType) {
                case 'order'://订单
                    $orderInfo = $this->dao->getOne(['id' => $oid, 'is_del' => 0], '*', ['user', 'pink']);
                    break;
                case 'reservation'://预约单
                    /** @var StoreReservationOrderServices $reservationOrderService */
                    $reservationOrderService = app()->make(StoreReservationOrderServices::class);
                    $orderInfo = $reservationOrderService->getReservationOrderInfo(0, (int)$id);
                    break;
            }
        }
        if (!$orderInfo) {
            throw new ValidateException('核销单不存在');
        }
        $storeId = $orderInfo['store_id'] ?? 0;
        $isAuth = false;
        $cross_store_verification = (int)sys_config('cross_store_verification', 1);//跨店核销
        try {
            switch ($userType) {
                case 'admin'://超级管理员
                    $isAuth = true;
                    break;
                case 'kefu'://平台客服
                    /** @var StoreServiceServices $storeService */
                    $storeService = app()->make(StoreServiceServices::class);
                    $userService = $storeService->checkoutIsService(['uid' => $id, 'status' => 1, 'account_status' => 1, 'customer' => 1]);
                    if ($userService) {//平台客服
                        $isAuth = true;
                        $auth = 1;
                    }
                    break;
                case 'user'://移动端用户
                    /** @var DeliveryServiceServices $deliverServiceServices */
                    $deliverServiceServices = app()->make(DeliveryServiceServices::class);
                    if ($auth == 2) {
                        $deliver = $deliverServiceServices->getDeliveryInfoByUid($id);
                        if (in_array($orderInfo['shipping_type'], [1, 3]) && $deliver && $orderInfo['delivery_type'] == 'send' && $orderInfo['delivery_uid'] == $id) {
                            $isAuth = true;
                            $auth = 2;
                        }
                    } else {
                        /** @var StoreServiceServices $storeService */
                        $storeService = app()->make(StoreServiceServices::class);
                        $userService = $storeService->checkoutIsService(['uid' => $id, 'status' => 1, 'account_status' => 1, 'customer' => 1]);
                        if ($userService) {//平台客服
                            $isAuth = true;
                            $auth = 1;
                        } else {
                            try {
                                /** @var SystemStoreStaffServices $storeStaffServices */
                                $storeStaffServices = app()->make(SystemStoreStaffServices::class);
                                $staff = $storeStaffServices->getStaffInfoByUid($id);
                            } catch (\Throwable $e) {
                                $staff = [];
                            }
                            //店员存在 && 开启核销权限 && 订单是前端门店的
                            if ($staff && $staff['verify_status'] == 1 && ($staff['store_id'] == $storeId || $cross_store_verification)) {
                                $isAuth = true;
                                $auth = 4;
                            } else {//配送员
                                $deliver = $deliverServiceServices->getDeliveryInfoByUid($id);
                                if (in_array($orderInfo['shipping_type'], [1, 3]) && $deliver && $orderInfo['delivery_type'] == 'send' && $orderInfo['delivery_uid'] == $id) {
                                    $isAuth = true;
                                    $auth = 2;
                                }
                            }
                        }
                    }

                    break;
                case 'store'://门店核销
                case 'cashier'://收银员
                    if ($id) {//传入id 就验证店员权限，不传默认门店后台管理员操作
                        //验证店员
                        /** @var SystemStoreStaffServices $storeStaffServices */
                        $storeStaffServices = app()->make(SystemStoreStaffServices::class);
                        $info = $storeStaffServices->getStaffInfo($id);
                        //店员存在 && 开启核销权限 && 订单是前端门店的
                        if ($info && $info['verify_status'] == 1 && ($info['store_id'] == $storeId || $cross_store_verification)) {
                            $isAuth = true;
                        }
                    } else {
                        $isAuth = true;
                    }
                    $auth = 4;
                    break;
            }
        } catch (\Throwable $e) {
        }
        if (!$isAuth) {
            throw new ValidateException('您无权限核销此订单，请联系管理员');
        }
        return $auth;
    }

    /**
     * 验证用户有哪些身份权限
     * @param int $uid
     * @return array 0  管理员  1  客服  2  配送员  3  用户微信扫码 4店员
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function checkUserAuth(int $uid)
    {
        $auth = [];
        $store_id = 0;
        /** @var StoreServiceServices $storeService */
        $storeService = app()->make(StoreServiceServices::class);
        $userService = $storeService->checkoutIsService(['uid' => $uid, 'status' => 1, 'account_status' => 1, 'customer' => 1]);
        if ($userService) {
            $auth[] = 1;
        }
        try {
            /** @var DeliveryServiceServices $deliverServiceServices */
            $deliverServiceServices = app()->make(DeliveryServiceServices::class);
            $info = $deliverServiceServices->getDeliveryInfoByUid($uid);
            if ($info) {
                $auth[] = 2;
            }
        } catch (\Throwable $e) {
        }
        try {
            /** @var SystemStoreStaffServices $storeStaffServices */
            $storeStaffServices = app()->make(SystemStoreStaffServices::class);
            $info = $storeStaffServices->getStaffInfoByUid($uid);
            if ($info && $info['verify_status'] == 1) {
                $auth[] = 4;
                $store_id = $info['store_id'];
            }
        } catch (\Throwable $e) {
        }
        return [$auth, $store_id];
    }

    /**
     * 用户码获取待核销订单列表
     * @param int $uid
     * @param string $code
     * @param int $auth
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function userUnWriteoffOrder(int $uid, string $code, string $userType = 'user')
    {
        /** @var UserServices $userServices */
        $userServices = app()->make(UserServices::class);
        $userInfo = $userServices->getOne(['bar_code' => $code]);
        if (!$userInfo) {
            throw new ValidateException('该用户不存在');
        }
        [$auth, $storeId] = $this->checkUserAuth($uid);
        if ($auth) {//有核销身份
            $where = [];
            if (in_array(1, $auth)) {//客服
            } elseif (in_array(4, $auth)) {//店员
                if ($storeId) $where = ['store_id' => $storeId];
            } elseif (in_array(2, $auth)) {//配送员
                $where = ['delivery_uid' => $uid];
            }
            $unWriteoffOrder = $this->dao->getUnWirteOffList(['uid' => $userInfo['uid']] + $where, ['id']);
        } else {
            $unWriteoffOrder = [];
        }
        $data = [];
        if ($unWriteoffOrder) {
            foreach ($unWriteoffOrder as $item) {
                try {
                    $orderInfo = $this->writeoffOrderInfo($uid, '', $userType, $item['id']);
                } catch (\Throwable $e) {//无权限或其他异常不返回订单信息
                    $orderInfo = [];
                }
                if ($orderInfo) $data[] = $orderInfo;
            }
        }
        return $data;
    }

    /**
     * 获取核销订单信息
     * @param int $uid
     * @param string $code
     * @param int $auth
     * @param int $oid
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function writeoffOrderInfo(int $uid, string $code = '', string $userType = 'admin', int $oid = 0, int $staff_id = 0, int $auth = 0)
    {
        if ($oid) {
            //订单
            $orderInfo = $this->dao->getOne(['id' => $oid, 'is_del' => 0, 'is_user_del' => 0], '*', ['user', 'pink']);
            $order_type = 'order';
        } else {
            //订单
            $orderInfo = $this->dao->getOne(['verify_code' => $code, 'is_del' => 0, 'is_user_del' => 0], '*', ['user', 'pink']);
            $order_type = 'order';
        }

        if (!$orderInfo) {
            throw new ValidateException('Write off order does not exist');
        }
        if ($order_type == 'order' && !$orderInfo['paid']) {
            throw new ValidateException('订单还未完成支付');
        }
        if ($order_type == 'order' && $orderInfo['refund_status'] != 0) {
            throw new ValidateException('该订单状态暂不支持核销');
        }
		if ($order_type == 'order' && $this->dao->count(['pid' => $orderInfo['id']])) {//订单已拆分
			throw new ValidateException('该订单已拆分，请使用子订单核销');
		}

        $orderInfo['order_type'] = $order_type;
        $orderInfo = $orderInfo->toArray();
        //验证权限
        if ($userType != 'admin') $this->checkWriteoffAuth($uid, (int)$orderInfo['id'], $userType, 'order', [], $auth);

        /** @var StoreOrderCartInfoServices $cartServices */
        $cartServices = app()->make(StoreOrderCartInfoServices::class);
        $cartInfo = $cartServices->getCartInfoList(['oid' => $orderInfo['id']], ['id', 'oid', 'write_times', 'write_surplus_times', 'write_start', 'write_end']);
        $orderInfo['write_off'] = $orderInfo['write_times'] = 0;
        $orderInfo['write_day'] = '';
        $cart = $cartInfo[0] ?? [];
        if ($orderInfo['product_type'] == 4 && $cart) {//次卡商品
            $orderInfo['write_off'] = max(bcsub((string)$cart['write_times'], (string)$cart['write_surplus_times'], 0), 0);
            $orderInfo['write_times'] = $cart['write_times'] ?? 0;
            $start = $cart['write_start'] ?? 0;
            $end = $cart['write_end'] ?? 0;
            if (!$start && !$end) {
                $orderInfo['write_day'] = '不限时';
            } else {
                $orderInfo['write_day'] = ($start ? date('Y-m-d', $start) : '') . '/' . ($end ? date('Y-m-d', $end) : '');
            }
        }
        return $orderInfo;
    }

    /**
     * 获取订单商品信息
     * @param int $uid
     * @param int $id
     * @param string $userType
     * @param int $staff_id
     * @param bool $isCasher
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getOrderCartInfo(int $uid, int $id, string $userType = 'admin')
    {
        $orderInfo = $this->writeoffOrderInfo($uid, '', $userType, $id);
        $writeoff_count = 0;
        /** @var StoreOrderCartInfoServices $cartInfoServices */
        $cartInfoServices = app()->make(StoreOrderCartInfoServices::class);
        $where = [];
        if ($orderInfo['type'] == 11) {
            $where['cart_type'] = 2;
        }
        $cartInfo = $cartInfoServices->getCartColunm(['oid' => $orderInfo['id']] + $where, 'id,product_id,cart_id,cart_num,surplus_num,is_writeoff,cart_info,product_type,is_support_refund,cart_type,write_times,write_surplus_times,sku_unique');
        /** @var StoreReservationOrderServices $reservationOrderServices */
        $reservationOrderServices = app()->make(StoreReservationOrderServices::class);
        $pay_price = 0;
        $count = count($cartInfo);
        foreach ($cartInfo as $k => &$item) {
            $_info = is_string($item['cart_info']) ? json_decode($item['cart_info'], true) : $item['cart_info'];
            if (!isset($_info['productInfo'])) $_info['productInfo'] = [];
            //缩略图处理
            if (isset($_info['productInfo']['attrInfo'])) {
                $_info['productInfo']['attrInfo'] = get_thumb_water($_info['productInfo']['attrInfo']);
            }
            if ($orderInfo['type'] == 11) {
                if ($k > $count - 2) {
                    $_info['truePrice'] = bcsub((string)$orderInfo['pay_price'], (string)$pay_price, 2);
                } else {
                    $_info['truePrice'] = $cartInfoServices->setActualPaymentPrice($cartInfo, $item['product_id'],$item['sku_unique'], $orderInfo['pay_price']);
                    $pay_price = bcadd((string)$pay_price, (string)$_info['truePrice'], 4);
                }
            }
            $_info['productInfo'] = get_thumb_water($_info['productInfo']);
            $item['cart_info'] = $_info;
            $writeoffed_num = 0;
            if ($item['write_times'] > $item['write_surplus_times']) {
                $writeoffed_num = bcsub((string)$item['write_times'], (string)$item['write_surplus_times']);
                $writeoff_count = bcadd((string)$writeoff_count, (string)$writeoffed_num);
            }
            $item['surplus_num'] = $item['write_surplus_times'];
            $item['unservice_num'] = 0;
            if ($item['product_type'] == 6) {//预约商品
                $item['unservice_num'] = $reservationOrderServices->count(['oid' => $orderInfo['id'], 'cart_info_id' => $item['id'], 'status' => [0, 1], 'is_del' => 0, 'is_system_del' => 0]);
            }
            $item['writeoffed_num'] = max((int)bcsub((string)$writeoffed_num, (string)$item['unservice_num']), 0);
            unset($_info);
            if ($item['writeoffed_num'] <= 0 && $item['write_surplus_times'] == 0 && $item['is_writeoff'] == 0) {
                $item['is_writeoff'] = 1;
            }
        }
        $orderInfo['cart_count'] = count($cartInfo);
        $orderInfo['writeoff_count'] = $writeoff_count;
        $orderInfo['cart_info'] = $cartInfo;
        return $orderInfo;
    }

    /**
     * 核销订单
     * @param int $uid
     * @param array $orderInfo
     * @param array $cartIds
     * @param int $auth
     * @return array|null
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function writeoffOrder(int $uid, array $orderInfo, array $cartIds = [], string $orderType = 'admin', int $staff_id = 0)
    {
        if (!$orderInfo) {
            throw new ValidateException('订单不存在');
        }
        $key = md5('lock_order_writeoff_' . $orderInfo['id']);
        if (!CacheService::lock($key)) {
            throw new ValidateException('核销操作太过频繁，请稍后再试');
        }
        $cross_store_verification = (int)sys_config('cross_store_verification', 1);//跨店核销
        //默认正常订单
        $orderInfo['order_type'] = $orderInfo['order_type'] ?? 'order';
        $time = time();
        //验证核销权限
        $auth = $this->checkWriteoffAuth($uid ?: $staff_id, (int)$orderInfo['id'], $orderType);

		if ($this->dao->count(['pid' => $orderInfo['id']])) {//订单已拆分
			throw new ValidateException('该订单已拆分，请使用子订单核销');
		}
        if (!$orderInfo['verify_code'] || ($orderInfo['shipping_type'] != 2 && $orderInfo['delivery_type'] != 'send')) {
            throw new ValidateException('此订单不能被核销');
        }
        /** @var StoreOrderRefundServices $storeOrderRefundServices */
        $storeOrderRefundServices = app()->make(StoreOrderRefundServices::class);
        if ($storeOrderRefundServices->count(['store_order_id' => $orderInfo['id'], 'refund_type' => [0, 1, 2, 4, 5, 6], 'is_cancel' => 0, 'is_del' => 0])) {
            throw new ValidateException('订单有售后申请请先处理');
        }
        if (isset($orderInfo['pinkStatus']) && $orderInfo['pinkStatus'] != 2) {
            throw new ValidateException('拼团未完成暂不能核销!');
        }
        /** @var StoreOrderCartInfoServices $cartInfoServices */
        $cartInfoServices = app()->make(StoreOrderCartInfoServices::class);
        if ($orderInfo['status'] >= 2 && !$cartInfoServices->count(['oid' => $orderInfo['id'], 'is_writeoff' => 0])) {
            throw new ValidateException('订单已核销');
        }
        $store_id = $orderInfo['store_id'];
        if ($orderInfo['type'] == 3 && $orderInfo['activity_id'] && $orderInfo['pink_id']) {
            /** @var StorePinkServices $services */
            $services = app()->make(StorePinkServices::class);
            $res = $services->getCount([['id', '=', $orderInfo['pink_id']], ['status', '<>', 2]]);
            if ($res) throw new ValidateException('Failed to write off the group order');
        }

        $cartInfo = [];
        $where = [];
        if ($orderInfo['type'] == 11) {
            $where['cart_type'] = 2;
        }
        if ($cartIds) {//商城存在部分核销
            $ids = array_unique(array_column($cartIds, 'cart_id'));
            //订单下原商品信息
            $cartInfo = $cartInfoServices->getCartColunm(['oid' => $orderInfo['id'], 'cart_id' => $ids, 'is_writeoff' => 0] + $where, 'id,cart_id,cart_num,surplus_num,product_id,write_times,write_surplus_times,write_start,write_end,pay_price', 'cart_id');
            if (count($ids) != count($cartInfo)) {
                throw new ValidateException('订单中有商品已核销');
            }
            $price = 0;
            foreach ($cartIds as $cart) {
                $info = $cartInfo[$cart['cart_id']] ?? [];
                if (!$info) {
                    throw new ValidateException('核销商品不存在');
                }
                if ($cart['cart_num'] > $info['write_surplus_times']) {
                    throw new ValidateException('核销数量超出剩余总核销次数');
                }
                $price = bcadd((string)$price, bcmul(bcdiv((string)$info['pay_price'], (string)$info['write_times'], 4), (string)$cart['cart_num'], 2), 2);
            }
        } else {//整单核销
            $price = $orderInfo['pay_price'];
            $cartInfo = $cartInfoServices->getCartColunm(['oid' => $orderInfo['id'], 'is_writeoff' => 0] + $where, 'id,cart_id,cart_num,surplus_num,product_id,write_times,write_surplus_times,write_start,write_end', 'cart_id');
        }
        foreach ($cartInfo as $info) {
            if ($info['write_start'] && $time < $info['write_start']) {
                throw new ValidateException('还未到指定核销的开始时间，无法核销');
            }
            if ($info['write_end'] && $time > $info['write_end']) {
                throw new ValidateException('已经超过指定核销的结束时间，无法核销');
            }
        }

        $data = ['clerk_id' => $uid];
        $data['staff_id'] = $staff_id;
        $cartData = ['writeoff_time' => $time];
        if ($auth == 1) {//前端客服  下面数据暂时记录前端客服uid
            $data['staff_id'] = $uid ?? 0;
            $data['service_type'] = 1;
            $cartData['staff_id'] = $uid ?? 0;
        } else if ($auth == 2) {//配送员
            /** @var DeliveryServiceServices $deliverServiceServices */
            $deliverServiceServices = app()->make(DeliveryServiceServices::class);
            try {
                $deliveryInfo = $deliverServiceServices->getDeliveryInfoByUid($uid, $store_id ? 1 : 0, $store_id);
            } catch (\Throwable $e) {
                $deliveryInfo = $deliverServiceServices->getDeliveryInfoByUid($uid, 0);
            }
            if (!$deliveryInfo) throw new ValidateException('配送员不存在');
            $cartData['delivery_id'] = $deliveryInfo['id'] ?? 0;
            $data['staff_id'] = $deliveryInfo['id'] ?? 0;
            $data['delivery_time'] = time();
            $data['service_type'] = 3;
        } else if ($auth == 4) {//店员
            $data['service_type'] = 0;
            /** @var SystemStoreStaffServices $storeStaffServices */
            $storeStaffServices = app()->make(SystemStoreStaffServices::class);
            if ($uid) {//商城前端
                try {
                    $staffInfo = $storeStaffServices->getStaffInfoByUid($uid, $store_id);
                } catch (\Throwable $e) {
                    $staffInfo = $storeStaffServices->getStaffInfoByUid($uid);
                }
            } else {//门店后台
                $staffInfo = $storeStaffServices->getStaffInfo($staff_id);
                if ($store_id != $staffInfo['store_id'] && !$cross_store_verification) {
                    throw new ValidateException('订单不存在');
                }
                if ($staffInfo['verify_status'] != 1) {
                    throw new ValidateException('您暂无核销权限');
                }
                $data['clerk_id'] = $staffInfo['uid'];
            }
            if ($store_id != $staffInfo['store_id'] && $cross_store_verification) {
                $store_id = $staffInfo['store_id'];
            }
            $data['staff_id'] = $staffInfo['id'] ?? 0;
            $cartData['staff_id'] = $staffInfo['id'] ?? 0;
        } else {
            $data['service_type'] = 2;
        }
        $staff_id = $data['staff_id'];
        unset($data['staff_id']);
        $data = $this->transaction(function () use ($orderInfo, $staff_id, $data, $cartIds, $cartInfoServices, $cartData, $auth, $cartInfo, $price) {
            if ($cartIds) {//选择商品、件数核销
                $writeoffSum = 0;
                foreach ($cartIds as $cart) {
                    $write_surplus_num = $cartInfo[$cart['cart_id']]['write_surplus_times'] ?? 0;
                    if (!isset($cartInfo[$cart['cart_id']]) || !$write_surplus_num) continue;
                    if ($cart['cart_num'] >= $write_surplus_num) {//拆分完成
                        $cartData['write_surplus_times'] = 0;
                        $cartData['is_writeoff'] = 1;
                    } else {//拆分部分数量
                        $cartData['write_surplus_times'] = bcsub((string)$write_surplus_num, $cart['cart_num'], 0);
                        $cartData['is_writeoff'] = 0;
                    }
                    $writeoffSum += $cartData['write_surplus_times'];
                    //修改原来订单商品信息
                    $cartInfoServices->update(['oid' => $orderInfo['id'], 'cart_id' => $cart['cart_id']], $cartData);
                }
            } else {//整单核销
                //修改原来订单商品信息
                $cartData['is_writeoff'] = 1;
                $cartData['write_surplus_times'] = 0;
                $writeoffSum = 0;
                $cartInfoServices->update(['oid' => $orderInfo['id']], $cartData);

                if ($orderInfo['type'] == 12) {//预约单
                    /** @var StoreReservationOrderServices $reservationOrderService */
                    $reservationOrderService = app()->make(StoreReservationOrderServices::class);
                    //预约单中
                    $reservationOrderService->update(['oid' => $orderInfo['id'], 'status' => [0, 1]], ['status' => 2, 'service_end_time' => time()]);
                }
            }
            /** @var StoreOrderCreateServices $storeOrderCreateServices */
            $storeOrderCreateServices = app()->make(StoreOrderCreateServices::class);
            /** @var UserCardHolderServices $holderServices */
            $holderServices = app()->make(UserCardHolderServices::class);
            $verify_code = $storeOrderCreateServices->getStoreCode();
            if ($orderInfo['type'] == 11) {
                $writeoffSum = $cartInfoServices->sum(['oid' => $orderInfo['id'], 'cart_type' => 2], 'write_surplus_times');
                if ($writeoffSum <= 0) {
                    $cartData['is_writeoff'] = 1;
                    $cartData['write_surplus_times'] = 0;
                    $cartInfoServices->update(['oid' => $orderInfo['id'], 'cart_type' => 0], $cartData);
                }
            }
            if (!$cartInfoServices->count(['oid' => (int)$orderInfo['id'], 'is_writeoff' => 0])) {//全部核销
                if ($orderInfo['type'] == 8) {
                    $data['status'] = 3;
                } else {
                    $data['status'] = 2;
					$data['delivery_time'] = time();
                }
                /** @var StoreOrderTakeServices $storeOrdeTask */
                $storeOrdeTask = app()->make(StoreOrderTakeServices::class);
                $re = $storeOrdeTask->storeProductOrderUserTakeDelivery($orderInfo, false);
                if (!$re) {
                    throw new ValidateException('Write off failure');
                }
                if ($orderInfo['type'] == 12) {//预约单
                    $data['reservation_status'] = 2;
                }
                $code = [];
            } else {//部分核销
                $data['verify_code'] = $verify_code;
                $data['status'] = 5;
                $code['verify_code'] = $verify_code;
                if ($orderInfo['type'] == 12) {//预约单
                    $data['reservation_status'] = 1;
                }
            }
            if (!$this->dao->update($orderInfo['id'], $data)) {
                throw new ValidateException('Write off failure');
            }
            if ($orderInfo['type'] == 11 || $orderInfo['product_type'] == 4) {
                $holderServices->update(['oid' => $orderInfo['id']], ['write_surplus_times' => $writeoffSum] + $code);
            }
            return $data;
        });
        unset($data['delivery_time']);
        $data['staff_id'] = $staff_id;
        $data['store_id'] = $store_id;
        $data['price'] = $price;
        event('order.writeoff', [$orderInfo, $auth, $data, $cartIds, $cartInfo]);
        return $orderInfo;
    }

    /**
     * 次卡商品核销表单
     * @param int $id
     * @param int $staffId
     * @param int $cart_num
     * @return mixed
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function writeOrderFrom(int $id, int $staffId, int $cart_num = 1)
    {
        $orderInfo = $this->getOrderCartInfo(0, (int)$id);
        $cartInfo = $orderInfo['cart_info'] ?? [];
        if (!$cartInfo) {
            throw new ValidateException('核销订单商品信息不存在');
        }
        if ($orderInfo['product_type'] != 4) {
            throw new ValidateException('订单商品不支持此类型核销');
        }
        $name = ($cartInfo[0]['write_surplus_times'] ?? 0) . '/' . ($cartInfo[0]['write_times'] ?? 0);
        $f[] = Form::hidden('cart_id', $cartInfo[0]['cart_id'] ?? 0);
        $f[] = Form::input('name', '核销数：', $name)->disabled(true);
        $f[] = Form::number('cart_num', '本次核销数量：', min(max($cart_num, 1), $cartInfo[0]['write_surplus_times'] ?? 0))->min(1)->max($cartInfo[0]['write_surplus_times'] ?? 1);
        return create_form('次卡核销', $f, $this->url('/order/write/form/' . $id), 'POST');
    }

}
