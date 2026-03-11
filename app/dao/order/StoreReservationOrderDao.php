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

namespace app\dao\order;


use app\dao\BaseDao;
use app\model\order\StoreReservationOrder;

/**
 * 预约单
 * Class StoreReservationOrderDao
 * @package app\dao\order
 */
class StoreReservationOrderDao extends BaseDao
{

    /**
     * @return string
     */
    protected function setModel(): string
    {
        return StoreReservationOrder::class;
    }

	/**
	 * @param array $data
	 * @return \crmeb\basic\BaseModel|mixed|\think\Model
	 */
	public function search(array $where = [])
	{
		return parent::search($where)->when(isset($where['search']) && $where['search'], function ($query) use ($where) {
			$query->where(function ($q) use ($where) {
				$q->whereLike('id|oid|reservation_phone|reservation_name', '%' . $where['search'] . '%')->whereOr('oid', 'in', function ($o) use ($where) {
					$o->name('store_order')->whereLike('id|order_id', '%' . $where['search'] . '%')->field(['id'])->select();
				})->whereOr('product_id', 'in', function ($p) use ($where) {
					$p->name('store_product')->whereLike('store_name|keyword', '%' . $where['search'] . '%')->field(['id'])->select();
				});
			});
		})->when(isset($where['reservation_time']) && $where['reservation_time'], function ($query) use ($where) {
			if (is_array($where['reservation_time'])) {
				$query->whereTime('reservation_time', 'between', $where['reservation_time']);
			} else {
				$query->where('reservation_time', $where['reservation_time']);
			}
		})->when(isset($where['reservation_phone']) && $where['reservation_phone'], function ($query) use ($where) {
            $query->where('reservation_phone', $where['reservation_phone']);
		});
	}

	/**
 	* 获取列表
	* @param array $where
	* @param string $field
	* @param int $page
	* @param int $limit
	* @param array $with
	* @return array
	* @throws \think\db\exception\DataNotFoundException
	* @throws \think\db\exception\DbException
	* @throws \think\db\exception\ModelNotFoundException
	 */
    public function getList(array $where, string $field = '*', int $page = 0, int $limit = 0, array $with = [])
    {
        return $this->search($where)->field($field)->when($with, function($query) use ($with) {
			$query->with($with);
		})->when($page && $limit, function($query) use ($page, $limit) {
			$query->page($page, $limit);
		})->when(!$page && $limit, function ($query) use ($limit) {
			$query->limit($limit);
		})->order('id desc')->select()->toArray();
    }



}
