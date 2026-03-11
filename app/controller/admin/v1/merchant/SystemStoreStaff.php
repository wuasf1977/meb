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
namespace app\controller\admin\v1\merchant;

use app\services\agent\SystemRegionAgentServices;
use app\services\store\SystemStoreServices;
use app\services\store\SystemStoreStaffServices;
use app\services\store\finance\StaffFlowingWaterServices;
use app\services\user\UserServices;
use think\facade\App;
use app\controller\admin\AuthController;

/**
 * 店员
 * Class SystemStoreStaff
 * @package app\controller\admin\v1\merchant
 */
class SystemStoreStaff extends AuthController
{
    /**
     * 构造方法
     * SystemStoreStaff constructor.
     * @param App $app
     * @param SystemStoreStaffServices $services
     */
    public function __construct(App $app, SystemStoreStaffServices $services)
    {
        parent::__construct($app);
        $this->services = $services;
    }

	/**
	 * 获取店员列表
	 * @param SystemRegionAgentServices $regionAgentServices
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
    public function index(SystemRegionAgentServices $regionAgentServices)
    {
        $where = $this->request->getMore([
            [['store_id', 'd'], 0],
        ]);
		if (!$where['store_id'] && $this->adminType == 3 && $this->agentId) {//区域代理商登录
			$storeIds = $regionAgentServices->getRegionAgentStoreId((int)$this->agentId);
			if ($storeIds) {
				$where['store_id'] = $storeIds;
			} else {
				return $this->success(['list' => [], 'count' => 0]);
			}
		}
        return $this->success($this->services->getStoreStaffList($where, ['store', 'user']));
    }

	/**
	 * 获取店员列表
	 * @param SystemRegionAgentServices $regionAgentServices
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
    public function getStoreStaffList(SystemRegionAgentServices $regionAgentServices)
    {
        $where = $this->request->getMore([
            ['store_id', 0],
            ['keyword', ''],
        ]);
        $where['status'] = 1;
        $where['is_del'] = 0;
		if (!$where['store_id'] && $this->adminType == 3 && $this->agentId) {//区域代理商登录
			$storeIds = $regionAgentServices->getRegionAgentStoreId((int)$this->agentId);
			if ($storeIds) {
				$where['store_id'] = $storeIds;
			} else {
				return $this->success(['list' => [], 'count' => 0]);
			}
		}
        return $this->success($this->services->getStoreStaffListData($where, ['store']));
    }

    /**
     * 获取店员专属客户
     * @param UserServices $userServices
     * @param $id
     * @return mixed
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getStoreStaffCustomer(UserServices $userServices, $id)
    {
        $where = $this->request->getMore([
            ['keyword', ''],
            ['data', ''],
        ]);
        if (!$id) {
            return $this->fail('参数有误！');
        }
        $where['salesman_id'] = $id;
        return $this->success($userServices->getStaffCustomerList($where));
    }

    /**
     * 获取店员业绩列表
     * @param StaffFlowingWaterServices $waterServices
     * @param $id
     * @return mixed
     */
    public function getStaffPerformance(StaffFlowingWaterServices $waterServices, $id)
    {
        $where = $this->request->getMore([
            ['data', ''],
            ['keyword', ''],
            ['link_id', ''],
            ['price', ''],
            ['performance', ''],
        ]);
        if (!$id) {
            return $this->fail('参数有误！');
        }
        $where['staff_id'] = $id;
        return $this->success($waterServices->getgetStaffPerformanceData($where));
    }

	/**
	 * 门店列表
	 * @param SystemStoreServices $services
	 * @param SystemRegionAgentServices $regionAgentServices
	 * @return mixed
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
    public function store_list(SystemStoreServices $services, SystemRegionAgentServices $regionAgentServices)
    {
		$where = ['status' => 1];
		if ($this->adminType == 3 && $this->agentId) {//区域代理商登录
			$storeIds = $regionAgentServices->getRegionAgentStoreId((int)$this->agentId);
			if ($storeIds) {
				$where['id'] = $storeIds;
			} else {
				return $this->success([]);
			}
		}
        return $this->success($services->getStore($where));
    }

    /**
     * 店员新增表单
     * @return mixed
     * @throws \FormBuilder\Exception\FormBuilderException
     */
    public function create()
    {
        return $this->success($this->services->createForm());
    }

    /**
     * 店员修改表单
     * @return mixed
     * @throws \FormBuilder\Exception\FormBuilderException
     */
    public function edit()
    {
        [$id] = $this->request->getMore([
            [['id', 'd'], 0],
        ], true);
        return $this->success($this->services->updateForm($id));
    }

    /**
     * 保存店员信息
     */
    public function save($id = 0)
    {
        $data = $this->request->postMore([
            ['image', ''],
            ['uid', 0],
            ['avatar', ''],
            ['store_id', ''],
            ['staff_name', ''],
            ['phone', ''],
            ['verify_status', 1],
            ['status', 1],
        ]);
        if ($data['store_id'] == '') {
            return $this->fail('请选择所属门店');
        }
        if ($data['staff_name'] == '') {
            return $this->fail('请填写核销员名称');
        }
        if ($data['phone'] == '') {
            return $this->fail('请填写核销员电话');
        }
        if ($data['uid'] == 0) {
            return $this->fail('请选择用户');
        }
        if (!$id) {
            if ($data['image'] == '') {
                return $this->fail('请选择用户');
            }
            if ($this->services->count(['uid' => $data['uid'], 'store_id' => $data['store_id'], 'is_del' => 0])) {
                return $this->fail('添加的核销员用户已存在!');
            }
            $data['uid'] = $data['image']['uid'];
            $data['avatar'] = $data['image']['image'];
        } else {
            $data['avatar'] = $data['image'];
        }
        unset($data['image']);
        if ($id) {
            $res = $this->services->update($id, $data);
            if ($res) {
                return $this->success('编辑成功');
            } else {
                return $this->fail('编辑失败');
            }
        } else {
            $data['add_time'] = time();
            $res = $this->services->save($data);
            if ($res) {
                return $this->success('核销员添加成功');
            } else {
                return $this->fail('核销员添加失败，请稍后再试');
            }
        }
    }

    /**
     * 设置单个店员是否开启
     * @param string $is_show
     * @param string $id
     * @return mixed
     */
    public function set_show($is_show = '', $id = '')
    {
        if ($is_show == '' || $id == '') {
            $this->fail('缺少参数');
        }
        $res = $this->services->update($id, ['status' => (int)$is_show]);
        if ($res) {
            return $this->success($is_show == 1 ? '开启成功' : '关闭成功');
        } else {
            return $this->fail($is_show == 1 ? '开启失败' : '关闭失败');
        }
    }

    /**
     * 删除店员
     * @param $id
     */
    public function delete($id)
    {
        if (!$id) return $this->fail('数据不存在');
        if (!$this->services->delete($id))
            return $this->fail('删除失败,请稍候再试!');
        else
            return $this->success('删除成功!');
    }
}
