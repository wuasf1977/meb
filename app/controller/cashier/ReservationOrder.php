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
namespace app\controller\cashier;

use app\Request;
use app\services\product\sku\StoreProductReservationTimeServices;
use app\services\order\{StoreOrderServices, StoreReservationOrderServices};
use think\facade\App;
use think\Response;

/**
 * 预约单控制器
 * Class ReservationOrder
 * @package app\controller\cashier
 */
class ReservationOrder extends AuthController
{

    /**
     * @var StoreOrderServices
     */
    protected $services;


	/**
	 * @param StoreReservationOrderServices $services
	 */
    public function __construct(App $app, StoreReservationOrderServices $services)
    {
		parent::__construct($app);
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
			[['reservation_type', 'd'], ''],//预约类型2：到店服务，3：上门服务
			['status', ''],//状态预-1：已取消0：待服务1：服务中2：已完成
			[['phone', 's'], '', '', 'search'],//筛选关键词
			[['oid', 'd'], 0],//订单ID
			['reservation_time', ''],//预约日期时间
			[['service_staff_id', 'd'], ''],//服务人员ID
			[['uid', 'd'], ''],//客户ID
		]);
		if ($where['reservation_time']) {
			$where['reservation_time'] = is_string($where['reservation_time']) ? strtotime($where['reservation_time']) : $where['reservation_time'];
		}
		if ($where['oid'] && $where['status'] == 0) {//某个订单的待服务
			$where['status'] = [0, 1];
		}
		$where['is_del'] = 0;
		$where['store_id'] = $this->storeId;
		return app('json')->successful($this->services->getSystemList($where));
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
		$reservationOrderInfo = $this->services->getReservationOrderInfo(0, (int)$id, (int)$this->storeId);
		$reservationOrderInfo['now_staff_id'] = $this->cashierId;//当前登录操作店员ID
		return app('json')->success($reservationOrderInfo);
	}

	/**
	 * 获取预约单商品可选时段
	 * @param Request $request
	 * @param $id
	 * @return Response
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function getReservationProductTime(Request $request, $id)
	{
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		$reservationOrder = $this->services->get($id);
		if (!$reservationOrder) {
			return app('json')->fail('预约单不存在');
		}
		/** @var StoreProductReservationTimeServices $reservationTimeServices */
		$reservationTimeServices = app()->make(StoreProductReservationTimeServices::class);
		$reservationTimeData = $reservationTimeServices->getList(['product_id' => $reservationOrder['product_id'], 'sku_unique' => $reservationOrder['sku_unique']]);
		return app('json')->success($reservationTimeData);
	}

	/**
	 * 修改预约单
	 * @param Request $request
	 * @param $id
	 * @return Response
	 */
	public function update(Request $request, $id)
	{
		$data = $request->getMore([
			['reservation_name', ''],//预约人昵称
			['reservation_phone', ''],//预约人手机
			['reservation_time', ''],//预约日期
			['reservation_time_id', ''],//预约时间段ID
			['service_staff_id', ''],//服务人员ID
			['reservation_address', ''],//上门地址
		]);
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		if ($data['reservation_address']) {
			$data['reservation_address'] = str_replace('/',  ' ', $data['reservation_address']);
		}
		$this->services->updateReservationOrder((int)$id, $data);
		return app('json')->success('修改成功');
	}

	/**
	 * 设置预约服务状态
	 * @param Request $request
	 * @param $id
	 * @return Response
	 */
	public function setServiceStatus(Request $request, $id)
	{
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		[$service_staff_id, $status] = $request->getMore([
			['service_staff_id', 0],//服务人员ID
			['status', 1],//状态 1开始服务2结束服务
		],true);
        $where['store_id'] = $this->storeId;
		$this->services->setServiceStatus(0, (int)$id, (int)$status, (int)$service_staff_id, $where);
		return app('json')->success('操作成功');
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
		$this->services->cancelReservationOrder(0, (int)$id, false);
		return app('json')->success('取消成功');
	}

	/**
	 * 删除预约单
	 * @param Request $request
	 * @param $id
	 * @return Response
	 */
	public function delReservationOrder(Request $request, $id)
	{
		if (!strlen(trim($id))) return app('json')->fail('参数错误');
		$this->services->delReservationOrder(0,(int)$id);
		return app('json')->success('删除成功');
	}

    /**
     * 看板数据
     * @param Request $request
     * @return Response
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function noticeBoardData(Request $request)
    {
        $where = $request->getMore([
            [['reservation_type', 'd'], ''],//预约类型2：到店服务，3：上门服务
            ['reservation_time', ''],//预约日期时间
            [['service_staff_id', 'd'], ''],//服务人员ID
            ['reservation_phone', ''],//客户手机号
        ]);
        if(!$where['reservation_time']) return app('json')->fail('缺少时间参数！');
        $where['reservation_time'] = is_string($where['reservation_time']) ? strtotime($where['reservation_time']) : $where['reservation_time'];
        $where['is_del'] = 0;
		$where['status'] = [0, 1, 2];
        $where['store_id'] = $this->storeId;
        return app('json')->successful($this->services->getNoticeBoardData($where));
    }

}
