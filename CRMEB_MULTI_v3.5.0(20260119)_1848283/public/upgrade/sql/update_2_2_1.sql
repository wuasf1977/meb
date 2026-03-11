-- 商品限购
ALTER TABLE `eb_store_product` ADD `is_limit` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否开启限购';
ALTER TABLE `eb_store_product` ADD `limit_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '限购类型1单次限购2永久限购';
ALTER TABLE `eb_store_product` ADD `limit_num` int(11) NOT NULL DEFAULT '0' COMMENT '限购数量';
-- 分销层级
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, '0', 'brokerage_level', 'radio', '', '76', '1=>一级分销\r\n2=>二级分销', '1', '', '0', '0', '\"2\"', '分销层级', '分销层级', '0', '1'),
(null, 0, 'system_comment_time', 'text', 'number', 27, '', 0, 'required:true,digits:true,min:0', 100, 0, 0, '自动默认好评时间', '系统自动默认好评时间,单位(天),0为不设置自动默认好评', 80, 1);


INSERT INTO `eb_system_menus` (`id`, `pid`, `type`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
(null, 1092, 1, '', '用户设置', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/user/setup_user', '9/1092', 1, '', 0, 'user-user-setup_user', 0);