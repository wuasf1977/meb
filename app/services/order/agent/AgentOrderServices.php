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

namespace app\services\order\agent;


use app\services\store\SystemStoreServices;
use app\services\BaseServices;
use crmeb\traits\ServicesTrait;
use app\dao\order\StoreOrderDao;

/**
 * 供应商订单
 * Class SupplierOrderServices
 * @package app\sservices\order\supplier
 * @mixin StoreOrderDao
 */
class AgentOrderServices extends BaseServices
{

    use ServicesTrait;

    /**
     * SupplierOrderServices constructor.
     * @param StoreOrderDao $dao
     */
    public function __construct(StoreOrderDao $dao)
    {
        $this->dao = $dao;
    }

	/**
	 * 首页头部统计
	 * @param array $where
	 * @return \string[][]
	 */
	public function homeStatics(array $where = [])
	{
		[$start, $end, $beforeStart, $beforeEnd] = $this->timeHandle($where['time'], false, true);
		/** @var SystemStoreServices $storeServices */
		$storeServices = app()->make(SystemStoreServices::class);
		$where['time'] = $time = [$start, $end];
		$where = array_merge($where, ['pid' => 0, 'paid' => 1, 'is_del' => 0, 'refund_status' => [0, 3], 'timekey' => 'add_time']);
		$payPrice = (float)$this->dao->sum($where, 'pay_price', true);
		$orderCount = (int)$this->dao->count($where);
		$payUserCount = (int)$this->dao->getDistinctCount($where, 'uid');
		$unitPrice = $payUserCount ? (float)bcdiv((string)$payPrice, (string)$payUserCount, 2) : 0;
		$storeCount = isset($where['store_id']) ? (is_array($where['store_id']) ? count($where['store_id']) : 1) : $storeServices->count(['add_time' => $time, 'is_del' => 0]);
		$where['time'] = $time = [$beforeStart, $beforeEnd];
		$beforePayPrice = (float)$this->dao->sum($where, 'pay_price', true);
		$beforeOrderCount = (int)$this->dao->count($where);
		$beforePayUserCount = (int)$this->dao->getDistinctCount($where, 'uid');
		$beforeUnitPrice = $beforePayUserCount ? (float)bcdiv((string)$beforePayPrice, (string)$beforePayUserCount, 2): 0;
		$beforeStoreCount = $storeServices->count(['add_time' => $time, 'is_del' => 0]);

		$data = [
			['title' => '营业额', 'number' => $payPrice, 'growth_rate' => $this->countRate($payPrice, $beforePayPrice)],
			['title' => '订单数量', 'number' => $orderCount, 'growth_rate' => $this->countRate($orderCount, $beforeOrderCount)],
			['title' => '客单价', 'number' => $unitPrice, 'growth_rate' => $this->countRate($unitPrice, $beforeUnitPrice)],
			['title' => '门店总数', 'number' => $storeCount, 'growth_rate' => $this->countRate($storeCount, $beforeStoreCount)],
		];
		return $data;
	}

	/**
	 * 订单图表
	 * @param array $where
	 * @return array|array[]
	 * @throws \think\db\exception\DataNotFoundException
	 * @throws \think\db\exception\DbException
	 * @throws \think\db\exception\ModelNotFoundException
	 */
	public function orderCharts(array $where = [])
	{
		$series1 = ['normal' => ['color' => [
				'x' => 0, 'y' => 0, 'x2' => 0, 'y2' => 1,
				'colorStops' => [
					[
						'offset' => 0,
						'color' => '#2D8CF0'
					],
					[
						'offset' => 0.5,
						'color' => '#2D8CF0'
					],
					[
						'offset' => 1,
						'color' => '#2D8CF0'
					]
				]
			]]
		];
		$series2 = ['normal' => ['color' => [
				'x' => 0, 'y' => 0, 'x2' => 0, 'y2' => 1,
				'colorStops' => [
					[
						'offset' => 0,
						'color' => '#0FC6C2'
					],
					[
						'offset' => 0.5,
						'color' => '#0FC6C2'
					],
					[
						'offset' => 1,
						'color' => '#0FC6C2'
					]
				]
			]]
		];
		$chartdata = [];
		$data = [];//临时
		$chartdata['yAxis']['maxnum'] = 0;//最大值数量
		$chartdata['yAxis']['maxprice'] = 0;//最大值金额
		[$start, $end, $timeType, $timeKey, $beforeStart, $beforeEnd] = $this->timeHandle($where['time'], true, true);
		unset($where['time']);
		$order_list = $this->dao->orderAddTimeList($where, [$start, $end], $timeType);
		if ($order_list) {
			$order_list = array_combine(array_column($order_list, 'day'), $order_list);
		}
//		if (empty($order_list)) return ['yAxis' => [], 'legend' => [], 'xAxis' => [], 'serise' => [], 'pre_cycle' => [], 'cycle' => []];
		$cycle_list = [];
		foreach ($timeKey as $dd) {
			if (isset($order_list[$dd]) && !empty($order_list[$dd])) {
				$cycle_list[$dd] = $order_list[$dd];
			} else {
				$cycle_list[$dd] = ['count' => 0, 'day' => $dd, 'price' => ''];
			}
		}
		foreach ($cycle_list as $k => $v) {
			$data['day'][] = $v['day'];
			$data['count'][] = $v['count'];
			$data['price'][] = round($v['price'], 2);
			if ($chartdata['yAxis']['maxnum'] < $v['count'])
				$chartdata['yAxis']['maxnum'] = $v['count'];//日最大订单数
			if ($chartdata['yAxis']['maxprice'] < $v['price'])
				$chartdata['yAxis']['maxprice'] = $v['price'];//日最大金额
		}
		$chartdata['legend'] = ['订单金额', '订单数'];//分类
		$chartdata['xAxis'] = $data['day'];//X轴值
		$chartdata['series'][] = ['name' => $chartdata['legend'][0], 'type' => 'bar', 'itemStyle' => $series1, 'data' => $data['price']];//分类1值
		$chartdata['series'][] = ['name' => $chartdata['legend'][1], 'type' => 'line', 'itemStyle' => $series2, 'data' => $data['count'], 'yAxisIndex' => 1];//分类2值

		//统计总数上期
		$pre_total = $this->dao->preTotalFind($where, [$beforeStart, $beforeEnd]);
		if ($pre_total) {
			$chartdata['pre_cycle']['count'] = [
				'data' => $pre_total['count'] ?: 0
			];
			$chartdata['pre_cycle']['price'] = [
				'data' => $pre_total['price'] ?: 0
			];
		}
		//统计总数
		$total = $this->dao->preTotalFind($where, [$start, $end]);
		if ($total) {
			$cha_count = intval($pre_total['count']) - intval($total['count']);
			$pre_total['count'] = $pre_total['count'] == 0 ? 1 : $pre_total['count'];
			$chartdata['cycle']['count'] = [
				'data' => $total['count'] ?: 0,
				'percent' => round((abs($cha_count) / intval($pre_total['count']) * 100), 2),
				'is_plus' => $cha_count > 0 ? -1 : ($cha_count == 0 ? 0 : 1)
			];
			$cha_price = round($pre_total['price'], 2) - round($total['price'], 2);
			$pre_total['price'] = $pre_total['price'] == 0 ? 1 : $pre_total['price'];
			$chartdata['cycle']['price'] = [
				'data' => $total['price'] ?: 0,
				'percent' => round(abs($cha_price) / $pre_total['price'] * 100, 2),
				'is_plus' => $cha_price > 0 ? -1 : ($cha_price == 0 ? 0 : 1)
			];
		}
		return $chartdata;
	}


	/**
	 * 门店统计、排行
	 * @param array $where
	 * @return array
	 */
	public function storeChart(array $where = [], string $orderBy = 'pay_price DESC')
	{
		[$start, $end] = $this->timeHandle($where['time']);
		$where['pid'] = 0;
		$where['paid'] = 1;
		$where['refund_status'] = [0, 3];
		$where['is_del'] = 0;
		$where['time'] = [$start, $end];
		$sortOrder = 'DESC';
		$isUnitPrice = strpos($orderBy,'unit_price') !== false;
		if ($isUnitPrice) {//客单价
			$sortOrder = explode(' ', $orderBy)[1] ?? 'DESC';
			$orderBy = 'pay_price DESC';
		}
		$orderRanking = $this->dao->getAgentStoreOrderRanking($where, $orderBy);
		$ranking = [];
		$bing_data = $bing_xdata = $pay = [];
		$i = 1;
		$count = count($orderRanking) > 6 ? 5 : 6;
		$sumPayPrice = 0;
		if ($orderRanking) {
			foreach ($orderRanking as $order) {
				$ranking[] = [
					'name' => $order['name'] ?? '',
					'number' => $order['pay_price'] ?? 0.00,
					'sales' => $order['order_number'] ?? 0,
					'unit_price' => ($order['user_number'] ?? 0) ? (float)bcdiv((string)($order['pay_price'] ?? 0), (string)($order['user_number'] ?? 0), 2) : 0.00
				];
				if ($i <= $count) {
					$bing_xdata[] = $order['name'] ?? '';
					$pay[] = (float)($order['pay_price'] ?? 0.00);
				}
				$i++;
			}

			$sumPayPrice = array_sum(array_column($ranking, 'number'));
			if ($count == 5) {
				$bing_xdata[] = '其他门店';
				$pay[] = (float)bcsub((string)$sumPayPrice, array_sum($pay), 2);
			}
			if ($isUnitPrice) {
				$typeArr = array_column($ranking, 'unit_price');
				array_multisort($typeArr, $sortOrder == 'asc' ? SORT_ASC : SORT_DESC, $ranking);
			}
		}
		$chartdata['bing_xdata'] = $bing_xdata;
		$color = ['#2D8CF0', '#21CCFF', '#FF9900', '#FFCD27', '#F95C96', '#ED4014'];
		foreach ($pay as $key => $item) {
			$bing_data[] = [
				'name' => $bing_xdata[$key],
				'value' => $item,
				'itemStyle' => ['color' => $color[$key]],
//				'labelText' => $item ? bcmul(bcdiv((string)$item, (string)$sumPayPrice, 4), 100, 2) : 0,
			];
		}
		$chartdata['bing_data'] = $bing_data;

		return ['chart' => $chartdata, 'ranking' => $ranking];
	}


}