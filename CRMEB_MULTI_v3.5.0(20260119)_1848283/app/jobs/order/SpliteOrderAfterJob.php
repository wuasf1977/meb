<?php


namespace app\jobs\order;


use app\jobs\notice\PrintJob;
use app\jobs\store\StoreFinanceJob;
use app\jobs\store\StoreUserJob;
use app\jobs\supplier\SupplierFinanceJob;
use app\services\order\StoreOrderCartInfoServices;
use app\services\order\StoreOrderStatusServices;
use crmeb\basic\BaseJobs;
use crmeb\traits\QueueTrait;
use think\facade\Log;

/**
 * 拆分订单后置队列
 * Class SpliteOrderAfterJob
 * @package app\jobs\order
 */
class SpliteOrderAfterJob extends BaseJobs
{
    use QueueTrait;


	/**
	 * 订单分配完成后置方法
	 * @param $orderInfo
	 * @param bool $only_print
	 * @return bool
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function splitAfter($orderInfo, bool $only_print = false)
	{
		if (!$orderInfo) {
			return true;
		}
		//分配好向用户设置标签
		OrderJob::dispatchDo('setUserLabel', [$orderInfo]);
		if ($only_print) {
			PrintJob::dispatch([(int)$orderInfo['id'], 2]);
		} else {
			$orderInfoServices = app()->make(StoreOrderCartInfoServices::class);
			$storeName = $orderInfoServices->getCarIdByProductTitle((int)$orderInfo['id']);
			$orderInfo['storeName'] = substrUTf8($storeName, 20, 'UTF-8', '');
			$orderInfo['send_name'] = $orderInfo['real_name'];
			//小票打印
			if ($orderInfo['type'] != 10) {
				PrintJob::dispatch([(int)$orderInfo['id'], 2]);
			} else {
				PrintJob::dispatchDo('tableDoJob', [$orderInfo['activity_id'], $orderInfo['store_id'], 2]);
			}
			//分配完成用户推送消息事件
			event('notice.notice', [$orderInfo, 'order_pay_success']);
		}
		if (isset($orderInfo['store_id']) && $orderInfo['store_id']) {//门店订单
			//分配门店账单流水
			StoreFinanceJob::dispatch([$orderInfo, 1]);
			//记录门店用户
			StoreUserJob::dispatch([(int)$orderInfo['uid'], (int)$orderInfo['store_id']]);
		} elseif (isset($orderInfo['supplier_id']) && $orderInfo['supplier_id']) {//供应商订单
			//供应商账单流水
			SupplierFinanceJob::dispatch([$orderInfo['id'], 1]);
		} else {//平台订单
			//支付成功后向平台客服发送公众号消息
			OrderJob::dispatchDo('sendServicesAndTemplate', [$orderInfo]);
		}
		//支付成功socket消息
		OrderJob::dispatchDo('newOrderSocketPush', [$orderInfo]);
		event('notice.notice', [$orderInfo, 'admin_pay_success_code']);
		return true;
	}

	/**
	 * 记录拆分订单状态
	 * @param $oid
	 * @param $orderData
	 * @return bool
	 */
    public function setOrderStatus($oid, $orderData)
    {
        if (!$oid || !$orderData || count($orderData) != 2) {
            return true;
        }
        [$orderInfo, $otherOrder] = $orderData;
        try {
            /** @var StoreOrderStatusServices $statusService */
            $statusService = app()->make(StoreOrderStatusServices::class);
            $statusData = $statusService->getColumn(['oid' => $oid], '*');
            if (!$statusData) {
                return true;
            }
            $ids = [];
            if ($orderInfo['id'] != $oid) {
                $ids[] = $orderInfo['id'];
            }
            if ($otherOrder['id'] != $oid) {
                $ids[] = $otherOrder['id'];
            }
            if ($ids) {
                $allData = [];
                foreach ($ids as $id) {
                    foreach ($statusData as $data) {
                        $data['oid'] = $id;
						unset($data['id']);
                        $allData[] = $data;
                    }
                }
                if ($allData) {
                    $statusService->saveAll($allData);
                }
            }

        } catch (\Throwable $e) {
            Log::error('处理拆分订单记录失败，原因：' . $e->getMessage());
        }
        return true;
    }


}