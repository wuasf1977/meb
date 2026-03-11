-- 商品
ALTER TABLE `eb_store_finance_flow` CHANGE `rate` `rate` DECIMAL(5,2) NOT NULL DEFAULT '0.00' COMMENT '费率';

--
ALTER TABLE `eb_store_reservation_order` ADD `service_describe` varchar(255) NOT NULL DEFAULT '' COMMENT '服务描述' AFTER `service_end_time`;
ALTER TABLE `eb_store_reservation_order` ADD `service_images` VARCHAR(2000) NOT NULL DEFAULT '' COMMENT '服务凭证图片记录' AFTER `service_describe`;

UPDATE `eb_system_config` set `info` = '下单赠送经验比例' where `menu_name` = 'order_give_exp';
UPDATE `eb_system_config` set `info` = '签到赠送经验值' where `menu_name` = 'sign_give_exp';
UPDATE `eb_system_config` set `info` = '邀请新用户' where `menu_name` = 'invite_user_exp';
UPDATE `eb_system_config` set `info` = '下单赠送积分比例' where `menu_name` = 'order_give_integral';

UPDATE `eb_system_notification` set `system_title` = '您有个新的提现申请待处理',`system_text` = '您有一笔提现申请待处理，提现金额{money}元!' where `mark` = 'kefu_send_extract_application';
UPDATE `eb_system_notification` set `system_title` = '您有个新的用户收货待处理' where `mark` = 'send_admin_confirm_take_over';

INSERT INTO `eb_system_menus` (`id`, `pid`, `type`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
    (1832, 1576, 1, '', '积分规则', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/marketing/user_point/rule', '1571/1575/1576', 1, '', 0, 'marketing-user_point_rule', 0);