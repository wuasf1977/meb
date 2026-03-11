<template>
    <span class="i-layout-header-trigger i-layout-header-trigger-min">
        <Dropdown :trigger="isMobile ? 'hover' : 'hover'" transfer-class-name='downMenu' transfer placement="right-end" class="i-layout-header-user"
                  :class="{ 'i-layout-header-user-mobile': isMobile }" @on-click="handleClick">
            <Avatar size="small" :src="infor.avatar" v-if="infor.avatar"/>
						<Avatar size="small" :src="headPic" v-else/>
            <!-- <span class="i-layout-header-user-name">{{ infor.account }}</span> -->
            <DropdownMenu slot="list">
				<div class="acea-row row-center-wrapper h-52">
					<Avatar size="small" class="w-30 h-30" :src="infor.avatar" v-if="infor.avatar"/>
					<Avatar size="small" class="w-30 h-30" :src="headPic" v-else/>
					<div class="fs-14 ml-7">{{ infor.account }}</div>
				</div>
				<Divider />
				<DropdownItem name="handover">
				    <span class="iconfont iconshouyintai-jiaojieban"></span>
				    <span class="fs-14 ml-6">{{$t('basicLayout.user.handover')}}</span>
				</DropdownItem>
                <i-link :to="`${roterPre}/system/user`">
                    <DropdownItem>
                        <span class="iconfont iconshouyintai-gerenzhongxin"></span>
                        <span class="fs-14 ml-6">{{ $t('basicLayout.user.center') }}</span>
                    </DropdownItem>
                </i-link>
              <!--<i-link to="/setting/account">-->
              <!--<DropdownItem>-->
              <!--<Icon type="ios-settings-outline" />-->
              <!--<span>{{ $t('basicLayout.user.setting') }}</span>-->
              <!--</DropdownItem>-->
              <!--</i-link>-->
                <DropdownItem name="logout">
                    <span class="iconfont iconshouyintai-tuichu"></span>
                    <span class="fs-14 ml-6">{{ $t('basicLayout.user.logOut') }}</span>
                </DropdownItem>
            </DropdownMenu>
        </Dropdown>
      <!--        <span class="storeBnt" @click="storeTap">切换店员</span>-->
    </span>
</template>
<script>
import Utils from '@/utils/index';
import {mapState, mapActions} from 'vuex';
import "@/assets/js/core.js";
import Setting from '@/setting';

export default {
  name: 'iHeaderUser',
  data() {
    return {
      roterPre: Setting.roterPre,
      headPic: require('@/assets/images/yonghu.png'),
      infor: ''
    }
  },
  computed: {
    ...mapState('store/user', [
      'info'
    ]),
    ...mapState('store/layout', [
      'isMobile',
      'logoutConfirm'
    ])
  },
  methods: {
    ...mapActions('store/account', [
      'logout'
    ]),
    handleClick(name) {
      if (name === 'logout') {
        try {
          window.Jsbridge.invoke('collectLogout',JSON.stringify({'p1-key':'p1-value'}));
        }catch (e){}

        this.logout({
          confirm: this.logoutConfirm,
          vm: this
        });
      }else if(name === 'handover'){
		  this.$emit('handoverTap')
	  }
    },
    storeTap() {
      Utils.$emit('demo', 'msg');
    },
  },
  async mounted() {
    let storage = window.localStorage;
    let value = storage.getItem('cashier_user_info')
    this.infor = JSON.parse(value);
    //       const db = await this.$store.dispatch('store/db/database', {
    //           user: true
    //       });
    //       this.inforrr = db.get('user_info').value();
    // console.log('kkkkk',this.inforrr);
  }
}
</script>
<style lang="stylus">
	.downMenu{
		margin-left: 12px !important;
	}
</style>
<style scoped lang="stylus">
.ivu-divider-horizontal{
	width: 91px;
	min-width: unset;
	margin: 5px auto;
	height: 1px;
}
.ivu-dropdown-item{
	padding: 8px 16px;
	// margin:  0 16px;
}
.storeBnt {
  padding: 9px 12px;
  background: #FFFFFF;
  border-radius: 4px;
  color: #222222;
  font-size: 14px;
  text-align: center;
  line-height: 32px;
  margin-left: 10px;
  cursor: pointer;

  &:hover {
    background-color: rgba(255, 255, 255, 0.9);
  }
}

.i-layout-header-user-name {
  vertical-align: middle;
  font-size 16px;
}
.i-layout-header-trigger-min {
	position: fixed;
	bottom: 36px;
	width: 36px;
	height: 36px;
	padding: 0;
}
.ivu-avatar-small{
	width: 36px;
	height: 36px;
}
</style>
