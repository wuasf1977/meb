<template>
  <view :style="colorStyle" class="px-20 mt-24">
	<view class="mt-20 bg--w111-fff rd-16rpx pt-32 pr-24 pl-24 pb-32">
		<view class="acea-row">
			<view class="w-136 h-136 rd-16">
				<easy-loadimage 
				:image-src="productInfo.image"
				width="136rpx"
				height="136rpx"
				borderRadius="16rpx"></easy-loadimage>
			</view>
			<view class="w-502 ml-24">
				<view class="line1 fs-28 text--w111-333">{{productInfo.store_name }}</view>
				<view class="mt-8 text--w111-999 fs-24 line1">{{attrInfo.suk}}</view>
				<view class="acea-row row-between-wrapper">
					<view class="flex items-end flex-wrap mt-12 w-420">
						<BaseTag
							:text="label.label_name"
							:color="label.color"
							:background="label.bg_color"
							:borderColor="label.border_color"
							:circle="label.border_color ? true : false"
							:imgSrc="label.icon"
							v-for="(label, idx) in productInfo.store_label" :key="idx"></BaseTag>
					</view>
					<view class="fs-24 text--w111-999">共{{cartInfo.cart_num}}{{productInfo.unit_name || '件'}}</view>
				</view>
			</view>
		</view>
		<view class="cell acea-row row-between mt-26">
			<text class="fs-28 w-200">预约日期</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.reservation_time}}</text>
		</view>
		<view class="cell acea-row row-between">
			<text class="fs-28 w-200">预约时段</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.reservation_show_time}}</text>
		</view>
		<view class="cell acea-row row-between" v-if="info.reservation_name">
			<text class="fs-28 w-200">预约人姓名</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.reservation_name}}</text>
		</view>
		<view class="cell acea-row row-between" v-if="info.reservation_phone">
			<text class="fs-28 w-200">预约人手机号</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.reservation_phone}}</text>
		</view>
		<view class="cell acea-row row-between" v-if="info.reservation_phone && info.reservation_type == 3">
			<text class="fs-28 w-200">预约人地址</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.reservation_address}}</text>
		</view>
		<view class="cell acea-row row-between" v-if="info.mark">
			<text class="fs-28 w-200">留言</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.mark}}</text>
		</view>
	</view>
	<view class="mt-20 bg--w111-fff rd-16rpx pt-32 pr-24 pl-24 pb-32" v-if="info.reservation_type == 3 || info.service_time || info.service_end_time">
		<view class="cell acea-row row-between" v-if="info.reservation_type == 3">
			<text class="fs-28 w-200">服务人员名称</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.service_staff_name || '暂无'}}</text>
		</view>
		<view class="cell acea-row row-between" v-if="info.reservation_type == 3">
			<text class="fs-28 w-200">服务人员电话</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.service_staff_phone || '暂无'}}</text>
		</view>
		<view class="cell acea-row row-between" v-if="info.service_time">
			<text class="fs-28 w-200">服务开始时间</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.service_time}}</text>
		</view>
		<view class="cell acea-row row-between" v-if="info.service_end_time">
			<text class="fs-28 w-200">服务结束时间</text>
			<text class="fs-28 flex-1 pl-10 flex-1 text-right">{{info.service_end_time}}</text>
		</view>
	</view>
	<view class="mt-20 bg--w111-fff rd-16rpx pt-32 pr-24 pl-24 pb-32" v-if="info.status==1">
		<view class='fs-28 text--w111-333'>
			<view class="acea-row row-between-wrapper">
				<view>服务凭证</view>
				<view class="fs-24 text--w111-999">{{fontNum}}/100</view>
			</view>
			<textarea class="h-166 mt-24 fs-26" v-model="service_describe" placeholder='请填写服务说明，非必填' placeholder-class="placeholder" maxlength=100 @input="sumfontnum"></textarea>
		</view>
		<view class='acea-row row-between fs-28 text--w111-333 mt-32'>
			<view class='acea-row row-middle'>
				<view class='pictrue mt-22 mr-23 w-148 h-148 relative fs-24 text--w111-bbb rd-16' v-for="(item,index) in service_img" :key="index">
					<image class="w-full h-full rd-16rpx" :src='item' mode="aspectFill"></image>
					<view class='iconfont icon-ic_close abs-rt fs-24 w-32 h-32 bg-w111-999 rd-rt-16rpx rd-lb-16rpx text-center lh-32rpx text--w111-fff' @tap='DelPic(index)'></view>
				</view>
				<view class='acea-row row-center-wrapper row-column mt-22 w-148 h-148 relative fs-24 text--w111-333 rd-16rpx bg--w111-f5f5f5 border-CCCCCC' @tap='uploadpic'
					v-if="service_img.length < 8">
					<image class="w-48 h-48 mb-8" src="../static/ic_camera.png"></image>
					<view>上传凭证</view>
				</view>
			</view>
		</view>
	</view>
	<view v-if="info.reservation_info && info.reservation_info.length" class="mt-20 bg--w111-fff rd-16rpx pt-32 pr-24 pl-24 pb-32">
		<view class="cell fw-600">{{info.custom_form_title}}信息</view>
		<view class="cell flex justify-between" v-for="(item,index) in info.reservation_info" :key="index">
			<text class="fs-28">{{item.titleConfig.value}}</text>
			<view v-if="item.name == 'uploadPicture' && item.value.length < 5"  class="w-462 flex justify-end">
				<view class='pictrue mr-8' v-for="(items,indexs) in item.value" :key="indexs">
				  <image class="w-88 h-88 rd-8rpx" :src='items' mode="aspectFill"></image>
				</view>
			</view>
			<scroll-view scroll-x="true" scroll-with-animation
				class="white-nowrap vertical-middle w-462" show-scrollbar="false"
					v-else-if="item.name == 'uploadPicture' && item.value.length >= 5">
				<view class="inline-block mr-12" v-for="(items,indexs) in item.value" :key="index">
					<image class="w-88 h-88 rd-8rpx" :src="items"></image>
				</view>
			</scroll-view>
			<view v-else-if="item.name == 'dateranges'" class="  fs-28">
			   <text v-if="item.value.length">{{item.value[0]+'/'+item.value[1]}}</text>
			</view>
			<text v-else class="fs-28">{{item.value}}</text>
		</view>
	</view>
	<view class="heights"></view>
	<view class="footer bg-w111-2A7EFB acea-row row-center-wrapper" v-if="info.status==0 && $util.auth('mall-admin-reservation-start')" @click="showModalChange(1)">开始服务</view>
	<view v-if="info.status==1 && $util.auth('mall-admin-reservation-end')">
		<view class="footer bg-w111-2A7EFB acea-row row-center-wrapper" @click="showModalChange(2)">
			<view v-if="stopTime" class="footer bg-w111-FF7E00 acea-row row-center-wrapper">结束服务</view>
			<countDown
			:is-day="false"
			tip-text="结束服务"
			day-text=" "
			hour-text=":"
			minute-text=":"
			second-text=" "
			dotColor="#fff"
			colors="#fff"
			@endTime='endTime'
			v-else
			:datatime="info.service_stop_time"
			></countDown>
		</view>
	</view>
	<tuiModal
		:show="showModal"
		:title="modalTitle"
		:content="modalContent"
		:maskClosable="false"
		:confirmText="confirmText"
		@click="handleTap"></tuiModal>
  </view>
</template>

<script>
import colors from "@/mixins/color";
import { storeReservationDetail,reservationServiceSet } from '@/api/store.js';
import tuiModal from "@/components/tui-modal/index.vue";
import countDown from "@/components/countDown";
export default{
	components: {
		tuiModal,
		countDown
	},
	mixins: [colors],
	data() {
		return {
			id:0,
			info:{},
			cartInfo:{},
			productInfo:{},
			attrInfo:{},
			showModal:false,
			modalContent:'',
			confirmText:'',
			modalTitle:'',
			stopTime:0,
			fontNum:0,
			service_img: [],
			service_describe:''
		}
	},
	computed: {},
	onLoad(options){
		this.id = options.id
		this.reservationOrderDetail();
	},
	methods:{
		// 限制文本框字数
		sumfontnum(e) {
			this.fontNum = e.detail.value.length
		},
		/**
		 * 删除图片
		 * 
		 */
		DelPic: function(e) {
			let index = e,
				that = this,
				pic = this.service_img[index];
			that.service_img.splice(index, 1);
			that.$set(that, 'service_img', that.service_img);
		},
		
		/**
		 * 上传文件
		 * 
		 */
		uploadpic: function() {
			let that = this;
			this.$util.uploadImageOne('upload/image', function(res) {
				that.service_img.push(res.data.url);
				that.$set(that, 'service_img', that.service_img);
			});
		},
		endTime(e){
			this.stopTime = e
		},
		showModalChange(num){
			if(num==1){
				this.modalTitle = '开始服务';
				this.modalContent = '你与指定服务人员不一致，是否确认？';
				this.confirmText = '确认';
				if(this.info.service_staff_id == 0 || this.info.now_staff_id == this.info.service_staff_id){
					this.serviceSet(1)
				}else{
					this.showModal = true;
				}
			}else{
				this.serviceSet(2)
			}
		},
		serviceSet(status){
			let data = {
				status: status,
				service_describe: this.service_describe,
				service_images: this.service_img
			}
			reservationServiceSet(this.id,data).then(res=>{
				if(status==1){
					this.showModal = false;
					this.reservationOrderDetail();
				}else{
					this.$util.Tips({
						title: res.msg
					},'/pages/admin/reservation_list/index');
				}
			}).catch(err=>{
				this.$util.Tips({
					title: err
				})
			})
		},
		handleTap(e){
			if(e.index){
				this.serviceSet(1)
			}else{
				this.showModal = false;
			}
		},
		// 预约详情
		reservationOrderDetail(){
			storeReservationDetail(this.id).then(res=>{
				let data = res.data;
				this.info = data;
				this.cartInfo = data.cart_info;
				this.productInfo = data.cart_info.productInfo;
				this.attrInfo = data.cart_info.productInfo.attrInfo;
			}).catch(err=>{
				this.$util.Tips({
					title: err
				})
			})
		}
	}
}
</script>

<style lang="scss" scoped>
	.pictrue:nth-of-type(4n){
		margin-right: 0;
	}
	.placeholder{
		font-size: 26rpx;
		color: #ccc;
	}
	.cell ~ .cell{
		margin-top: 26rpx;
	}
	.footer{
		width: 710rpx;
		height: 80rpx;
		color: #fff;
		font-size: 28rpx;
		border-radius: 50rpx;
		position: fixed;
		left: 50%;
		margin-left: -355rpx;
		bottom: 20rpx;
		bottom: calc(20rpx + constant(safe-area-inset-bottom)); ///兼容 IOS<11.2/
		bottom: calc(20rpx + env(safe-area-inset-bottom)); ///兼容 IOS>11.2/
		z-index: 20;
	}
	.heights{
		height: calc(140rpx + constant(safe-area-inset-bottom)); ///兼容 IOS<11.2/
		height: calc(140rpx + env(safe-area-inset-bottom)); ///兼容 IOS>11.2/
	}
	/deep/.tui-modal-btn-cancel{
		border:1px solid #2A7EFB;
		color: #2A7EFB;
	}
	/deep/.tui-modal-btn-confirm{
		background-color: #2A7EFB;
	}
</style>