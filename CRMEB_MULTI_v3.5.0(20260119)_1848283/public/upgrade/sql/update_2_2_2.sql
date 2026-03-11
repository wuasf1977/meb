
-- 商品增加供应商ID
ALTER TABLE `eb_store_product` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' AFTER `product_type`;
-- 秒杀商品供应商ID
ALTER TABLE `eb_store_seckill` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' AFTER `product_type`;
-- 拼团商品供应商ID
ALTER TABLE `eb_store_combination` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' AFTER `product_type`;
-- 砍价商品供应商ID
ALTER TABLE `eb_store_bargain` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' AFTER `product_type`;
-- 积分商品供应商ID
ALTER TABLE `eb_store_integral` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' AFTER `product_type`;

-- 订单表增加供应商ID
ALTER TABLE `eb_store_order` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' after `order_id`;
ALTER TABLE `eb_store_order` CHANGE `store_id` `store_id` INT(11) NOT NULL DEFAULT '0' COMMENT '门店id' AFTER `supplier_id`;

-- 退款订单
ALTER TABLE `eb_store_order_refund` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' after `uid`;

-- 订单商品表增加供应商ID
ALTER TABLE `eb_store_order_cart_info` ADD `supplier_id` INT(10) NOT NULL DEFAULT '0' COMMENT '供应商ID' after `staff_id`;

-- 后台管理员
ALTER TABLE `eb_system_admin` ADD `admin_type` tinyint(2) NOT NULL DEFAULT '1' COMMENT '管理员类型 1平台 2门店 4供应商' after `account`;
ALTER TABLE `eb_system_admin` ADD `relation_id` int(10) NOT NULL DEFAULT '0' COMMENT '关联ID' after `admin_type`;

ALTER TABLE `eb_system_attachment` CHANGE `store_id` `relation_id` INT NOT NULL DEFAULT '0' COMMENT '关联id';
ALTER TABLE `eb_system_attachment_category` CHANGE `store_id` `relation_id` INT NOT NULL DEFAULT '0' COMMENT '关联id';

--
-- 表的结构 `eb_supplier_ticket_print`
--

CREATE TABLE IF NOT EXISTS `eb_supplier_ticket_print` (
    `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'id',
    `supplier_id` int(10) NOT NULL COMMENT '供应商ID',
    `develop_id` int(10) NOT NULL DEFAULT '0' COMMENT '用户ID',
    `api_key` varchar(100) NOT NULL DEFAULT '' COMMENT '秘钥',
    `client_id` varchar(100) NOT NULL DEFAULT '' COMMENT '应用ID',
    `terminal_number` varchar(100) NOT NULL DEFAULT '' COMMENT '终端号',
    `status` tinyint(1) UNSIGNED NOT NULL DEFAULT '0' COMMENT '开启状态',
    PRIMARY KEY (`id`),
    KEY `supplier_id` (`supplier_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='配置表';

--
-- 表的结构 `eb_system_supplier`
--

CREATE TABLE IF NOT EXISTS `eb_system_supplier` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `admin_id` int(10) NOT NULL DEFAULT '0' COMMENT '管理员ID',
  `supplier_name` varchar(50) NOT NULL DEFAULT '' COMMENT '供应商名称',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像',
  `name` varchar(255) NOT NULL DEFAULT '' COMMENT '联系人姓名',
  `phone` char(15) NOT NULL DEFAULT '' COMMENT '联系电话',
  `email` varchar(50) NOT NULL DEFAULT '' COMMENT '邮箱',
  `address` varchar(255) NOT NULL DEFAULT '' COMMENT '省市区',
  `province` int(10) NOT NULL DEFAULT '0' COMMENT '省ID',
  `city` int(10) NOT NULL DEFAULT '0' COMMENT '市ID',
  `area` int(10) NOT NULL DEFAULT '0' COMMENT '区ID',
  `street` int(10) NOT NULL DEFAULT '0' COMMENT '街道ID',
  `detailed_address` varchar(255) NOT NULL DEFAULT '' COMMENT '详细地址',
  `sort` int(10) NOT NULL DEFAULT '0' COMMENT '排序',
  `is_show` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 0关闭 1开启',
  `mark` varchar(255) NOT NULL DEFAULT '' COMMENT '备注',
  `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
  `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='供应商表';