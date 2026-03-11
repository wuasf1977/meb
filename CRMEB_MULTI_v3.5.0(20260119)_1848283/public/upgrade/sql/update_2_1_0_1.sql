-- 店员增加消息通知开关
ALTER TABLE `eb_system_store_staff` ADD `notify` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '订单通知1开启0关闭' AFTER `status`;

-- 商品规格增加编码
ALTER TABLE `eb_store_product_attr_value` ADD `code` varchar(50) NOT NULL DEFAULT '' COMMENT '编码' AFTER `quota_show`;

-- 商品增加编码
ALTER TABLE `eb_store_product` ADD `code` varchar(50) NOT NULL DEFAULT '' COMMENT '编码' AFTER `brand_com`;



ALTER TABLE `eb_store_order_refund` ADD `refund_goods_explain` varchar(255) NOT NULL DEFAULT '' COMMENT '退货用户说明' AFTER `refund_img`;
ALTER TABLE `eb_store_order_refund` ADD `refund_goods_img` text NOT NULL COMMENT '退货凭证' AFTER `refund_goods_explain`;
