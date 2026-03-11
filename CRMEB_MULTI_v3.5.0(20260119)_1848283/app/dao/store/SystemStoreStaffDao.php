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

namespace app\dao\store;


use app\dao\BaseDao;
use app\model\store\SystemStoreStaff;

/**
 * 门店店员
 * Class SystemStoreStaffDao
 * @package app\dao\store
 */
class SystemStoreStaffDao extends BaseDao
{
    /**
     * 设置模型
     * @return string
     */
    protected function setModel(): string
    {
        return SystemStoreStaff::class;
    }

    /**
     * @return \crmeb\basic\BaseModel
     */
    public function getWhere()
    {
        return $this->getModel();
    }

    /**
     * 门店店员搜索器
     * @param array $where
     * @return \crmeb\basic\BaseModel|mixed|\think\Model
     */
    public function search(array $where = [])
    {
        return parent::search($where)->when(isset($where['keyword']) && $where['keyword'], function ($query) use ($where) {
            if (!isset($where['field_key']) || $where['field_key'] == '') {
                $query->whereLike('id|uid|staff_name|phone', '%' . $where['keyword'] . '%');
            } else {
                $query->where($where['field_key'], $where['keyword']);
            }
        })->when(isset($where['is_work_member']) && $where['is_work_member'], function ($query) use ($where) {
            $query->where('work_member_id', '>', 0);
        })->when(isset($where['is_customer']) && $where['is_customer'], function ($query) use ($where) {
            $query->where('is_customer', 1);
        })->when(isset($where['staff_id']) && $where['staff_id'], function ($query) use ($where) {
            $query->where('id', $where['staff_id']);
        })->when(isset($where['is_shift']) && $where['is_shift'], function ($query) use ($where) {
            $query->where('shift_start_time','>', 0);
        })->when(isset($where['shift_time']) && $where['shift_time'] != '', function ($query) use ($where) {
            [$startTime, $endTime] = explode('-', $where['shift_time']);
            $startTime = trim($startTime) ? strtotime($startTime) : 0;
            $endTime = trim($endTime) ? strtotime($endTime) : 0;
            if ($startTime && $endTime) {
                if ($startTime == $endTime || $endTime == strtotime(date('Y-m-d', $endTime))) {
                    $endTime = $endTime + 86400;
                }
            }
            $query->whereBetween('shift_start_time', [$startTime, $endTime]);
        });
    }

    /**
     * 获取门店管理员列表
     * @param array $where
     * @param int $page
     * @param int $limit
     * @param array|string[] $with
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getStoreAdminList(array $where, int $page = 0, int $limit = 0, array $with = ['user'])
    {
        return $this->search($where)->when($with, function ($query) use ($with) {
            $query->with($with);
        })->when($page && $limit, function ($query) use ($page, $limit) {
            $query->page($page, $limit);
        })->order('add_time DESC')->select()->toArray();
    }


    /**
     * 获取店员列表
     * @param array $where
     * @param string $field
     * @param int $page
     * @param int $limit
     * @param array|string[] $with
     * @return array
     * @throws \think\db\exception\DataNotFoundException
     * @throws \think\db\exception\DbException
     * @throws \think\db\exception\ModelNotFoundException
     */
    public function getStoreStaffList(array $where, string $field = '*', int $page = 0, int $limit = 0, array $with = ['store', 'user'])
    {
        return $this->search($where)->field($field)->when($with, function ($query) use ($with) {
            $query->with(array_merge($with, ['store', 'user']));
        })->when($page && $limit, function ($query) use ($page, $limit) {
            $query->page($page, $limit);
        })->when(isset($where['notId']), function ($query) use ($where) {
            $query->where('id', '<>', $where['notId']);
        })->order('add_time DESC')->select()->toArray();
    }

    /**
     * 获取店员select
     * @param array $where
     * @return array
     */
    public function getSelectList(array $where)
    {
        return $this->search($where)->field('id,staff_name')->select()->toArray();
    }

	/**
	 * 用户注销删除门店店员
	 * @param int $uid
	 * @return \crmeb\basic\BaseModel
	 */
	public function cancelUserDel(int $uid)
	{
		return $this->getModel()->where('uid', $uid)->where('level', '>', 0)->update(['is_del' => 1]);
	}
}
