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
namespace app\controller\api\store\order;

use app\Request;
use app\services\store\SystemStoreStaffServices;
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
	 * @var int
	 */
	protected int $uid;
	/**
	 * 门店店员信息
	 * @var array
	 */
	protected array $staffInfo;
	/**
	 * 门店id
	 * @var int|mixed
	 */
	protected $store_id;

	/**
	 * 门店店员ID
	 * @var int|mixed
	 */
	protected $staff_id;


	/**
	 * @param StoreReservationOrderServices $services
	 * @param Request $request
	 */
    public function __construct(StoreReservationOrderServices $services, Request $request)
    {
        $this->services = $services;
		$this->uid = (int)$request->uid();
		$this->getStaffInfo();
    }

	/**
	 * @return void
	 */
	protected function getStaffInfo()
	{
		try {
			/** @var SystemStoreStaffServices $staffServices */
			$staffServices = app()->make(SystemStoreStaffServices::class);
			$staffInfo = $staffServices->getStaffInfoByUid($this->uid)->toArray();
		} catch (\Throwable $e) {
			$staffInfo = [];
		}
		$this->staffInfo = $staffInfo;
		$this->store_id = (int)($this->staffInfo['store_id'] ?? 0);
		$this->staff_id = (int)($this->staffInfo['id'] ?? 0);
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
			['is_manager', 0],//是否是店长
			['status', ''],//状态
			[['search', 's'], ''],//筛选关键词
			[['oid', 'd'], 0],//订单ID
		]);
		$is_manager = $where['is_manager'];
		unset($where['is_manager']);
		if (!$where['oid']) {
			$where['store_id'] = $this->store_id;
			if (!$is_manager && $this->staffInfo && !$this->staffInfo['is_manager']) {
				$where['service_staff_id'] = $this->staff_id;
			}
		}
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
		$reservationOrderInfo = $this->services->getReservationOrderInfo(0, (int)$id, (int)$this->store_id);
		$reservationOrderInfo['now_staff_id'] = $this->staff_id;//当前登录操作店员ID
		return app('json')->success($reservationOrderInfo);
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
		[$status, $service_describe, $service_images] = $request->getMore([
			['status', 1],//状态 1开始服务2结束服务
			['service_describe', ''],//服务描述
			['service_images', ''],//服务凭证
		],true);
        $this->store_id = (int)($this->staffInfo['store_id'] ?? 0);
		$this->services->setServiceStatus(0, (int)$id, (int)$status, (int)$this->staff_id, ['service_describe' => $service_describe, 'service_images' => $service_images, 'store_id' => $this->store_id]);
		return app('json')->success('操作成功');
	}




}
