-- 积分有效期配置
INSERT INTO `eb_system_config` (`id`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(376, 'integral_effective_status', 'radio', NULL, 11, '1=>开启\n0=>关闭', NULL, NULL, NULL, NULL, '\"0\"', '积分有效期开启', '开启：到期的积分会清空，关闭：积分永久有效', 1, 1),
(377, 'integral_effective_time', 'radio', NULL, 11, '1=>月\n2=>季度\n3=>年', NULL, NULL, NULL, NULL, '\"3\"', '积分有效期', '到期后自动清理上一年/季/月的积分', 0, 1);

-- 去掉首页优惠券弹窗背景
DELETE FROM `eb_system_config` where `menu_name` = 'coupon_img';

--
-- 表的结构 `eb_page_categroy`
--

CREATE TABLE `eb_page_categroy` (
`id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
`pid` int(10) NOT NULL DEFAULT '0' COMMENT '父类id',
`type` VARCHAR(50) NOT NULL DEFAULT 'link' COMMENT '类型:link、special、product、product_category、custom',
`name` varchar(50) NOT NULL DEFAULT '' COMMENT '分类名称',
`sort` SMALLINT(5) NOT NULL DEFAULT '0' COMMENT '排序',
`status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
`add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='页面链接分类';

-- --------------------------------------------------------
INSERT INTO `eb_page_categroy` (`id`, `pid`, `type`, `name`, `sort`, `status`, `add_time`) VALUES
(1, 0, 'link', '商城页面', 99, 1, 1626831994),
(2, 0, 'product', '商品页面', 98, 1, 1626831994),
(3, 0, 'article', '文章页面', 98, 1, 1626831994),
(4, 0, 'custom', '自定义', 97, 1, 1626831994),
(5, 1, 'link', '商城链接', 99, 1, 1626831994),
(6, 1, 'marketing_link', '营销链接', 98, 1, 1626831994),
(7, 1, 'special', '专题页', 97, 1, 1626831994),
(8, 2, 'product_category', '商品分类', 99, 1, 1626831994),
(9, 2, 'product', '商品', 99, 1, 1626831994),
(10, 2, 'seckill', '秒杀商品', 98, 1, 1626831994),
(11, 2, 'bargain', '砍价商品', 97, 1, 1626831994),
(12, 2, 'combination', '拼团商品', 96, 1, 1626831994),
(13, 2, 'integral', '积分商品', 95, 1, 1626831994),
(14, 3, 'news', '文章', 99, 1, 1626831994),
(15, 4, 'custom', '自定义链接', 99, 1, 1626831994);
--
-- 表的结构 `eb_page_link`
--

CREATE TABLE `eb_page_link` (
`id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
`cate_id` int(10) NOT NULL DEFAULT '0' COMMENT '分类id',
`type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '分组1:基础2:分销3:个人中心',
`name` varchar(50) NOT NULL DEFAULT '' COMMENT '页面名称',
`url` varchar(255) NOT NULL DEFAULT '' COMMENT '页面链接',
`param` varchar(255) NOT NULL DEFAULT '' COMMENT '参数',
`example` varchar(255) NOT NULL DEFAULT '' COMMENT '事例',
`status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
`sort` smallint(5) NOT NULL DEFAULT '0' COMMENT '排序',
`add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='页面链接';

--
-- 表的结构 `eb_out_account`
--
CREATE TABLE `eb_out_account` (
  `id` int(11) NOT NULL PRIMARY KEY AUTO_INCREMENT,
  `appid` varchar(50) NOT NULL DEFAULT '' COMMENT '账号',
  `appsecret` varchar(100) NOT NULL DEFAULT '' COMMENT '密钥',
  `title` varchar(200) NOT NULL DEFAULT '' COMMENT '描述',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
  `add_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
  `last_time` int(11) NOT NULL DEFAULT '0' COMMENT '最后一次登录时间',
  `ip` varchar(30) NOT NULL DEFAULT '' COMMENT 'IP',
  `is_del` tinyint(1) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='对外接口账号';

--
-- 转存表中的数据 `eb_page_link`
--

INSERT INTO `eb_page_link` (`id`, `cate_id`, `type`, `name`, `url`, `param`, `example`, `status`, `sort`, `add_time`) VALUES
(1, 6, 5, '抽奖中奖记录', '/pages/activity/lottery/grids/record', ' ', '/pages/activity/lottery/grids/record', 1, 0, 1626837579),
(2, 6, 4, '积分兑换商品列表', '/pages/points_mall/integral_goods_list', ' ', '/pages/points_mall/integral_goods_list', 1, 0, 1626837579),
(3, 6, 4, '积分兑换记录', '/pages/points_mall/exchange_record', ' ', '/pages/points_mall/exchange_record', 1, 0, 1626837579),
(4, 6, 5, '积分抽奖', '/pages/activity/lottery/grids/index?type=1', 'type=1 积分抽奖 type=5订单评价', '/pages/activity/lottery/grids/index?type=1', 1, 0, 1626837579),
(5, 6, 5, '订单支付抽奖', '/pages/activity/lottery/grids/index?type=3', 'type=1 积分抽奖 type=5订单评价', '/pages/activity/lottery/grids/index?type=3', 1, 0, 1626837579),
(6, 6, 5, '推广抽奖', '/pages/activity/lottery/grids/index?type=4', 'type=1 积分抽奖 type=5订单评价', '/pages/activity/lottery/grids/index?type=4', 1, 0, 1626837579),
(7, 6, 5, '订单评价抽奖', '/pages/activity/lottery/grids/index?type=5', 'type=1 积分抽奖 type=5订单评价', '/pages/activity/lottery/grids/index?type=5', 1, 0, 1626837579),
(8, 6, 4, '积分商城', '/pages/points_mall/index', ' ', '/pages/points_mall/index', 1, 0, 1626837579),
(9, 5, 3, '付费会员', '/pages/annex/vip_paid/index', ' ', '/pages/annex/vip_paid/index', 1, 0, 1626837579),
(10, 5, 3, '收银页面', '/pages/annex/offline_pay/index', ' ', '/pages/annex/offline_pay/index', 1, 0, 1626837579),
(11, 5, 3, '充值页面', '/pages/users/user_payment/index', ' ', '/pages/users/user_payment/index', 1, 0, 1626837579),
(12, 5, 3, '订单核销', '/pages/admin/order_cancellation/index', ' ', '/pages/admin/order_cancellation/index', 1, 0, 1626837579),
(13, 5, 3, '统计管理', '/pages/admin/order/index', ' ', '/pages/admin/order/index', 1, 0, 1626837579),
(14, 5, 3, '联系客服', '/pages/customer_list/chat', ' ', '/pages/customer_list/chat', 1, 0, 1626837579),
(15, 5, 3, '佣金排行', '/pages/users/commission_rank/index', ' ', '/pages/users/commission_rank/index', 1, 0, 1626837579),
(16, 5, 3, '推广人排行', '/pages/users/promoter_rank/index', ' ', '/pages/users/promoter_rank/index', 1, 0, 1626837579),
(17, 5, 3, '推广人订单', '/pages/users/promoter-order/index', ' ', '/pages/users/promoter-order/index', 1, 0, 1626837579),
(18, 5, 2, '推广人列表', '/pages/users/promoter-list/index', ' ', '/pages/users/promoter-list/index', 1, 0, 1626837579),
(19, 5, 2, '分销海报', '/pages/users/user_spread_code/index', ' ', '/pages/users/user_spread_code/index', 1, 0, 1626837579),
(20, 5, 3, '提现页面', '/pages/users/user_cash/index', ' ', '/pages/users/user_cash/index', 1, 0, 1626837579),
(21, 5, 2, '我的推广', '/pages/users/user_spread_user/index', ' ', '/pages/users/user_spread_user/index', 1, 0, 1626837579),
(22, 6, 2, '砍价记录', '/pages/activity/bargain/index', ' ', '/pages/activity/bargain/index', 1, 0, 1626837579),
(23, 5, 3, '用户等级', '/pages/users/user_vip/index', ' ', '/pages/users/user_vip/index', 1, 0, 1626837579),
(24, 5, 1, '退款列表', '/pages/users/user_return_list/index', ' ', '/pages/users/user_return_list/index', 1, 0, 1626837579),
(25, 6, 0, '我的优惠券', '/pages/users/user_coupon/index', ' ', '/pages/users/user_coupon/index', 1, 0, 1626837579),
(26, 5, 1, '我的订单', '/pages/users/order_list/index', ' ', '/pages/users/order_list/index', 1, 0, 1626837579),
(27, 6, 4, '积分详情', '/pages/users/user_integral/index', ' ', '/pages/users/user_integral/index', 1, 0, 1626837579),
(28, 5, 3, '个人资料', '/pages/users/user_info/index', ' ', '/pages/users/user_info/index', 1, 0, 1626837579),
(29, 5, 3, '我的账户', '/pages/users/user_money/index', ' ', '/pages/users/user_money/index', 1, 0, 1626837579),
(30, 5, 3, '地址列表', '/pages/users/user_address_list/index', ' ', '/pages/users/user_address_list/index', 1, 0, 1626837579),
(31, 6, 2, '砍价列表', '/pages/activity/goods_bargain/index', ' ', '/pages/activity/goods_bargain/index', 1, 0, 1626837579),
(32, 6, 1, '秒杀列表', '/pages/activity/goods_seckill/index', ' ', '/pages/activity/goods_seckill/index', 1, 0, 1626837579),
(34, 6, 3, '拼团列表', '/pages/activity/goods_combination/index', ' ', '/pages/activity/goods_combination/index', 1, 0, 1626837579),
(35, 5, 3, '收藏页面', '/pages/users/user_goods_collection/index', ' ', '/pages/users/user_goods_collection/index', 1, 0, 1626837579),
(36, 5, 3, '签到页面', '/pages/users/user_sgin/index', ' ', '/pages/users/user_sgin/index', 1, 0, 1626837579),
(37, 5, 1, '精品推荐', '/pages/columnGoods/HotNewGoods/index?type=1&name=精品推荐', 'type=类型ID，1=精品推荐，2=热门榜单，3=首发新品，4=促销单品', '/pages/columnGoods/HotNewGoods/index?type=1&name=精品推荐', 1, 0, 1626837579),
(38, 5, 1, '热门榜单', '/pages/columnGoods/HotNewGoods/index?type=2&name=热门榜单', 'type=类型ID，1=精品推荐，2=热门榜单，3=首发新品，4=促销单品', '/pages/columnGoods/HotNewGoods/index?type=2&name=热门榜单', 1, 0, 1626837579),
(39, 5, 1, '首发新品', '/pages/columnGoods/HotNewGoods/index?type=3&name=首发新品', 'type=类型ID，1=精品推荐，2=热门榜单，3=首发新品，4=促销单品', '/pages/columnGoods/HotNewGoods/index?type=3&name=首发新品', 1, 0, 1626837579),
(40, 5, 1, '促销单品', '/pages/columnGoods/HotNewGoods/index?type=4&name=促销单品', 'type=类型ID，1=精品推荐，2=热门榜单，3=首发新品，4=促销单品', '/pages/columnGoods/HotNewGoods/index?type=4&name=促销单品', 1, 0, 1626837579),
(41, 6, 0, '优惠券列表', '/pages/users/user_get_coupon/index', ' ', '/pages/users/user_get_coupon/index', 1, 0, 1626837579),
(42, 5, 1, '文章列表', '/pages/news_list/index', 'id=文章ID', '/pages/news_list/index', 1, 0, 1626837579),
(43, 5, 1, '分类商品列表', '/pages/goods_list/index', 'sid=1&title=测试分类名称', '/pages/goods_list/index?sid=1&title=测试分类名称', 1, 996, 1626837579),
(44, 5, 3, '个人中心', '/pages/user/index', ' ', '/pages/user/index', 1, 0, 1626837579),
(45, 5, 1, '购物车', '/pages/order_addcart/order_addcart', ' ', '/pages/order_addcart/order_addcart', 1, 997, 1626837579),
(46, 5, 1, '商城分类', '/pages/goods_cate/goods_cate', ' ', '/pages/goods_cate/goods_cate', 1, 998, 1626837579),
(47, 5, 1, '商城首页', '/pages/index/index', ' ', '/pages/index/index', 1, 999, 1626837579),
(48, 5, 3, '佣金记录', '/pages/users/user_spread_money/index?type=2', ' ', '/pages/users/user_spread_money/index?type=2', 1, 0, 1626837579),
(49, 5, 3, '提现记录', '/pages/users/user_spread_money/index?type=1', ' ', '/pages/users/user_spread_money/index?type=1', 1, 0, 1626837579);



-- 新增diy字段
ALTER TABLE `eb_diy`  ADD `is_show` tinyint(1) NOT NULL DEFAULT '0' COMMENT '显示首页'  AFTER `type`;
ALTER TABLE `eb_diy`  ADD `is_bg_color` tinyint(1) NOT NULL DEFAULT '0' COMMENT '颜色是否选中'  AFTER `is_show`;
ALTER TABLE `eb_diy`  ADD `is_bg_pic` tinyint(1) NOT NULL DEFAULT '0' COMMENT '背景图是否选中'  AFTER `is_bg_color`;
ALTER TABLE `eb_diy`  ADD `color_picker` varchar(50) NOT NULL DEFAULT '' COMMENT '背景颜色'  AFTER `is_bg_pic`;
ALTER TABLE `eb_diy`  ADD `bg_pic` varchar(256) NOT NULL DEFAULT '' COMMENT '背景图'  AFTER `color_picker`;
ALTER TABLE `eb_diy`  ADD `bg_tab_val` tinyint(1) NOT NULL DEFAULT '0' COMMENT '背景图图片样式'  AFTER `bg_pic`;
ALTER TABLE `eb_diy`  ADD `order_status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '个人中心订单样式'  AFTER `is_del`;
ALTER TABLE `eb_diy`  ADD `my_banner_status` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '个人中心banner是否显示'  AFTER `order_status`;

-- 新增diy一键换色分类个人中心默认模板
INSERT INTO `eb_diy` (`id`, `version`, `name`, `title`, `cover_image`, `template_name`, `value`, `default_value`, `add_time`, `update_time`, `status`, `type`, `is_show`, `is_bg_color`, `is_bg_pic`, `color_picker`, `bg_pic`, `bg_tab_val`, `is_diy`, `is_del`,`order_status`) VALUES
(null, '1.0', '一键换色', '一键换色', '', 'color_change', '1', NULL, 1626055689, 1627263804, 0, 3, 0, 0, 0, '', '', 0, 1, 0, 0),
(null, '1.0', '分类页选择', '分类页选择', '', 'category', '1', NULL, 1626055689, 1627265822, 0, 3, 0, 0, 0, '', '', 0, 1, 0, 0),
(null, '1.0', '个人中心', '个人中心', '', 'member', '3', NULL, 1626055689, 1627263008, 0, 3, 0, 0, 0, '', '', 0, 1, 0, 1);

-- 新增菜单

INSERT INTO `eb_system_menus` (`id`, `pid`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
(null, 656, '', '主题风格', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/setting/theme_style', '12/656', 1, '', 0, 'admin-setting-theme_style', 0),
(null, 656, '', 'PC商城', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/setting/pc_group_data', '12/656', 1, '', 0, 'setting-system-pc_data', 0);


-- 删除多余菜单
delete From `eb_system_menus` where `menu_path` in ('/admin/setting/pages/links','/admin/setting/pages/special','/admin/setting/system_group_data/kf_adv','/admin/setting/userAgreement/index');

-- 调整数据配置

update `eb_system_group` set `cate_id` = 0 where `config_name` in ('routine_my_menus','pc_home_banner','routine_my_banner','uni_app_link');
update `eb_system_group` set `fields` = '[{\"name\":\"\\u56fe\\u7247\",\"title\":\"pic\",\"type\":\"upload\",\"param\":\"\"},{\"name\":\"\\u94fe\\u63a5\",\"title\":\"url\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u63cf\\u8ff0\",\"title\":\"name\",\"type\":\"input\",\"param\":\"\"}]' where `config_name` = 'routine_my_banner';
update `eb_system_group` set `fields` = '[{\"name\":\"\\u56fe\\u7247(\\u5c3a\\u5bf8:750*280)\",\"title\":\"img\",\"type\":\"upload\",\"param\":\"\"},{\"name\":\"\\u63cf\\u8ff0\",\"title\":\"comment\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u94fe\\u63a5\",\"title\":\"link\",\"type\":\"input\",\"param\":\"\"}]' where `config_name` = 'routine_home_hot_banner';


INSERT INTO `eb_system_menus` (`id`, `pid`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
(1037, 1035, '', '获取设置的主题', 'admin', '', '', 'diy/get_color_change/<type>', 'GET', '[]', 0, 0, 0, 1, '', '12/656/1035', 2, '', 0, '', 0),
(1038, 1035, '', '设置主题风格', 'admin', '', '', 'diy/color_change/<status>/<type>', 'PUT', '[]', 0, 0, 0, 1, 'diy/color_change/:status/:type', '12/656/1035', 2, '', 0, '', 0),
(1039, 128, '', '获取页面链接分类', 'admin', '', '', 'diy/get_page_category', 'GET', '[]', 0, 0, 0, 1, '', '656/128', 2, '', 0, '', 0),
(1040, 128, '', '获取页面链接', 'admin', '', '', 'diy/get_page_link/<cate_id>', 'GET', '[]', 0, 0, 0, 1, '', '656/128', 2, '', 0, '', 0),
(1041, 657, '', '获取个人中心菜单', 'admin', '', '', 'diy/get_member', 'GET', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1042, 657, '', '保存个人中心菜单', 'admin', '', '', 'diy/member_save', 'POST', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1043, 657, '', '获取小程序预览码', 'admin', '', '', 'diy/get_routine_code/<id>', 'GET', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1044, 25, '', '对外接口', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/out', '25', 1, '', 0, 'admin-out', 0),
(1045, 1044, '', '账号列表', 'admin', '', '', 'setting/system_out/index', 'GET', '[]', 0, 0, 0, 1, '', '25/1044', 2, '', 0, '', 0),
(1047, 1044, '', '账号详情', 'admin', '', '', 'setting/system_out/info/<id>', 'GET', '[]', 0, 0, 0, 1, '', '25/1044', 2, '', 0, '', 0),
(1048, 1044, '', '添加账号', 'admin', '', '', 'setting/system_out/save', 'POST', '[]', 0, 0, 0, 1, '', '25/1044', 2, '', 0, '', 0),
(1049, 1044, '', '修改账号', 'admin', '', '', 'setting/system_out/update/<id>', 'POST', '[]', 0, 0, 0, 1, '', '25/1044', 2, '', 0, '', 0),
(1050, 1044, '', '修改状态', 'admin', '', '', 'setting/system_out/set_status/<id>/<status>', 'PUT', '[]', 0, 0, 0, 1, '', '25/1044', 2, '', 0, '', 0),
(1051, 1044, '', '删除账号', 'admin', '', '', 'setting/system_out/delete/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '25/1044', 2, '', 0, '', 0),
(1052, 656, '', '获取PC商城LOGO', 'admin', '', '', 'setting/config/get_system/<name>', 'GET', '[]', 0, 0, 0, 1, '', '656', 2, '', 0, '', 0);

