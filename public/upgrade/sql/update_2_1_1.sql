-- 商品表
ALTER TABLE `eb_store_product` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型0:普通商品，1：卡密，2：优惠券，3：虚拟商品' AFTER `id`;
ALTER TABLE `eb_store_product` ADD `freight` tinyint(1) NOT NULL DEFAULT '2' COMMENT '运费设置1：包邮，2：固定运费，3：运费模版' AFTER `delivery_type`;
ALTER TABLE `eb_store_product` ADD `is_support_refund` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否支持退款';
ALTER TABLE `eb_store_product` ADD `is_vip_product` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否会员专属商品';
ALTER TABLE `eb_store_product` ADD `is_presale_product` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否预售商品';
ALTER TABLE `eb_store_product` ADD `presale_start_time` int(11) NOT NULL DEFAULT '0' COMMENT '预售开始时间';
ALTER TABLE `eb_store_product` ADD `presale_end_time` int(11) NOT NULL DEFAULT '0' COMMENT '预售结束时间';
ALTER TABLE `eb_store_product` ADD `presale_day` int(11) NOT NULL DEFAULT '0' COMMENT '预售结束后几天内发货';
ALTER TABLE `eb_store_product` ADD `auto_on_time` int(11) NOT NULL DEFAULT '0' COMMENT '自动上架时间';
ALTER TABLE `eb_store_product` ADD `auto_off_time` int(11) NOT NULL DEFAULT '0' COMMENT '自动下架时间';
ALTER TABLE `eb_store_product` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';

-- 商品规格表
ALTER TABLE `eb_store_product_attr_value` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型' AFTER `product_id`;
ALTER TABLE `eb_store_product_attr_value` ADD `disk_info` longtext NOT NULL COMMENT '虚拟信息内容';

-- 秒杀商品
ALTER TABLE `eb_store_seckill` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型0:普通商品，1：卡密，2：优惠券，3：虚拟商品' AFTER `product_id`;
ALTER TABLE `eb_store_seckill` ADD `is_support_refund` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否支持退款';
ALTER TABLE `eb_store_seckill` ADD `delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '物流类型';
ALTER TABLE `eb_store_seckill` ADD `freight` tinyint(1) NOT NULL DEFAULT '2' COMMENT '运费设置';
ALTER TABLE `eb_store_seckill` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';

-- 拼团商品
ALTER TABLE `eb_store_combination` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型0:普通商品，1：卡密，2：优惠券，3：虚拟商品' AFTER `product_id`;
ALTER TABLE `eb_store_combination` ADD `is_support_refund` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否支持退款';
ALTER TABLE `eb_store_combination` ADD `delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '物流类型';
ALTER TABLE `eb_store_combination` ADD `freight` tinyint(1) NOT NULL DEFAULT '2' COMMENT '运费设置';
ALTER TABLE `eb_store_combination` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';

-- 砍价商品
ALTER TABLE `eb_store_bargain` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型0:普通商品，1：卡密，2：优惠券，3：虚拟商品' AFTER `product_id`;
ALTER TABLE `eb_store_bargain` ADD `is_support_refund` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否支持退款';
ALTER TABLE `eb_store_bargain` ADD `delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '物流类型';
ALTER TABLE `eb_store_bargain` ADD `freight` tinyint(1) NOT NULL DEFAULT '2' COMMENT '运费设置';
ALTER TABLE `eb_store_bargain` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';

-- 积分商品
ALTER TABLE `eb_store_integral` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型0:普通商品，1：卡密，2：优惠券，3：虚拟商品' AFTER `product_id`;
ALTER TABLE `eb_store_integral` ADD `delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '物流类型';
ALTER TABLE `eb_store_integral` ADD `freight` tinyint(1) NOT NULL DEFAULT '2' COMMENT '运费设置';
ALTER TABLE `eb_store_integral` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';

-- 套餐
ALTER TABLE `eb_store_discounts` ADD `is_support_refund` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否支持退款';
ALTER TABLE `eb_store_discounts` ADD `delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '物流类型';
ALTER TABLE `eb_store_discounts` ADD `freight` tinyint(1) NOT NULL DEFAULT '2' COMMENT '运费设置';
ALTER TABLE `eb_store_discounts` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';
-- 套餐商品
ALTER TABLE `eb_store_discounts_products` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型0:普通商品，1：卡密，2：优惠券，3：虚拟商品' AFTER `product_id`;



-- 购物车表
ALTER TABLE `eb_store_cart` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型' AFTER `product_id`;

-- 订单商品表
ALTER TABLE `eb_store_order_cart_info` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型' AFTER `product_id`;
ALTER TABLE `eb_store_order_cart_info` ADD `is_support_refund` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否支持退款' AFTER `product_type`;

-- 订单表
ALTER TABLE `eb_store_order` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型';
ALTER TABLE `eb_store_order` ADD `virtual_info` varchar(255) NOT NULL DEFAULT '' COMMENT '虚拟商品信息';
ALTER TABLE `eb_store_order` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';


-- 积分订单表
ALTER TABLE `eb_store_integral_order` ADD `unique` char(8) NOT NULL DEFAULT '' COMMENT '唯一值' AFTER `suk`;
ALTER TABLE `eb_store_integral_order` ADD `cart_info` longtext NOT NULL COMMENT '积分商品信息' AFTER `unique`;
ALTER TABLE `eb_store_integral_order` ADD `product_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '商品类型';
ALTER TABLE `eb_store_integral_order` ADD `virtual_info` varchar(255) NOT NULL DEFAULT '' COMMENT '虚拟商品信息';
ALTER TABLE `eb_store_integral_order` ADD `custom_form` longtext NOT NULL COMMENT '自定义表单';

--
-- 表的结构 `eb_store_product_unit`
--
CREATE TABLE IF NOT EXISTS `eb_store_product_unit` (
    `id` INT(10) NOT NULL AUTO_INCREMENT ,
    `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店ID' ,
    `name` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '单位名称' ,
    `sort` smallint (5) NOT NULL DEFAULT '0' COMMENT '排序' ,
    `status` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '是否上架' ,
    `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除' ,
    `add_time` INT(11) NOT NULL DEFAULT '0' COMMENT '添加时间' ,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='商品单位表';

--
-- 表的结构 `eb_store_product_virtual`
--
CREATE TABLE IF NOT EXISTS `eb_store_product_virtual` (
    `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键id',
    `product_id` int(11) NOT NULL DEFAULT '0' COMMENT '商品id',
    `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '门店id',
    `attr_unique` varchar(20) NOT NULL DEFAULT '' COMMENT '对应商品规格',
    `card_no` varchar(255) NOT NULL DEFAULT '' COMMENT '卡密卡号',
    `card_pwd` varchar(255) NOT NULL DEFAULT '' COMMENT '卡密密码',
    `card_unique` varchar(32) NOT NULL DEFAULT '' COMMENT '虚拟卡密唯一值',
    `order_id` varchar(255) NOT NULL DEFAULT '' COMMENT '购买订单id',
    `order_type` smallint (2) NOT NULL DEFAULT '1' COMMENT '购买订单类型：1:order 2:积分订单',
    `uid` int(11) NOT NULL DEFAULT '0' COMMENT '购买人id',
    PRIMARY KEY (`id`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='虚拟商品卡密表';

-- 用户表

ALTER TABLE `eb_user` ADD `sex` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0:其他,1:男,2:女';
ALTER TABLE `eb_user` ADD `provincials` varchar(255) NOT NULL DEFAULT '' COMMENT '省市区';
ALTER TABLE `eb_user` ADD `province` int(10) NOT NULL DEFAULT '0' COMMENT '省ID';
ALTER TABLE `eb_user` ADD `city` int(10) NOT NULL DEFAULT '0' COMMENT '市ID';
ALTER TABLE `eb_user` ADD `area` int(10) NOT NULL DEFAULT '0' COMMENT '	区ID';
ALTER TABLE `eb_user` ADD `street` int(10) NOT NULL DEFAULT '0' COMMENT '街道ID';

--
-- 表的结构 `eb_system_storage`
--
CREATE TABLE IF NOT EXISTS `eb_system_storage` (
    `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键id',
    `access_key` varchar(100) NOT NULL DEFAULT '' COMMENT 'access_key',
    `type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1=本地存储,2=七牛,3=oss,4=cos',
    `name` varchar(100) NOT NULL DEFAULT '' COMMENT '空间名',
    `region` varchar(100) NOT NULL DEFAULT '' COMMENT '地域',
    `acl` enum('private','public-read','public-read-write') NOT NULL DEFAULT 'public-read' COMMENT '权限',
    `domain` varchar(100) NOT NULL DEFAULT '' COMMENT '空间域名',
    `cname` varchar(255) NOT NULL DEFAULT '' COMMENT 'CNAME值',
    `is_ssl` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0=http,1=https',
    `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态',
    `is_delete` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
    `add_time` int(10) NOT NULL COMMENT '添加事件',
    `update_time` int(10) NOT NULL COMMENT '更新事件',
    PRIMARY KEY (`id`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='云储存';


-- 新增后配置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, '0', 'admin_login_slide', 'upload', '', '0', '', '2', '', '0', '0', '[]', '后台登录页banner', '建议尺寸：690 * 240px,拖拽图片可调整图片顺序，最多添加五张', '0', '1');
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, '0', 'svip_price_status', 'radio', '', '67', '1=>开启\r\n0=>关闭', '1', '', '0', '0', '\"1\"', '付费会员价展示', '开启后付费会员商品将展示付费会员价', '0', '1');
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, ' ', 'tengxun_appid', 'text', 'input', 34, '', 0, '', 0, 0, '\"\"', '腾讯云APPID', '腾讯云APPID', 0, 1);

-- 增加预售列表地址
INSERT INTO `eb_page_link` (`id`, `cate_id`, `type`, `name`, `url`, `param`, `example`, `status`, `sort`, `add_time`) VALUES (null, 6, 6, '预售列表', '/pages/activity/presell/index', ' ', '/pages/activity/presell/index', 1, 0, 1626837579);

-- 用户推广关系表
ALTER TABLE `eb_user_spread` ADD `admin_id` INT(10) NOT NULL DEFAULT '0' COMMENT '管理员id';

-- 修改抽奖奖品字段
ALTER TABLE `eb_luck_prize` CHANGE `num` `num` DECIMAL(8,2) NOT NULL DEFAULT '0.00' COMMENT '积分 经验 会员天数';

-- 修改配置标题描述
UPDATE `eb_system_config` set `desc` = '建议尺寸：800 * 800px' where `menu_name` = 'pc_logo';
UPDATE `eb_system_config` set `desc` = '建议尺寸：120 * 120px，格式png' where `menu_name` = 'h5_avatar';
UPDATE `eb_system_config` set `info` = '商城用户强制手机号登录（绑定）' where `menu_name` = 'store_user_mobile';
UPDATE `eb_system_config` set `info` = '普通商品未支付' where `menu_name` = 'order_cancel_time';
UPDATE `eb_system_config` set `info` = '活动商品未支付' where `menu_name` = 'order_activity_time';
UPDATE `eb_system_config` set `info` = '砍价商品未支付' , `desc` = '砍价商品未支付取消订单时间，单位（小时），如果为0将使用默认活动取消时间，优先使用单独活动配置' where `menu_name` = 'order_bargain_time';
UPDATE `eb_system_config` set `info` = '秒杀商品未支付' , `desc` = '秒杀商品未支付取消订单时间，单位（小时），如果为0将使用默认活动取消时间，优先使用单独活动配置' where `menu_name` = 'order_seckill_time';
UPDATE `eb_system_config` set `info` = '拼团商品未支付' , `desc` = '拼团商品未支付取消订单时间，单位（小时），如果为0将使用默认活动取消时间，优先使用单独活动配置' where `menu_name` = 'order_pink_time';
UPDATE `eb_system_config` set `desc` = '登录微信公众号后台下载公众号二维码，或使用系统渠道二维码(尺寸建议：363*363)' where `menu_name` = 'wechat_qrcode';
UPDATE `eb_system_config` set `desc` = '后台菜单缩进小LOGO，建议尺寸180*180' where `menu_name` = 'site_logo_square';

-- 删除后台登录页组合数据
DELETE FROM `eb_system_group` where `config_name` = 'admin_login_slide';


