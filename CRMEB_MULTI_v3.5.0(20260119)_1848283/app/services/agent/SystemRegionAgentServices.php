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
namespace app\services\agent;

use app\dao\agent\SystemRegionAgentDao;
use app\dao\store\SystemStoreRegionDao;
use app\services\BaseServices;
use app\services\other\CityAreaServices;
use app\services\store\SystemStoreServices;
use app\services\system\admin\SystemAdminServices;


/**
 * 区域代理商
 * Class SystemRegionAgentServices
 * @package app\services\agent
 * @mixin SystemStoreRegionDao
 */
class SystemRegionAgentServices extends BaseServices
{
    /**
     * 构造方法
     * SystemRegionAgentServices constructor.
     * @param SystemRegionAgentDao $dao
     */
    public function __construct(SystemRegionAgentDao $dao)
    {
        $this->dao = $dao;
    }


	/**
	 * 根据uid查询绑定区域代理商
	 * @param int $uid
	 * @param int $agentId
	 * @return array|\think\Model|null
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function getRegionAgentByUid(int $uid, int $agentId = 0)
	{
		$where = ['uid' => $uid, 'admin_type' => 3,'is_del' => 0, 'status' => 1];
		/** @var SystemAdminServices $systemAdminServices */
		$systemAdminServices = app()->make(SystemAdminServices::class);
		if ($agentId) $where['relation_id'] = $agentId;
		$info = $systemAdminServices->getOne($where);
		$agentInfo = [];
		$agentId = $info['relation_id'] ?? 0;
		if ($agentId) {
			$agentInfo = $this->dao->get($agentId);
		}
		return $agentInfo ? $agentInfo->toArray() : $agentInfo;
	}

	/**
	 * 获取当前区域代理商下门店ID
	 * @param int $id
	 * @return array|false|mixed|string[]
	 */
	public function getRegionAgentStoreId(int $id)
	{
		$store_id = $this->dao->value(['id' => $id], 'store_id');
		if ($store_id) {
			$store_id = is_string($store_id) ? explode(',', $store_id) : $store_id;
		} else {
			$store_id = [];
		}
		return $store_id;
	}

	/**
	 * 更新区域关联门店IDS
	 * @param int $id
	 * @return bool
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function setRegionAgentStoreId(int $id)
	{
		$agent = $this->dao->get(['id' => $id]);
		$storeIds = [];
		if ($agent && $agent['is_del'] == 0) {//未删除
			$agentStoreIds = is_string($agent['store_id']) ? explode(',', $agent['store_id']) : $agent['store_id'];
			/** @var  $storeServices */
			$storeServices = app()->make(SystemStoreServices::class);
			$storeIds = $storeServices->getColumn(['region_id' => $id], 'id');
			$storeIds = array_intersect($storeIds, $agentStoreIds);
		}
		$this->dao->update($id, ['store_id' => $storeIds]);
		if ($agent['pid']) {//有上级
			$parentAgent = $this->dao->get(['id' => $agent['pid']]);
			if ($parentAgent) {
				$pStoreIds = is_string($parentAgent['store_id']) ? explode(',', $parentAgent['store_id']) : $parentAgent['store_id'];
				$storeIds = array_unique(array_merge($storeIds, $pStoreIds));
			}
			$this->dao->update($parentAgent['id'], ['store_id' => $storeIds]);
			if ($parentAgent['pid']) {//有上级
				//顶级区域代理
				$topAgent = $this->dao->get(['id' => $parentAgent['pid']]);
				if ($topAgent) {
					$tStoreIds = is_string($topAgent['store_id']) ? explode(',', $topAgent['store_id']) : $topAgent['store_id'];
					$storeIds = array_unique(array_merge($storeIds, $tStoreIds));
					$this->dao->update($topAgent['id'], ['store_id' => $storeIds]);
				}
			}
		}
		return true;
	}

	/**
	 * 	获取所有区域
	 * @param array $where
	 * @return array
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function getAllRegion(array $where = [])
	{
		return $this->dao->getList($where, 'id,name');
	}

	/**
	 * 获取区域cascader
	 * @param array $where
	 * @param $type
	 * @return array|array[]
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function cascaderList(array $where = [], $type = 1)
	{
		if ($type == 1) {
			$top = true;
		} else {
			$top = false;
		}
		$menus = [];
		$where['is_del'] = 0;
		$where['is_show'] = 1;
		$list = get_tree_children($this->dao->getList($where,'id as value,name as label,pid'), 'children', 'value');
		if ($top) {
			$menus = [['value' => 0, 'label' => '顶级区域代理商']];
			foreach ($list as &$item) {
				if (isset($item['children']) && $item['children']) {
					foreach ($item['children'] as &$val) {
						if (isset($val['children']) && $val['children']) {
							unset($val['children']);
						}
					}
				}
			}
		}
		$menus = array_merge($menus, $list);
		return $menus;
	}


	/**
	 * 获取区域列表
	 * @param array $where
	 * @return array
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function getRegionAgentList(array $where)
	{
		[$page, $limit] = $this->getPageValue();
		$list = $this->dao->getList($where, '*', $page, $limit, ['admin' => function($query) {
			$query->field('id,admin_type,relation_id,real_name,account');
		}, 'children']);
		/** @var CityAreaServices $cityAreaServices */
		$cityAreaServices = app()->make(CityAreaServices::class);
		$city = $cityAreaServices->getColumn([], 'id,name', 'id');
		if ($list) {
			foreach ($list as &$item) {
				$recommend_region_name = [];
				if ($item['recommend_region']) {
					foreach ($item['recommend_region'] as $region) {
						$recommend_region_name_one = [];
						foreach ($region as $id) {
							$recommend_region_name_one[] = $city[$id]['name'] ?? '';
						}
						$recommend_region_name[] = implode('/', $recommend_region_name_one);
					}
				}
				$item['recommend_region'] = implode('；', $recommend_region_name);
				$item['admin_name'] = $item['admin']['account'] ?? '';
				if (isset($item['children']) && $item['children']) {
					$item['children'] = [];
					$item['loading'] = false;
					$item['_loading'] = false;
				} else {
					unset($item['children']);
				}
				$item['store_id'] = is_string($item['store_id']) ? explode(',', $item['store_id']) : $item['store_id'];
				$item['store_count'] = count($item['store_id']);
				unset($item['admin']);
			}
		}
		$count = $this->dao->count($where);
		return compact('list', 'count');
	}

	/**
	 * 根据城市查询所在门店区域
	 * @param array $cityIds
	 * @return int
	 */
	function getRegionByCity(array $cityIds)
	{
		$region = 0;
		if (!$cityIds) {
			return $region;
		}
		$count = count($cityIds);
		$keys = [3 => ['area_id', 'city_id', 'province_id'], '2' => ['city_id', 'province_id'], 1 => ['province_id']];
		$fileds = $keys[$count] ?? '';
		if (!$fileds) {
			return $region;
		}
		$ids = array_reverse($cityIds);

		foreach ($ids as $key => $id) {
			$filed = $fileds[$key] ?? '';
			$where = ['is_del' => 0];
			if ($filed) {
				$where[$filed] = $id;
				$regionInfo = $this->dao->getRegion($where);
				if ($regionInfo) {
					$region = $regionInfo['id'];
					break;
				}
			}
		}
		return $region;
	}

}
