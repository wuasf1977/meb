INSERT INTO `eb_system_config_tab` (`id`, `is_store` ,`pid`, `title`, `eng_title`, `status`, `info`, `icon`, `type`, `sort`) VALUES
    (NULL, 0, 0, '抽奖设置', 'lottery', '1', '0', '', '0', '0');

SELECT `id` as ct1 FROM `eb_system_config_tab` WHERE `eng_title`='lottery' LIMIT 1 into @ct1;

-- 社区相关配置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`,`upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`)VALUES
(NULL, '0', 'points_lottery', 'text', 'number', @ct1, '', 1, '', 0, 0, '\"0\"', '积分抽奖', '设置商城内置的积分抽奖活动', 61, 1),
(NULL, '0', 'order_pay_lottery', 'text', 'number', @ct1, '', 1, '', 0, 0, '\"0\"', '订单支付', '设置商城订单支付抽奖活动', 62, 1),
(NULL, '0', 'order_evaluate_lottery', 'text', 'number', @ct1, '', 1, '', 0, 0, '\"0\"', '订单评价', '设置商城订单评价抽奖活动', 63, 1),
(NULL, '0', 'follow_lottery', 'text', 'number', @ct1, '', 1, '', 0, 0, '\"0\"', '关注公众号', '设置商城关注公众号抽奖活动', 64, 1);

--
-- 表数据 `eb_system_notification`
--
INSERT INTO `eb_system_notification` (`id`, `mark`, `name`, `title`, `is_system`, `is_app`, `is_wechat`, `is_routine`, `is_sms`, `is_ent_wechat`, `system_title`, `system_text`, `app_id`, `wechat_id`, `routine_id`, `sms_id`, `sms_text`, `ent_wechat_text`, `variable`, `url`, `type`, `add_time`) VALUES
(null, 'delivery_reminder', '配送提醒通知', '发货给配送员提醒通知', 1, 1, 1, 0, 1, 0, '配送提醒通知', '亲，您有新的订单需要配送,订单编号:{order_id},商品名称:{name},商品数量:{sum},收货地址:{address},请注意查收', 0, '', '', '1020349588', '亲，您有新的订单需要配送,订单编号:{order_id},商品名称:{name},商品数量:{sum},收货地址:{address},请注意查收', '0', '', '', 1, 0);

--
-- 表数据 `eb_template_message`
--
SELECT `id` as st1 FROM `eb_system_notification` WHERE `mark`='delivery_reminder' LIMIT 1 into @st1;
INSERT INTO `eb_template_message` (`id`, `notification_id`, `type`, `tempkey`, `name`, `kid`, `content`, `example`, `tempid`, `add_time`, `status`) VALUES
(null, @st1, 1, '55459', '配送提醒通知', '', '订单编号{{character_string7.DATA}}\n商品名称{{thing1.DATA}}\n商品数量{{character_string2.DATA}}\n收货地址{{thing5.DATA}}\n配送时间{{time9.DATA}}', '', '', '1756714430', 1);

-- 修改储值
UPDATE `eb_system_config_tab` set `title` = '用户储值配置' where `eng_title` = 'recharge_site';

UPDATE `eb_system_config` set `info` = '用户最低储值金额' , `desc` = '用户单次最低储值金额' where `menu_name` = 'store_user_min_recharge';
UPDATE `eb_system_config` set `info` = '小程序储值开关'  where `menu_name` = 'recharge_switch';
UPDATE `eb_system_config` set `info` = '储值注意事项' , `desc` = '储值注意事项' where `menu_name` = 'recharge_attention';
UPDATE `eb_system_config` set `info` = '储值订单返点(%)' , `desc` = '门店给用户储值余额订单给门店返点(%)' where `menu_name` = 'store_recharge_order_rate';

UPDATE `eb_system_group` set `name` = '储值金额设置', `info` = '设置储值金额额度选择' where `config_name` = 'user_recharge_quota';


-- 订单增加发货时间
ALTER TABLE `eb_store_order` ADD `shipping_time` INT(10) NOT NULL DEFAULT '0' COMMENT '快递、配送员、第三方配送发货时间' AFTER `reservation_status`;

-- 增加系统表单收集类型
ALTER TABLE `eb_store_order` ADD `system_form_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '表单类型：1按照商品填写2按照订单填写' AFTER `custom_form`;
ALTER TABLE `eb_store_product` ADD `system_form_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '表单类型：1按照商品填写2按照订单填写' AFTER `custom_form`;
ALTER TABLE `eb_store_seckill` ADD `system_form_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '表单类型：1按照商品填写2按照订单填写' AFTER `custom_form`;
ALTER TABLE `eb_store_combination` ADD `system_form_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '表单类型：1按照商品填写2按照订单填写' AFTER `custom_form`;
ALTER TABLE `eb_store_bargain` ADD `system_form_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '表单类型：1按照商品填写2按照订单填写' AFTER `custom_form`;
ALTER TABLE `eb_store_integral` ADD `system_form_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '表单类型：1按照商品填写2按照订单填写' AFTER `custom_form`;

--
-- 表数据 `eb_store_coupon_issue`
--
ALTER TABLE `eb_store_coupon_issue` ADD `is_claimed` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否领取无限张数' AFTER `is_permanent`;
ALTER TABLE `eb_store_coupon_issue` ADD `quantity_count` int(10) NOT NULL DEFAULT '1' COMMENT '每个用户可领取的数量' AFTER `is_claimed`;
ALTER TABLE `eb_store_coupon_issue` ADD `top_discount_price` decimal(12,2) unsigned NOT NULL DEFAULT '0.00' COMMENT '折扣券最高优惠金额' AFTER `coupon_price`;
ALTER TABLE `eb_store_coupon_issue` ADD `is_verify` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否审核：-2:强制下架-1:未通过0:未审核1:通过' AFTER `top_discount_price`;
ALTER TABLE `eb_store_coupon_issue` ADD `verify_time` INT(12) NOT NULL DEFAULT '0' COMMENT '审核时间' AFTER `is_verify`;
ALTER TABLE `eb_store_coupon_issue` ADD `refusal` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '拒绝理由' AFTER `verify_time`;
ALTER TABLE `eb_store_coupon_issue` ADD `coupon_issue_type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '来源：0:平台1:门店2:供应商' AFTER `cid`;
ALTER TABLE `eb_store_coupon_issue` ADD `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联门店、供应商ID' AFTER `coupon_issue_type`;
ALTER TABLE `eb_store_coupon_issue` ADD `brand_com` text NULL DEFAULT NULL COMMENT '品牌组合' AFTER `brand_id`;

UPDATE `eb_store_coupon_issue` set `is_verify` = 1, `verify_time` = 1757300209 where `status` = 1;

-- 角色
ALTER TABLE `eb_system_role` CHANGE `type` `type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '类型：0平台1:门店2:供应商3:代理商4:移动端商家管理';
ALTER TABLE `eb_system_role` ADD `mall_rules` LONGTEXT NULL DEFAULT NULL COMMENT '移动端商家管理、门店中心权限' AFTER `cashier_rules`;
-- 客服角色
ALTER TABLE `eb_store_service` ADD `roles` VARCHAR(255) NULL DEFAULT '' COMMENT '客服移动端管理权限' AFTER `phone`;

-- 门店
ALTER TABLE `eb_system_store` ADD `coupon_verify_status` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '优惠券免审：1:开启0:关闭' AFTER `is_region_alone`;
ALTER TABLE `eb_system_store` ADD `coupon_self_built_status` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '自建优惠券开关：1:开启0:关闭' AFTER `coupon_verify_status`;

-- 残次品库存
ALTER TABLE `eb_store_product` ADD `defective_stock` INT(10) UNSIGNED NOT NULL DEFAULT '0' COMMENT '残次品库存' AFTER `stock`;
ALTER TABLE `eb_store_product_attr_value` ADD `defective_stock` INT(10) UNSIGNED NOT NULL DEFAULT '0' COMMENT '残次品库存' AFTER `stock`;

CREATE TABLE IF NOT EXISTS `eb_store_product_stock_order` (
    `id` INT(10) NOT NULL AUTO_INCREMENT ,
    `type` TINYINT(2) NOT NULL DEFAULT '0' COMMENT '所属：0：平台1:门店2:供应商',
    `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联门店、供应商ID',
    `stock_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '库存类型：1入库2出库',
    `order_id` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '入库单号' ,
    `order_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '单子类型：1采购入库2其他入库3退货入库4残次品转良品5盘盈入库;出库类型：1销售出库2过期退货3试用出库4报废出库5良品转残次品6其他出库7盘亏出库' ,
    `store_order_id` int(10) NOT NULL DEFAULT '0' COMMENT '仅销售出库关联store_order订单表ID' ,
    `refund_order_id` int(10) NOT NULL DEFAULT '0' COMMENT '仅退货入库关联（store_order_refund退款单表ID）' ,
    `count_id` int(10) NOT NULL DEFAULT '0' COMMENT '仅库存盘点（store_product_stock_count表ID）' ,
    `remark` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '备注' ,
    `status` TINYINT(1) NOT NULL DEFAULT '0' ,
    `admin_id` int(10) NOT NULL DEFAULT '0' COMMENT '操作员ID',
    `stock_time` INT(10) NOT NULL DEFAULT '0' COMMENT '出入库时间' ,
    `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '创建时间' ,
    PRIMARY KEY (`id`),
    KEY `type` (`type`, `relation_id`)  USING BTREE,
    KEY `stock_type` (`stock_type`) USING BTREE,
    KEY `order_id` (`order_id`) USING BTREE,
    KEY `stock_time` (`stock_time`) USING BTREE,
    KEY `add_time` (`add_time`) USING BTREE
) ENGINE = InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_general_ci COMMENT = '商品出入库单';


CREATE TABLE `eb_store_product_stock_count` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `type` TINYINT(2) NOT NULL DEFAULT '0' COMMENT '所属：0：平台1:门店2:供应商',
  `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联门店、供应商ID',
  `order_id` varchar(32) NOT NULL DEFAULT '' COMMENT '盘点单号',
  `stock` int(10) NOT NULL DEFAULT '0' COMMENT '良品库存',
  `count_stock` int(10) NOT NULL DEFAULT '0' COMMENT '良品盘点数量-1未盘点',
  `over_count_stock` int(10) NOT NULL DEFAULT '0' COMMENT '良品盘盈数量',
  `loss_count_stock` int(10) NOT NULL DEFAULT '0' COMMENT '良品盘亏数量',
  `defective_stock` int(10) NOT NULL DEFAULT '0' COMMENT '残次品库存',
  `count_defective_stock` int(10) NOT NULL DEFAULT '0' COMMENT '残次品盘点数量-1未盘点',
   `over_count_defective_stock` int(10) NOT NULL DEFAULT '0' COMMENT '残次品盘盈数量',
   `loss_count_defective_stock` int(10) NOT NULL DEFAULT '0' COMMENT '残次品盘亏数量',
  `remark` text COMMENT '备注',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态:0 草稿,1完成',
  `admin_id` int(10) NOT NULL DEFAULT '0' COMMENT '操作人ID',
  `update_time` int(10) NOT NULL DEFAULT '0' COMMENT '更新时间',
  `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `type` (`type`, `relation_id`)  USING BTREE,
  KEY `order_id` (`order_id`) USING BTREE,
  KEY `status` (`status`) USING BTREE,
  KEY `add_time` (`add_time`) USING BTREE
) ENGINE=InnoDB  CHARSET=utf8mb4 COLLATE utf8mb4_general_ci COMMENT='库存盘点表';

--
-- 表的结构 `eb_store_product_stock_detail`
--

CREATE TABLE `eb_store_product_stock_detail` (
 `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
 `type` tinyint NOT NULL DEFAULT '0' COMMENT '所属：0：平台1:门店2:供应商',
 `relation_id` int NOT NULL DEFAULT '0' COMMENT '关联门店、供应商ID',
 `stock_type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '关联库存类型1:入库2:出库3:库存盘点',
 `order_type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '单子类型：1采购入库2其他入库3退货入库4残次品转良品5盘盈入库;出库类型：1销售出库2过期退货3试用出库4报废出库5良品转残次品6其他出库7盘亏出库',
 `order_id` int NOT NULL DEFAULT '0' COMMENT '关联出入库ID',
 `product_id` int NOT NULL DEFAULT '0' COMMENT '商品ID',
 `product_name` varchar(255) NOT NULL DEFAULT '' COMMENT '商品名称',
 `image` varchar(255) NOT NULL DEFAULT '' COMMENT '商品图片',
 `sku` varchar(255) NOT NULL DEFAULT '' COMMENT '商品sku',
 `unique` varchar(32) NOT NULL DEFAULT '' COMMENT '商品sku唯一值',
 `code` varchar(50) NOT NULL DEFAULT '' COMMENT '商品编码',
 `bar_code` varchar(50) NOT NULL DEFAULT '' COMMENT '商品条形码',
 `cost_price` decimal(8,2) NOT NULL DEFAULT '0.00' COMMENT '成本价',
 `pm` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1:入库0:出库',
 `stock` int NOT NULL DEFAULT '-1' COMMENT '库存变动数量',
 `count_stock` int NOT NULL DEFAULT '0' COMMENT '良品盘点数量-1未盘点',
 `defective_stock` int NOT NULL DEFAULT '0' COMMENT '残次品库存变动数量',
 `count_defective_stock` int NOT NULL DEFAULT '-1' COMMENT '残次品盘点数量-1未盘点',
 `balance_stock` int NOT NULL DEFAULT '0' COMMENT '变动后库存数量',
 `admin_id` int NOT NULL DEFAULT '0' COMMENT '操作员ID',
 `add_time` int NOT NULL DEFAULT '0' COMMENT '时间',
 PRIMARY KEY (`id`),
 KEY `type` (`type`, `relation_id`)  USING BTREE,
 KEY `stock_type` (`stock_type`) USING BTREE,
 KEY `order_type` (`order_type`) USING BTREE,
 KEY `product` (`product_id`, `unique`) USING BTREE,
 KEY `add_time` (`add_time`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品库存记录';


INSERT INTO `eb_page_category` (`id`, `pid`, `type`, `name`, `sort`, `status`, `add_time`) VALUES
(null, 1, 'lottery', '抽奖链接', 95, 1, 1626831994);

CREATE TABLE IF NOT EXISTS `eb_store_staff_shift_handover` (
    `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联门店、供应商ID',
    `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID',
    `shift_start_time` int(12) NOT NULL DEFAULT '0' COMMENT '班次开始时间',
    `shift_end_time` int(12) NOT NULL DEFAULT '0' COMMENT '班次结束时间',
    `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '创建时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB  CHARSET=utf8mb4 COLLATE utf8mb4_general_ci COMMENT='店员交班记录';
