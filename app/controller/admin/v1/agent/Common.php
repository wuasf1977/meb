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
namespace app\controller\admin\v1\agent;

use app\controller\admin\AuthController;
use app\services\agent\SystemRegionAgentServices;
use app\services\order\agent\AgentOrderServices;
use app\services\store\SystemStoreServices;


/**
 * 公共接口基类 主要存放公共接口
 * Class Common
 * @package app\controller\admin
 */
class Common extends AuthController
{

	/**
	 * 获取区域内所有门店
	 * @param SystemStoreServices $services
	 * @param SystemRegionAgentServices $regionAgentServices
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function storeList(SystemStoreServices $services, SystemRegionAgentServices $regionAgentServices)
	{
		$storeIds = $regionAgentServices->getRegionAgentStoreId((int)$this->agentId);
		$data = [];
		if ($storeIds) {
			$data = $services->getColumn(['id' => $storeIds, 'is_del' => 0, 'is_show' => 1], 'id,name');
		}
		return $this->success($data);
	}

	/**
	 * 代理商首页头部统计数据
	 * @param AgentOrderServices $agentOrderServices
	 * @param SystemRegionAgentServices $regionAgentServices
	 * @return mixed
	 */
    public function homeStatics(AgentOrderServices $agentOrderServices, SystemRegionAgentServices $regionAgentServices)
    {
		$where = $this->request->getMore([
			['store_id', ''],
			['data', '', '', 'time']
		]);
		if (!$where['store_id']) {//区域代理商下所有门店
			$storeIds = $regionAgentServices->getRegionAgentStoreId((int)$this->agentId);
			$where['store_id'] = $storeIds;
		}
        return $this->success($agentOrderServices->homeStatics($where));
    }

	/**
	 * 订单图表
	 * @param AgentOrderServices $agentOrderServices
	 * @param SystemRegionAgentServices $regionAgentServices
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
    public function orderChart(AgentOrderServices $agentOrderServices, SystemRegionAgentServices $regionAgentServices)
    {
		$where = $this->request->getMore([
			['store_id', ''],
			['data', '', '', 'time'],//默认30天
		]);
		if (!$where['store_id']) {//区域代理商下所有门店
			$storeIds = $regionAgentServices->getRegionAgentStoreId((int)$this->agentId);
			$where['store_id'] = $storeIds;
		}
        return $this->success($agentOrderServices->orderCharts($where));
    }

	/**
	 * 门店统计、排行
	 * @param AgentOrderServices $agentOrderServices
	 * @return mixed
	 */
    public function storeChart(AgentOrderServices $agentOrderServices, SystemRegionAgentServices $regionAgentServices)
    {
		$where = $this->request->getMore([
			['data', '', '', 'time']
		]);
		//区域代理商下所有门店
		$storeIds = $regionAgentServices->getRegionAgentStoreId((int)$this->agentId);
		$result = [];
		if ($storeIds) {
			$where['store_id'] = $storeIds;
			$result = $agentOrderServices->storeChart($where);
		}
        return $this->success($result);
    }


}
