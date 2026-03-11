<template>
	<Modal v-model="modal" footer-hide class-name="member-modal" @on-cancel='close'>
		<div>
			<div class="bg"></div>
		</div>
		<div class="acea-row row-middle mt10" v-if="rowActive.cart_info">
			<div class="max-w-400 fs-16 text-wlll-303133 line1">{{rowActive.cart_info.productInfo.store_name}}</div>
			<div class="w-44 h-24 rd-4 fs-14 acea-row row-center-wrapper bg-w111-1890FF-8 ml-6 text-wlll-1890FF">{{rowActive.reservation_type==2?'到店':'上门'}}</div>
		</div>
		<div v-if="rowActive.cart_info" class="fs-14 text-wlll-303133 mt-12">{{rowActive.cart_info.productInfo.attrInfo.suk}}</div>
		<Form class="mt-24" ref="formValidate" :model="formValidate" :label-width="94">
			<FormItem label="联系电话：" :required="type == 1?true:false">
			  <Input v-if="type == 1" v-model="formValidate.reservation_phone" type="number" placeholder="请输入手机号" class="w-408"></Input>
			  <div v-else class="w-408 h-36 border-1-DDDDDD bg-w111-F9F9F9 text-wlll-303133 fs-14 rd-4 px-15 lh-36">{{rowActive.reservation_phone}}</div>
			</FormItem>
			<FormItem label="联系人：">
			  <Input v-if="type == 1" v-model="formValidate.reservation_name" placeholder="请输入用户昵称" class="w-408"></Input>
			  <div v-else class="w-408 h-36 border-1-DDDDDD bg-w111-F9F9F9 text-wlll-303133 fs-14 rd-4 px-15 lh-36">{{rowActive.reservation_name}}</div>
			</FormItem>
			<FormItem label="预约日期：" :required="type == 1?true:false">
			  <DatePicker v-if="type == 1" :transfer='true' v-model="formValidate.reservation_time" type="date" placeholder="选择日期" @on-change='dataTap' class="w-408"/>
			  <div v-else class="w-408 h-36 border-1-DDDDDD bg-w111-F9F9F9 text-wlll-303133 fs-14 rd-4 px-15 lh-36">{{rowActive.reservation_time}}</div>
			</FormItem>
			<FormItem label="预约时间：" :required="type == 1?true:false">
			  <Select v-if="type == 1" :transfer='true' v-model="formValidate.reservation_time_id" placeholder="请选择" class="w-408 h-36" clearable>
			  	<Option :value ="item.id" v-for="(item,index) in reservationTime">{{item.show_time}}</Option>
			  </Select>
			  <div v-else class="w-408 h-36 border-1-DDDDDD bg-w111-F9F9F9 text-wlll-303133 fs-14 rd-4 px-15 lh-36">{{rowActive.reservation_start}}-{{rowActive.reservation_end}}</div>
			</FormItem>
			<FormItem label="服务人员：" :required="type == 2?true:false">
              <div v-if="type == 3 && (rowActive.status == 1 || rowActive.status == 2)" class="w-408 h-36 border-1-DDDDDD bg-w111-F9F9F9 text-wlll-303133 fs-14 rd-4 px-15 lh-36">{{rowActive.staff_name}}</div>
              <Select v-else :transfer='true' v-model="formValidate.service_staff_id" placeholder="请选择" class="w-408 h-36" clearable>
			  	<Option :value ="item.value" v-for="(item,index) in staffList">{{item.label}}</Option>
			  </Select>
			</FormItem>
			<FormItem v-if="rowActive.reservation_type == 3" label="上门地址：" :required="type == 1?true:false">
			  <Cascader v-if="type == 1" :transfer='true' v-model="rowActive.reservation_address_city_id" :data="addresData" :load-data="loadData" @on-change="addchack" class="w-408"></Cascader>
			  <div v-else class="w-408 h-36 border-1-DDDDDD bg-w111-F9F9F9 text-wlll-303133 fs-14 rd-4 px-15 lh-36">{{regionAddress}}</div>
			</FormItem>
			<FormItem v-if="rowActive.reservation_type == 3" label="详细地址：" :required="type == 1?true:false">
			  <Input v-if="type == 1" v-model="reservationAddress" placeholder="请输入详细地址" class="w-408"></Input>
			  <div v-else class="w-408 h-36 border-1-DDDDDD bg-w111-F9F9F9 text-wlll-303133 fs-14 rd-4 px-15 lh-36">{{reservationAddress}}</div>
			</FormItem>
		</Form>
    <div class="acea-row row-center-wrapper mt-30" style="margin-left: -17px;" v-if="type == 3">
			<div v-if="rowActive.status == 1" @click="close" class="w-152 h-46 rd-30px fs-16 bg-w111-F5F5F5 text-wlll-606266 acea-row row-center-wrapper pointer">取消</div>
			<div v-if="rowActive.status == 0" @click="cancelTap" class="w-152 h-46 rd-30px fs-16 bg-w111-F5F5F5 text-wlll-606266 acea-row row-center-wrapper pointer">取消预约</div>
			<div v-if="rowActive.status == 0" @click="type = 1" class="w-152 h-46 rd-30px fs-16 bg-w111-F5F5F5 text-wlll-606266 acea-row row-center-wrapper pointer ml-20">修改预约</div>
			<div v-if="rowActive.status == 0" @click="serviceStart" class="w-152 h-46 rd-30px fs-16 bg-w111-1890FF text-wlll-FFFFFF acea-row row-center-wrapper pointer ml-20">开始服务</div>
			<div v-if="rowActive.status == 1" @click="writeTap" class="w-152 h-46 rd-30px fs-16 bg-w111-1890FF text-wlll-FFFFFF acea-row row-center-wrapper pointer ml-20">确认核销</div>
		</div>
    <div class="acea-row row-center-wrapper mt-30" style="margin-left: -17px;" v-else>
			<div @click="close" class="w-176 h-46 rd-30px fs-16 bg-w111-F5F5F5 text-wlll-606266 acea-row row-center-wrapper pointer">取消</div>
			<div v-if="type == 1" @click="confirm" class="w-176 h-46 rd-30px fs-16 bg-w111-1890FF text-wlll-FFFFFF acea-row row-center-wrapper pointer ml-20">确认</div>
			<div v-else @click="serviceStart" class="w-176 h-46 rd-30px fs-16 bg-w111-1890FF text-wlll-FFFFFF acea-row row-center-wrapper pointer ml-20">开始服务</div>
		</div>
	</Modal>
</template>

<script>
import { getReservationTime, postOrderUpdate, postOrderService, cityApi } from '@/api/reservation';
export default {
  name: 'edit',
  props: {
    rowActive: {
      type: Object,
      default: () => {}
    },
	staffList: {
	  type: Array,
	  default: () => []
	}
  },
  data() {
    return {
      modal: false,
	  formValidate:{
		reservation_name:'',
		reservation_phone:'',
		reservation_time:'',
		reservation_time_id:0,
		service_staff_id:0
	  },
	  reservationTime:[],
	  id:0,
	  type:1 ,//1：修改；2：开始服务 3：取消预约、修改预约、开始服务（看板）
	  reservationAddress:'', //上门详细地址
	  regionAddress:'', //上门地址
	  addresData:[],
    }
  },
  watch:{
	 rowActive(val){
		this.id = val.id;
		this.formValidate = {
			reservation_name:val.reservation_name,
			reservation_phone:val.reservation_phone,
			reservation_time:val.reservation_time,
			reservation_time_id:val.reservation_time_id,
			service_staff_id:val.service_staff_id
		}
		let address = val.reservation_address.split(" ");
		this.reservationAddress = address[address.length-1];
		address.pop();
		this.regionAddress = address.join('/');
   } 
  },
  mounted() {},
  methods: {
	  addchack(e,selectedData){
	  	this.regionAddress = (selectedData.map(o => o.label)).join("/");
	  },
	  // 省市区数据
	  cityInfo(data){
	      cityApi(data).then(res=>{
	          this.addresData = res.data
	      })
	  },
	  loadData(item, callback) {
	      item.loading = true;
	      cityApi({pid:item.value}).then(res=>{
	          item.children = res.data;
	          item.loading = false;
	          callback();
	      });
	  },
	  serviceStart(){
		  if(!this.formValidate.service_staff_id){
			return this.$Message.error('请选择服务人员');
		  }
		  let data = {
			status:1,
			service_staff_id:this.formValidate.service_staff_id
		  }
		postOrderService(this.id,data).then(res=>{
			this.$Message.success(res.msg);
			this.modal = false;
			this.$emit('submitSuccess')
		}).catch(err=>{
			this.$Message.error(err.msg);
		})
	  },
	  reservationTimeTap(id){
		getReservationTime(id).then(res=>{
			this.reservationTime = res.data;
		}).catch(err=>{
			this.$Message.error(err.msg);
		})
	  },
	  dataTap(e){
		this.formValidate.reservation_time = e;
	  },
	  confirm(){
		if(!this.formValidate.reservation_phone){
			return this.$Message.error('请输入联系电话')
		}
		if(!/^1(3|4|5|7|8|9|6)\d{9}$/.test(this.formValidate.reservation_phone)){
			return this.$Message.error('请输入正确的联系电话');
		}
		if(!this.formValidate.reservation_time){
			return this.$Message.error('请选择预约日期')
		}
		if(!this.formValidate.reservation_time_id){
			return this.$Message.error('请选择预约时间')
		}
		if(this.rowActive.reservation_type==3){
			if(!this.rowActive.reservation_address_city_id.length){
				return this.$Message.error('请选择省市区')
			}
			if(!this.reservationAddress){
				return this.$Message.error('请输入上门地址')
			}
		}
		let address = this.regionAddress+'/'+this.reservationAddress;
		this.formValidate.reservation_address = address;
		postOrderUpdate(this.id,this.formValidate).then(res=>{
			this.$Message.success(res.msg);
			this.modal = false;
			this.$emit('submitSuccess')
		}).catch(err=>{
			this.$Message.error(err.msg);
		})
	  },
	  close(){
      this.modal = false;
	  },
    cancelTap() {
      this.$emit('cancelTap', this.rowActive);
    },
    writeTap() {
      this.$emit('writeTap', this.rowActive);
    }
  }
}
</script>

<style lang="stylus" scoped>
	.bg{
		position: absolute;
		width: 424px;
		height: 85px;
		background: linear-gradient( 270deg, rgba(24,101,255,0.54) 0%, #1890FF 100%);
		top:-46px;
		left:-46px;
		opacity: 0.2;
		filter: blur(80px);
	}
	/deep/.ivu-input{
		height: 36px !important;
		line-height: 36px !important;
		border-radius: 4px !important;
		padding-left: 15px !important;
	}
	/deep/.ivu-form-item{
		margin-bottom: 20px;
	}
	/deep/.ivu-modal{
		width: 580px !important;
		overflow: hidden
	}
	/deep/.ivu-modal-body{
		padding-left: 35px !important;
	}
	/deep/.ivu-select-selection{
		height: 36px !important;
		border-radius: 4px !important;
		padding-left: 6px !important;
	}
	/deep/.ivu-select-single .ivu-select-selection .ivu-select-placeholder,
	/deep/.ivu-select-single .ivu-select-selection .ivu-select-selected-value{
		height: 36px !important;
		line-height: 36px !important;
	}
</style>