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
namespace app\controller\api\v1\order;

use app\Request;
use app\services\order\{
	StoreOrderServices,
	StoreReservationOrderServices};
use think\Response;

/**
 * 预约单控制器
 * Class StoreReservationOrder
 * @package app\controller\api\order
 */
class StoreReservationOrder
{

    /**
     * @var StoreOrderServices
     */
    protected $services;


    /**
     * StoreReservationOrder constructor.
     * @param StoreReservationOrderServices $services
     */
    public function __construct(StoreReservationOrderServices $services)
    {
        $this->services = $services;
    }

	/**
	 * 获取预约单列表
	 * @param Request $request
	 * @return Response
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function reservationList(Request $request)
	{
		$where = $request->getMore([
			['status', ''],//状态
			[['search', 's'], ''],//筛选关键词
			[['oid', 'd'], 0],//订单ID
		]);
		$where['uid'] = (int)$request->uid();
		$where['is_del'] = 0;
		return app('json')->successful($this->services->getReservationOrderList($where));
	}

	/**
	 * 预约单详情
	 * @param Request $request
	 * @param $id
	 * @return Response
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function detail(Request $request, $id)
	{
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		$uid = (int)$request->uid();
		return app('json')->success($this->services->getReservationOrderInfo($uid, (int)$id));
	}

	/**
	 * 订单信息（售后预约）
	 * @param Request $request
	 * @param StoreOrderServices $orderServices
	 * @param $id
	 * @return Response
	 */
	public function getOrderInfo(Request $request, $id)
	{
		[$cart_info_id] = $request->postMore([
			[['cart_info_id', 'd'], 0],//订单商品ID
		], true);
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		$uid = (int)$request->uid();
		return app('json')->success($this->services->getOrderInfo($uid, (int)$id, (int)$cart_info_id));
	}

    /**
     * 切换门店获取该商品信息
     * @param Request $request
     * @return Response
     */
    public function switchGoodsInfo(Request $request)
    {
        [$store_id,$pid,$unique] = $request->postMore([
            [['store_id', 'd'], 0],//门店ID
            [['pid', 'd'], 0],//平台商品ID
            ['unique', ''],//唯一值
        ], true);
        if (!$store_id || !$pid) return app('json')->fail('参数错误');
        return app('json')->success($this->services->getSwitchGoodsInfo($store_id,$pid,$unique));
    }

	/**
	 * 创建预约单
	 * @param Request $request
	 * @param $id
	 * @return Response
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function createReservationOrder(Request $request, $id)
	{
		$data = $request->postMore([
			[['cart_num', 'd'], 1],//预约数量
			['reservation_time', ''],//预约日期
			[['reservation_time_id', 'd'], 0],//预约商品时段ID
			['custom_form', []],//补充信息
			[['cart_info_id', 'd'], 0],//订单商品ID
			['service_staff_id', 0],//服务人员ID
			['store_id', 0],//门店ID
		]);
		$uid = (int)$request->uid();

		$this->services->setItem('is_check_order', 1);
		$ids = $this->services->createReservationOrder($uid,(int)$id, $data);
		$this->services->reset();

		return app('json')->success('预约成功', $ids);
	}


	/**
	 * 取消预约单
	 * @param Request $request
	 * @param $id
	 * @return Response
	 */
	public function cancelReservationOrder(Request $request, $id)
	{
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		$uid = (int)$request->uid();
		$this->services->cancelReservationOrder($uid,(int)$id);
		return app('json')->success('取消成功');
	}

	/**
	 * 已取消预约单删除
	 * @param Request $request
	 * @param $id
	 * @return Response
	 */
	public function delReservationOrder(Request $request, $id)
	{
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		$uid = (int)$request->uid();
		$this->services->delReservationOrder($uid,(int)$id);
		return app('json')->success('删除成功');
	}



}
