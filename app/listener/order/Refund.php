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
namespace app\listener\order;

use app\jobs\order\OrderStatusJob;
use app\jobs\product\ProductLogJob;
use app\jobs\store\StaffFinanceJob;
use app\jobs\store\StoreFinanceJob;
use app\jobs\supplier\SupplierFinanceJob;
use app\jobs\system\CapitalFlowJob;
use app\services\order\StoreOrderInvoiceServices;
use app\services\order\StoreOrderServices;
use app\services\order\StoreOrderStatusServices;
use crmeb\interfaces\ListenerInterface;

/**
 * 订单退款事件
 * Class PriceRevision
 * @package app\listener\order
 */
class Refund implements ListenerInterface
{
    /**
     * @param $event
     */
    public function handle($event): void
    {
        [$data, $order] = $event;
        $order = is_array($order) ? $order : $order->toArray();
        //修改开票数据退款状态
        $orderInvoiceServices = app()->make(StoreOrderInvoiceServices::class);
        $orderInvoiceServices->update(['order_id' => $order['id']], ['is_refund' => 1]);

        //更新完成时间
        if (isset($order['store_id']) && $order['store_id']) {
			//门店退款流水
			StoreFinanceJob::dispatch([$order, 4, $data['refund_price'] ?? 0.00]);
			//店员退款记录
			StaffFinanceJob::dispatch([$order, 4, $data['refund_price'] ?? 0.00]);

            StoreFinanceJob::dispatchDo('takeDoJob', [$order, time()], 10);
        } else if (isset($order['supplier_id']) && $order['supplier_id']) {
			//供应商退款流水
			SupplierFinanceJob::dispatch([$order['id'],  2]);

            SupplierFinanceJob::dispatchDo('takeDoJob', [$order, time()], 10);
        }
		//记录资金流水队列
		CapitalFlowJob::dispatch([array_merge($order, ['refund_price' => $data['refund_price']]), 'refund']);
		//退款记录
		ProductLogJob::dispatch(['refund', ['uid' => $order['uid'], 'order_id' => $order['id']]]);

        //订单退款消息推送
        event('notice.notice', [['data' => $data, 'order' => $order], 'order_refund']);

		//检测主订单 是否全部退款
		if ($order['pid']) {
			$id = (int)$order['pid'];
			/** @var StoreOrderServices $orderServices */
			$orderServices = app()->make(StoreOrderServices::class);
			//默认部分退款
            $refund_data = ['refund_status' => '3', 'refund_type' => 4];
			if ($orderServices->count(['pid' => $id]) == $orderServices->count(['pid' => $id, 'refund_status' => 2])) {
				$refund_data = ['refund_status' => 2, 'refund_type' => 6];
				$change_type = 'refund_split';
				$change_message = '已拆分退款';
			} else {
				$change_type = 'refund_part_split';
				$change_message = '已拆分部分退款';
			}
			//改变主订单状态
            $orderServices->update($id, $refund_data);
            //记录主订单状态
			OrderStatusJob::dispatch([$id, $change_type, ['change_message' => $change_message]]);
		}
    }
}
