-- 订单表增加父类id
ALTER TABLE `eb_store_order` ADD `pid` INT(10) NOT NULL DEFAULT '0' COMMENT '父类订单id' AFTER `id`;
ALTER TABLE `eb_store_order` ADD `discount_id` INT(10) NOT NULL DEFAULT '0' COMMENT '优惠套餐id' AFTER `bargain_id`;

-- 购物车增加字段
ALTER TABLE `eb_store_cart` ADD `discount_id` INT(10) NOT NULL DEFAULT '0' COMMENT '优惠套餐id' AFTER `bargain_id`;

-- 订单详情表
ALTER TABLE `eb_store_order_cart_info` ADD `split_status` INT(1) NOT NULL DEFAULT '0' COMMENT '0:未拆分1:还可以拆分2：拆分完成' AFTER `product_id`;
ALTER TABLE `eb_store_order_cart_info` ADD `surplus_num` INT(10) NOT NULL DEFAULT '0' COMMENT '拆分后剩余数量	' AFTER `product_id`;
ALTER TABLE `eb_store_order_cart_info` ADD `cart_num` INT(10) NOT NULL DEFAULT '0' COMMENT '数量	' AFTER `product_id`;
ALTER TABLE `eb_store_order_cart_info` ADD `old_cart_id` varchar(50) NOT NULL DEFAULT '' COMMENT '拆单前cart_id' AFTER `product_id`;

-- 新增优惠套餐表
CREATE TABLE `eb_store_discounts` (
`id` int(10) NOT NULL AUTO_INCREMENT COMMENT '自增ID',
`title` varchar(255) NOT NULL DEFAULT '' COMMENT '套餐名称',
`image` varchar(500) NOT NULL DEFAULT '' COMMENT '组合套餐主图',
`type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '套餐类型0固定1搭配',
`is_limit` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否限量0不限量1限量',
`limit_num` int(10) NOT NULL DEFAULT '0' COMMENT '限量个数',
`link_ids` varchar(255) NOT NULL DEFAULT '' COMMENT '关联标签',
`product_ids` varchar(255) DEFAULT '' COMMENT '商品IDS',
`is_time` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否限时0不限时1限时',
`start_time` int(11) NOT NULL DEFAULT '0' COMMENT '开始时间',
`stop_time` int(11) NOT NULL DEFAULT '0' COMMENT '结束时间',
`sort` int(10) NOT NULL DEFAULT '0' COMMENT '排序',
`add_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
`free_shipping` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否包邮0不包邮1包邮',
`status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否上架0不上架1上架',
`is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除0未删除1已删除',
PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='组合套餐表';

-- 新增优惠套餐商品表
CREATE TABLE `eb_store_discounts_products` (
`id` int(11) NOT NULL AUTO_INCREMENT COMMENT '自增ID',
`discount_id` int(11) NOT NULL COMMENT '优惠套餐ID',
`product_id` int(11) NOT NULL COMMENT '商品ID',
`title` varchar(255) NOT NULL COMMENT '商品名称',
`image` varchar(500) NOT NULL DEFAULT '' COMMENT '商品图',
`type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否搭配0不是1是',
`temp_id` int(11) NOT NULL DEFAULT '0' COMMENT '运费模版Id',
PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='组合套餐商品表';

INSERT INTO `eb_system_menus` (`id`, `pid`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
(959, 27, '', '优惠套餐', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/marketing/store_discounts/index', '27', 1, '', 0, 'marketing-store_discounts-index', 0),
(960, 959, '', '用户标签', 'admin', '', '', 'user/user_label', 'GET', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(961, 959, '', '套餐上下架', 'admin', '', '', 'marketing/discounts/set_status/<id>/<status>', 'GET', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(962, 959, '', '删除套餐', 'admin', '', '', 'dmarketing/iscounts/del/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(963, 959, '', '套餐详情', 'admin', '', '', 'marketing/discounts/info/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(964, 959, '', '套餐保存', 'admin', '', '', 'marketing/discounts/save', 'POST', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(965, 581, '', '拆单发货', 'admin', '', '', '', '', '[]', 0, 0, 0, 1, '/admin/order/split_delivery', '4/5/581', 1, '', 0, '/admin/order/split_delivery', 0),
(966, 5, '', '子订单列表', 'admin', '', '', '', '', '[]', 0, 0, 0, 1, '/admin/order/split_list', '4/5', 1, '', 0, '/admin/order/split_list', 0),
(967, 966, '', '获取子订单列表', 'admin', '', '', 'order/split_order/<id>', 'GET', '[]', 0, 0, 0, 1, '', '4/5/966', 2, '', 0, 'order_split_order', 0),
(968, 209, '', '获取订单可拆分商品列表', 'admin', '', '', 'order/split_cart_info/<id>', 'GET', '[]', 0, 0, 0, 1, '', '4/5/581/209', 2, '', 0, 'order_split_cart_info', 0),
(969, 209, '', '订单拆分发货', 'admin', '', '', 'order/split_delivery/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '4/5/581/209', 2, '', 0, 'order_split_delivery', 0),
(970, 959, '', '获取套餐列表', 'admin', '', '', 'marketing/discounts/list', 'get', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0);