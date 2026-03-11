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

use app\services\agent\SystemRegionAgentServices;
use app\services\system\admin\SystemAdminServices;
use app\services\system\SystemRoleServices;
use think\facade\App;
use app\controller\admin\AuthController;
use app\services\store\SystemStoreServices;

/**
 * 区域代理控制器
 * Class SystemRegionAgent
 * @package app\controller\admin\v1\store
 */
class SystemRegionAgent extends AuthController
{
    /**
     * 构造方法
     * SystemRegionAgent constructor.
     * @param App $app
     * @param SystemRegionAgentServices $services
     */
    public function __construct(App $app, SystemRegionAgentServices $services)
    {
        parent::__construct($app);
        $this->services = $services;
    }

	/**
	 * 获取所有区域已经选择的城市数据
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function getRegionCity()
	{
		[$region_id] = $this->request->getMore([
			['region_id', 0],//区域ID
		], true);
		$region = $this->services->getList(['is_del' => 0, 'not_id' => $region_id], 'id,recommend_region');
		$regionCity = [];
		$recommendRegion = [];
		if ($region) {
			foreach ($region as $item) {
				$recommendRegion = array_merge($recommendRegion, $item['recommend_region']);
				foreach ($item['recommend_region'] as $city) {
					$regionCity[] = end($city);
				}
			}
		}
		$recommendRegion = array_merge(array_unique(array_reduce($recommendRegion, function($carry, $item) {
			return array_merge($carry, $item);
		}, [])));
		return $this->success(['region' => $recommendRegion, 'city' => array_merge(array_unique($regionCity))]);
	}

	/**
	 * 获取区域代理商cascader格式数据
	 * @param $type
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function cascader_list($type = 1)
	{
		$where = [];
		if ($this->adminType == 3 && $this->agentId) {//当前登录区域
			$where['id'] = $this->agentId;
		}
		return $this->success($this->services->cascaderList($where, $type));
	}

	/**
	 * 获取区域
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function allAgent()
	{
		$where = $this->request->getMore([
			['is_show', ''],//是否显示
		]);
		$where['is_del'] = 0;
		return $this->success($this->services->getAllRegion($where));
	}

    /**
     * 获取门店区域列表
     * @return mixed
     */
    public function index()
    {
        $where = $this->request->getMore([
			['pid', 0],//父级ID
            ['keyword', ''],//关键字
			['agent_admin', ''],//管理员搜索
            [['is_show', 'd'], ''],//状态
			[['is_alone', 'd'], ''],//是否隔离
        ]);
        $where['is_del'] = 0;
		if (!$where['pid'] && $this->adminType == 3 && $this->agentId) {//当前登录区域
			$where['id'] = $this->agentId;
			if ($where['pid'] == 0) {//未选择上级，查询当前
				unset($where['pid']);
			}
		}
        return $this->success($this->services->getRegionAgentList($where));
    }


	/**
	 * 区域详情
	 * @param SystemStoreServices $storeServices
	 * @param $id
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function info(SystemStoreServices $storeServices, $id)
	{
		$id = (int)$id;
		if (!$id) return $this->fail('数据不存在');
		$info = $this->services->get((int)$id, ['*'], ['admin' => function($query) {
			$query->field('id,uid,account,admin_type,relation_id,real_name')->with(['user' => function($q) {
				$q->field('uid')->field('uid,avatar,nickname');
			}]);
		}]);
		if (!$info) {
			return $this->fail('数据不存在');
		}
		$info['account'] = $info['admin']['account'] ?? '';
		$info['admin_name'] = $info['admin']['real_name'] ?? '';
		$info['userInfo'] = $info['admin']['user'] ?? [];
		$info = $info->toArray();
		unset($info['admin']);
		$pid = 0;
		if ($info['pid']) {//有上级
			$pInfo = $this->services->get((int)$info['pid']);
			$pid = $pInfo['pid'] ?? 0;
		}
		$info['pid'] = $pid ? [$pid, $info['pid']] : [$info['pid']];
		$field = ['id', 'cate_id', 'region_id', 'name', 'phone', 'address', 'detailed_address', 'image', 'is_show', 'day_time', 'day_start', 'day_end'];
		$storeList = $storeServices->getStoreList(['is_del' => 0, 'region_id' => $id], $field, '', '', 0, ['categoryName']);
		$info['stores'] = $storeList['list'] ?? [];
		return $this->success($info);
	}

	/**
	 * 设置区域是否隔离
	 * @param $id
	 * @param $is_alone
	 * @return mixed
	 */
	public function setAlone(SystemStoreServices $storeServices, $id = '', $is_alone = '')
	{
		if($is_alone === '' || $id === '') return $this->fail('缺少参数');
		$res = $this->services->update((int)$id, ['is_alone' => (int)$is_alone]);
		$storeServices->update(['region_id' => $id], ['is_region_alone' => (int)$is_alone]);
		return $this->success('设置成功');
	}


    /**
     * 设置单个门店是否显示
     * @param string $is_show
     * @param string $id
     * @return json
     */
    public function setShow($id = '', $is_show = '')
    {
        if($is_show === '' || $id === '') return $this->fail('缺少参数');
        $res = $this->services->update((int)$id, ['is_show' => (int)$is_show]);
		return $this->success('设置成功');
    }


	/**
	 * @param $id
	 * @return mixed
	 */
    public function save(SystemStoreServices $storeServices, SystemAdminServices $adminServices, SystemRoleServices $roleServices, $id = 0)
    {
        $data = $this->request->postMore([
			['pid', []],//上级区域
			[['name', 's'], ''],//区域代理商名称
			[['uid', 'd'], 0],//关联用户uid
			['image', ''],//绑定商城用户uid
			[['nickname', 's'], ''],//昵称
			['phone', ''],//联系人电话
			[['account', 's'], ''],//管理员账号
			['pwd', ''],//管理员密码
			['conf_pwd', ''],//管理员确认密码
            ['sort', 0],
            ['is_alone', ''],
            ['is_show', 1],
			['recommend_region', ''],//推荐区域
            ['store_id', ''],
        ]);
		$this->validate($data, \app\validate\agent\SystemRegionAgentValidate::class, $id ? 'update' : 'save');
		$id = (int)$id;
		$data['pid'] = end($data['pid']);
		if ($data['pid']) {//下级区域默认不隔离
			$data['is_alone'] = 0;
		}
		$data['store_id'] = is_string($data['store_id']) ? stringToIntArray($data['store_id']) : $data['store_id'];
		$province_id = $city_id = $area_id = [];
		foreach ($data['recommend_region'] as $region) {
			$province_id[] = array_shift($region);
			$count = count($region);
			switch ($count) {
				case 0:
					break;
				case 1:
					$city_id[] = array_shift($region);
					break;
				case 2:
					$city_id[] = $region[0];
					$area_id[] = end($region);
			}
		}
		$data['province_id'] = implode(',', array_unique($province_id));
		$data['city_id'] = implode(',', array_unique($city_id));
		$data['area_id'] = implode(',', array_unique($area_id));
		$data['level'] = 1;
		$parentAgent = [];
		if ($data['pid']) {
			if ($id && $id == $data['pid']) {
				return $this->fail('上级区域不能是自己');
			}
			$parentAgent = $this->services->get($data['pid']);
			if (!$parentAgent) {
				return $this->fail('上级区域不存在');
			}
			if ($parentAgent['pid'] && $parentAgent['pid'] == $id) {
				return $this->fail('不能互为上级');
			}
			if ($id && $this->services->count(['pid' => $id, 'is_del' => 0]) && $parentAgent['pid']) {//超过三层层级
				return $this->fail('最大层级为三级');
			}
			$data['level'] = $parentAgent['level'] + 1;
		}
		$this->services->transaction(function () use ($id, $data, $roleServices, $adminServices, $storeServices) {
			if ($id) {
				$this->services->update($id, $data);
			} else {
				$data['add_time'] = time();
				$res = $this->services->save($data);
				if (!$res) {
					return $this->fail('保存失败');
				}
				$id = (int)$res->id;
			}
			//代理商超级管理员信息
			$agentAdminData = [
				'admin_type' => 3,
				'relation_id' => $id,
				'level' => 0,
				'status' => 1,
				'id_del' => 0,
				'uid' => $data['uid'],
				'account' => $data['account'],
				'phone' => $data['phone'],
				'real_name' => $data['nickname'],
				'roles' => $roleServices->getRegionAgentRole()['id'] ?? 0
			];
			if ($data['pwd']) {
				if (!$data['conf_pwd']) {
					return app('json')->fail('请输入确认密码');
				}
				if ($data['pwd'] != $data['conf_pwd']) {
					return app('json')->fail('两次输入的密码不一致');
				}
				$agentAdminData['pwd'] = $this->services->passwordHash($data['pwd']);
			}
			unset($data['conf_pwd'], $data['image'], $data['account'], $data['uid']);
			//获取代理商超级管理员
			$agentAdmin = $adminServices->getOne(['admin_type' => 3, 'relation_id' => $id, 'level' => 0, 'status' => 1, 'is_del' => 0]);
			if ($agentAdmin) {//存在修改
				//修改账号
				if (isset($agentAdminData['account']) && $agentAdminData['account'] != $agentAdmin['account'] && $adminServices->isAccountUsable($agentAdminData['account'], (int)$agentAdmin['id'], 3)) {
					return app('json')->fail('管理员账号已存在');
				}
				if (isset($agentAdminData['phone']) && $agentAdminData['phone'] != $agentAdmin['phone'] && $adminServices->count(['phone' => $data['phone'], 'admin_type' => 3, 'is_del' => 0])) {
					return app('json')->fail('管理员电话已存在');
				}
				$adminServices->update($agentAdmin['id'], $agentAdminData);
			} else {//不存在添加
				if ($adminServices->count(['account' => $agentAdminData['account'], 'admin_type' => 3, 'is_del' => 0])) {
					return app('json')->fail('管理员账号已存在');
				}
				if ($adminServices->count(['phone' => $data['phone'], 'admin_type' => 3, 'is_del' => 0])) {
					return app('json')->fail('管理员电话已存在');
				}
				$agentAdminData['add_time'] = time();
				$adminServices->save($agentAdminData);
			}
			//清除之前的绑定关系
			$storeServices->update(['region_id' => $id], ['region_id' => 0, 'is_region_alone' => 0]);
			//重新绑定
			if ($data['store_id']) $storeServices->update(['id' => $data['store_id']], ['region_id' => $id, 'is_region_alone' => $data['is_alone']]);
			$this->services->setRegionAgentStoreId((int)$id);
		});
        return $this->success('操作成功!');
    }

	/**
	 * 删除区域代理商
	 * @param SystemStoreServices $storeServices
	 * @param SystemAdminServices $adminServices
	 * @param SystemRoleServices $roleServices
	 * @param $id
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
    public function delete(SystemStoreServices $storeServices, SystemAdminServices $adminServices, SystemRoleServices $roleServices, $id)
    {
		$id = (int)$id;
        if (!$id) return $this->fail('数据不存在');
        $storeInfo = $this->services->get($id);
        if (!$storeInfo) {
            return $this->fail('数据不存在');
        }
		if ($this->services->count(['pid' => $id, 'is_del' => 0])) {
			return $this->fail('请先删除下级区域');
		}
		if ($storeInfo['is_del'] == 0) {
			$this->services->update($id, ['is_del' => 1]);
		}
		//清空区域下管理员
		$adminServices->delete(['admin_type' => 3, 'relation_id' => $id]);
		//清空区域下角色
		$roleServices->delete(['type' => 3, 'relation_id' => $id]);
		//清空门店绑定该区域
		$storeServices->update(['region_id' => $id], ['region_id' => 0, 'is_region_alone' => 0]);
		$this->services->setRegionAgentStoreId((int)$id);
		return $this->success('删除区域代理商!');
    }


	/**
	 * 区域删除关联门店
	 * @param SystemStoreServices $storeServices
	 * @param $id
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function delStore(SystemStoreServices $storeServices, $id)
	{
		$id = (int)$id;
		if (!$id) return $this->fail('数据不存在');
		[$store_id] = $this->request->postMore([
			['store_id', ''],//门店类型1：自营2加盟
		], true);
		$store_id = stringToIntArray($store_id);
		if (!$store_id) {
			return $this->fail('请选择门店');
		}
		$info = $this->services->get($id);
		$storeIds = is_string($info['store_id']) ? explode(',', $info['store_id']) : $info['store_id'];
		$newStoreIds = array_diff($storeIds, $store_id);
		//修改区域绑定门店数据
		$this->services->update($id, ['store_id' => $newStoreIds]);
		//修改门店绑定区域数据
		$storeServices->update(['id' => $store_id, 'region_id' => $id], ['region_id' => 0, 'is_region_alone' => 0]);
		//更新代理商关联门店ID
		$this->services->setRegionAgentStoreId((int)$id);
		return $this->success('操作成功!');
	}


	/**
	 * 区域代理登录
	 * @param SystemAdminServices $services
	 * @param $id
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function agentLogin(SystemAdminServices $services, $id)
	{
		$agentInfo = $this->services->get($id);
		if (!$agentInfo) {
			return $this->fail('登录的区域代理商不存在');
		}
		$agentAdmin = $services->getOne(['admin_type' => 3, 'relation_id' => $id, 'level' => 0, 'status' => 1, 'is_del' => 0]);
		if (!$agentAdmin) {
			return $this->fail('区域代理商超级管理员异常');
		}
		return $this->success($services->login($agentAdmin['account'], '', 'agent', false, '3'));
	}
}
