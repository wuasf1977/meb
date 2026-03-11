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

namespace app\model\order;


use crmeb\basic\BaseModel;
use crmeb\traits\ModelTrait;
use think\Model;


class DeliveryConfig extends BaseModel
{
    use ModelTrait;

    /**
     * 数据表主键
     * @var string
     */
    protected $pk = 'id';

    /**
     * 模型名称
     * @var string
     */
    protected $name = 'delivery_config';

    protected $updateTime = false;

    /**
     * 距离溢价设置
     * @param $value
     * @param $data
     * @return mixed
     */
    protected function setDistancePremiumConfigAttr($value)
    {
        if ($value) {
            return is_array($value) ? json_encode($value) : $value;
        }
        return '';
    }

    /**
     * 距离溢价设置
     * @param $value
     * @param $data
     * @return mixed
     */
    protected function getDistancePremiumConfigAttr($value)
    {
        if ($value) {
            return is_string($value) ? json_decode($value, true) : $value;
        }
        return [];
    }

    /**
     * 距离溢价设置
     * @param $value
     * @param $data
     * @return mixed
     */
    protected function setWeightPremiumConfigAttr($value)
    {
        if ($value) {
            return is_array($value) ? json_encode($value) : $value;
        }
        return '';
    }

    /**
     * 距离溢价设置
     * @param $value
     * @param $data
     * @return mixed
     */
    protected function getWeightPremiumConfigAttr($value)
    {
        if ($value) {
            return is_string($value) ? json_decode($value, true) : $value;
        }
        return [];
    }
}
