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
use app\model\order\StoreOrderWriteoff;

/**
 * 订单核销
 * Class StoreOrderWriteoffDao
 * @package app\dao\order
 * @method saveAll(array $data)
 */
class StoreOrderWriteoffDao extends BaseDao
{
    /**
     * 设置模型
     * @return string
     */
    protected function setModel(): string
    {
        return StoreOrderWriteoff::class;
    }

    /**
     * @param array $where
     * @return \crmeb\basic\BaseModel|mixed|\think\Model
     */
    public function search(array $where = [])
    {
        return parent::search($where)
            ->when(isset($where['keyword']) && $where['keyword'], function ($query) use ($where) {
                $query->where(function ($q) use ($where) {
                    $q->whereLike('uid|oid|relation_id|staff_id|product_id', '%' . $where['keyword'] . '%')
                        ->whereOr('uid', 'IN', function ($user) use ($where) {
                            $user->name('user')->field('id')->whereLike('uid|phone|nickname', '%' . $where['keyword'] . '%');
                        })->whereOr('product_id', 'IN', function ($product) use ($where) {
                            $product->name('store_product')->field('id')->whereLike('store_name|keyword', '%' . $where['keyword'] . '%');
                        })->whereOr('oid', 'IN', function ($order) use ($where) {
                            $order->name('store_order')->field('id')->whereLike('order_id|uid|user_phone|staff_id', '%' . $where['keyword'] . '%');
                        });
                });
            })->when(isset($where['ordering_store_id']) && $where['ordering_store_id'], function ($query) use ($where) {
                $query->where('oid', 'in', function ($que) use ($where) {
                    $que->name('store_order')->where('store_id', $where['ordering_store_id'])->field(['id'])->select();
                });
            })->when(isset($where['write_off_store_id']) && $where['write_off_store_id'], function ($query) use ($where) {
                $query->where('relation_id', $where['write_off_store_id']);
            })->when(isset($where['staff']) && $where['staff'] && isset($where['service_type']), function ($query) use ($where) {
                if ($where['service_type'] === '') {
                    $query->where(function ($q) use ($where) {
                        $q->whereLike('staff_id', '%' . $where['staff'] . '%')
                            ->whereOr('staff_id', 'IN', function ($staff) use ($where) {
                                $staff->name('system_store_staff')->field('id')->whereLike('id|staff_name', '%' . $where['staff'] . '%')->select();
                            })->whereOr('staff_id', 'IN', function ($product) use ($where) {
                                $product->name('system_admin')->field('id')->whereLike('id|account|real_name', '%' . $where['staff'] . '%')->select();
                            })->whereOr('staff_id', 'IN', function ($order) use ($where) {
                                $order->name('store_service')->field('uid')->whereLike('id|account|nickname', '%' . $where['staff'] . '%')->select();
                            })->whereOr('staff_id', 'IN', function ($delivery) use ($where) {
                                $delivery->name('delivery_service')->field('id')->whereLike('id|nickname', '%' . $where['staff'] . '%')->select();
                            });
                    });
                } else {
                    switch ($where['service_type']) {
                        case 1:
                            $query->where('service_type',1)->where('staff_id', 'in', function ($que) use ($where) {
                                $que->name('store_service')->field('uid')->whereLike('id|account|nickname', '%' . $where['staff'] . '%')->select();
                            });
                            break;
                        case 2:
                            $query->where('service_type',2)->where('staff_id', 'in', function ($que) use ($where) {
                                $que->name('system_admin')->field('id')->whereLike('id|account|real_name', '%' . $where['staff'] . '%')->select();
                            });
                            break;
                        case 3:
                            $query->where('service_type',3)->where('staff_id', 'in', function ($que) use ($where) {
                                $que->name('delivery_service')->field('id')->whereLike('id|nickname', '%' . $where['staff'] . '%')->select();
                            });
                            break;
                        default:
                            $query->where('service_type',0)->where('staff_id', 'in', function ($que) use ($where) {
                                $que->name('system_store_staff')->field('id')->whereLike('id|staff_name', '%' . $where['staff'] . '%')->select();
                            });
                    }
                }

            })->when(isset($where['relation_id']) && $where['relation_id'], function ($query) use ($where) {
                $query->where('relation_id', $where['relation_id']);
            });
    }

    /**
     * 获取核销列表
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
        return $this->search($where)->field($field)
            ->when($with, function ($query) use ($with) {
                $query->with($with);
            })->when($page != 0 && $limit != 0, function ($query) use ($page, $limit) {
                $query->page($page, $limit);
            })->order('id desc')->select()->toArray();
    }
}
