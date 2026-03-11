--
-- 表的结构 `eb_delivery_config`
--
CREATE TABLE IF NOT EXISTS `eb_delivery_config`(
    `id`  int(11) unsigned NOT NULL AUTO_INCREMENT,
    `type` TINYINT(2) NOT NULL DEFAULT '0' COMMENT '所属：0：平台1:门店2:供应商',
    `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联门店、供应商ID',
    `min_delivery_amount` decimal(8, 2) unsigned NOT NULL DEFAULT '0.00' COMMENT '起送价',
    `base_shipping_fee` decimal(8, 2) unsigned NOT NULL DEFAULT '0.00' COMMENT '基础运费',
    `free_shipping_amount` decimal(8, 2) unsigned NOT NULL DEFAULT '0.00' COMMENT '包邮规则',
    `is_premium_stack_enabled` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '是否开启溢价叠加(0:关 1:开)',
    `distance_premium_config` text NULL DEFAULT NULL COMMENT '距离溢价设置',
    `weight_premium_config` text NULL DEFAULT NULL COMMENT '重量溢价设置',
    `delivery_time_type` int(11) unsigned NOT NULL DEFAULT '1' COMMENT '配送时间类型(1:可选定时送达 2:统一尽快送达)',
    `selectable_days` int(11) unsigned NOT NULL DEFAULT '7' COMMENT '可选天数',
    `delivery_prompt` varchar(200) NOT NULL DEFAULT '' COMMENT '送达文案',
    `status` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '配送状态(0:关 1:开)',
    `add_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
    PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='配送设置表';

UPDATE `eb_system_config` SET `desc` = '控制平台与各个门店是否支持同城配送。关闭后，均不可使用' WHERE `menu_name` = 'city_delivery_status';
UPDATE `eb_system_config` SET `desc` = '开启后，商家选择配送方式时，可以选择商家自配', `info` = '商家自配' WHERE `menu_name` = 'self_delivery_status';

INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, '0', 'community_mini_program_verification', 'radio', '', 96, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '验证违禁内容','前端用户发布内容是否验证违禁内容【注：需要先配置好小程序配置】', 0, 1);

ALTER TABLE `eb_store_product` CHANGE `delivery_type` `delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '配送方式:1、平台配送，2、到店自提，3、门店配送';
ALTER TABLE `eb_store_product` ADD COLUMN `store_delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '配送方式:1、快递发货，2、同城配送' AFTER `delivery_type`;

ALTER TABLE `eb_system_store` CHANGE `delivery_type` `delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '配送方式:1、快递发货，2、到店自提，3、门店配送';
ALTER TABLE `eb_system_store` CHANGE `city_delivery_type` `city_delivery_type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '同城配送类型：0：商家自配 1：达达2:uu';
ALTER TABLE `eb_system_store` ADD COLUMN `range_type` int(11) unsigned NOT NULL DEFAULT '1' COMMENT '距离设置类型(1:范围 2:行政区 3:电子围栏)';
ALTER TABLE `eb_system_store` ADD COLUMN `radius` float(8,2) unsigned NOT NULL DEFAULT '1.00' COMMENT '服务半径(km)';
ALTER TABLE `eb_system_store` ADD COLUMN `region` longtext NULL DEFAULT NULL COMMENT '行政区域';
ALTER TABLE `eb_system_store` ADD COLUMN `fence` text NULL DEFAULT NULL COMMENT '电子围栏配置';
ALTER TABLE `eb_system_store` ADD `store_rate_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '手续费类型1:默认统一配置2:自定义' AFTER `wechat_qrcode_url`;
ALTER TABLE `eb_system_store` ADD `store_cashier_order_rate` VARCHAR(15) NOT NULL DEFAULT '0' COMMENT '收银订单费率' AFTER `store_rate_type`;
ALTER TABLE `eb_system_store` ADD `store_self_order_rate` VARCHAR(15) NOT NULL DEFAULT '0' COMMENT '分配订单费率' AFTER `store_cashier_order_rate`;
ALTER TABLE `eb_system_store` ADD `store_writeoff_order_rate` VARCHAR(15) NOT NULL DEFAULT '0' COMMENT '核销订单费率' AFTER `store_self_order_rate`;
ALTER TABLE `eb_system_store` ADD `store_recharge_order_rate` VARCHAR(15) NOT NULL DEFAULT '0' COMMENT '储值订单返点' AFTER `store_writeoff_order_rate`;
ALTER TABLE `eb_system_store` ADD `store_svip_order_rate` VARCHAR(15) NOT NULL DEFAULT '0' COMMENT '付费会员返点' AFTER `store_recharge_order_rate`;

ALTER TABLE `eb_user_address` ADD `province_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '省 id' AFTER `province`;
ALTER TABLE `eb_user_address` ADD `district_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '区域 id' AFTER `district`;
ALTER TABLE `eb_user_address` ADD `street_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '街镇 id' AFTER `street`;

-- 订单增加结算价
ALTER TABLE `eb_store_order` ADD `settle_price` DECIMAL(12,2) NOT NULL DEFAULT '0.00' COMMENT '结算价'  AFTER `total_price`;
ALTER TABLE `eb_store_order_cart_info` ADD `settle_price` DECIMAL(12,2) NOT NULL DEFAULT '0.00' COMMENT '结算价'  AFTER `total_price`;
ALTER TABLE `eb_store_order_refund` ADD `settle_price` DECIMAL(12,2) NOT NULL DEFAULT '0.00' COMMENT '结算价'  AFTER `refunded_price`;

-- 下单、回调记录原始数据
ALTER TABLE `eb_store_order` ADD `create_data` LONGTEXT NULL DEFAULT NULL COMMENT '下单调起支付原始数据' AFTER `add_time`;
ALTER TABLE `eb_store_order` ADD `notify_data` LONGTEXT NULL DEFAULT NULL COMMENT '支付结果返回原始数据' AFTER `create_data`;

-- 订单商品
ALTER TABLE `eb_store_cart` ADD `cart_type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '购物车商品类型0:普通1:赠品2:卡项关联商品3：收银台无码商品' AFTER `tourist_uid`;
ALTER TABLE `eb_store_cart` ADD `price` decimal(12,2) unsigned NOT NULL DEFAULT '0.00' COMMENT '商品价格' AFTER `cart_num`;
ALTER TABLE `eb_store_order_cart_info` ADD `cart_type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '订单商品类型0:普通1:赠品2:卡项关联商品3：收银台无码商品' AFTER `cart_id`;

UPDATE `eb_store_order` set `channel_type` = 'cashier' where `shipping_type` = 4;

UPDATE `eb_store_order_cart_info` set `cart_type` = 1 where `is_gift` = 1;
UPDATE `eb_store_order_cart_info` set `cart_type` = 2 where `is_card` = 1;

ALTER TABLE `eb_store_delivery_order` CHANGE `reason` `reason` varchar(255) NOT NULL DEFAULT '' COMMENT '取消原因';

ALTER TABLE `eb_store_order` ADD COLUMN `estimate_time` varchar(100) NOT NULL DEFAULT '' COMMENT '预计送达时间' AFTER `delivery_time`;
ALTER TABLE `eb_store_order` ADD COLUMN `store_delivery_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '门店配送方式:1、快递发货，2、同城配送' AFTER `shipping_type`;
ALTER TABLE `eb_store_order` CHANGE `user_location` `user_location` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '用户地址定位';

ALTER TABLE `eb_store_bargain` ADD COLUMN `store_delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '配送方式:1、快递发货，2、同城配送' AFTER `delivery_type`;
ALTER TABLE `eb_store_combination` ADD COLUMN `store_delivery_type` varchar(10) NOT NULL DEFAULT '' COMMENT '配送方式:1、快递发货，2、同城配送' AFTER `delivery_type`;


--
-- 表数据 `eb_system_notification`
--
INSERT INTO `eb_system_notification` (`id`, `mark`, `name`, `title`, `is_system`, `is_app`, `is_wechat`, `is_routine`, `is_sms`, `is_ent_wechat`, `system_title`, `system_text`, `app_id`, `wechat_id`, `routine_id`, `sms_id`, `sms_text`, `ent_wechat_text`, `variable`, `url`, `type`, `add_time`) VALUES
    (null, 'reservation_service_reminder', '待服务通知', '服务人员待服务提醒通知', 1, 1, 1, 1, 1, 0, '待服务通知', '您有一个新的服务单待处理， 服务项目：{store_name}, 服务日期：{reservation_time}, 服务时间：{service_time}, 服务对象：{reservation_name}, 客户电话：{reservation_phone}, 客户地址：{reservation_address}', 0, '43124', '18205', '1020843102', '您有一个新的服务单待处理， 服务项目：{s} 服务日期：{s} 服务时间：{s} 服务对象：{s} 客户电话：{s} 客户地址：{s}', '0', '', '', 1, 0);

--
-- 表数据 `eb_template_message`
--
INSERT INTO `eb_template_message` (`id`, `notification_id`, `type`, `tempkey`, `name`, `kid`, `content`, `example`, `tempid`, `add_time`, `status`) VALUES
    (null, @st1, 1, '43124', '待服务通知', '', '预约项目{{thing18.DATA}}\n预约时间{{time7.DATA}}\n姓名{{thing10.DATA}}\n电话{{phone_number11.DATA}}\n约发地址{{thing12.DATA}}', '', '', '1756714430', 1);

INSERT INTO `eb_template_message` (`id`, `notification_id`, `type`, `tempkey`, `name`, `kid`, `content`, `example`, `tempid`, `add_time`, `status`) VALUES
    (null, @st1, 0, '18205', '待服务通知', '', '服务项目{{thing5.DATA}}\n服务时间{{time9.DATA}}\n客户姓名{{thing1.DATA}}\n客户电话{{phone_number2.DATA}}\n客户地址{{thing3.DATA}}', '', '', '1756714430', 1);

ALTER TABLE `eb_import_record` CHANGE `type` `import_type` varchar(32) NOT NULL DEFAULT 'goods' COMMENT '类型 user: 用户 goods: 商品';
ALTER TABLE `eb_import_record` ADD COLUMN `type` TINYINT(2) NOT NULL DEFAULT '0' COMMENT '商品所属：0：平台1:门店2:供应商' AFTER `name`;
ALTER TABLE `eb_import_record` ADD COLUMN `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联门店、供应商ID' AFTER `type`;

UPDATE `eb_system_config` set `info` = '余额支付验证' , `desc` = '收银台余额支付时，验证扫码用户是否与购物车用户一致【开启/关闭】' where `menu_name` = 'is_cashier_yue_pay_verify';


UPDATE `eb_page_link` set `url` = '/pages/users/user_withdrawal/index', `param` = '/pages/users/user_withdrawal/index' where `url` = '/pages/users/user_spread_money/index?type=1';


INSERT INTO `eb_system_menus` (`id`, `pid`, `type`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
(null, 1070, 2, '', '同城配送', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/store/set/city_delivery', '1070', 1, '', 0, 'store-set-city_delivery', 0),
(null, 1975, 2, '', '配送设置', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/store/set/city_delivery/index', '1070/1975', 1, '', 0, 'store-set-city_delivery', 0),
(null, 1597, 1, '', '配送统计', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/setting/city/delivery/statistics', '1572/1597', 1, '', 0, 'setting-city-delivery-statistics', 0),
(null, 1051, 2, '', '商品导入', 'admin', '', '', '', '', '[]', 0, 0, 1, 1, '/product/import', '1050/1051', 1, '', 0, 'product-product-import', 0),
(null, 1051, 2, '', '商品导出', 'admin', '', '', '', '', '[]', 0, 0, 1, 1, '/product/export', '1050/1051', 1, '', 0, 'product-product-export', 0),
(null, 1526, 4, '', '商品导出', 'admin', '', '', '', '', '[]', 0, 0, 1, 1, '/product/export', '1526', 1, '', 0, 'product-product-export', 0),
(null, 1526, 4, '', '商品导入', 'admin', '', '', '', '', '[]', 0, 0, 1, 1, '/product/import', '1526', 1, '', 0, 'product-product-import', 0),
(null, 1051, 2, '', '商品批量操作', 'admin', '', '', '', '', '[]', 0, 0, 1, 1, '/product/batch_operate', '1050/1051', 1, '', 0, 'product-product-batch_operate', 0),
(null, 1526, 4, '', '商品批量操作', 'admin', '', '', '', '', '[]', 0, 0, 1, 1, '/product/batch_operate', '1526', 1, '', 0, 'product-product-batch_operate', 0);
