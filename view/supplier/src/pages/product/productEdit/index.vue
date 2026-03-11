<template>
  <div class="article-manager video-icon form-submit" id="shopp-manager">
    <div class="i-layout-page-header">
      <PageHeader class="product_tabs">
        <div slot="title" class="acea-row row-middle">
          <router-link :to="{ path: `${roterPre}/product/index` }">
            <div class="font-sm after-line">
              <span class="iconfont iconfanhui"></span>
              <span class="pl10">返回</span>
            </div>
          </router-link>
          <span
            v-text="$route.params.id ? '编辑商品' : '添加商品'"
            class="mr20 ml16"
          ></span>
        </div>
      </PageHeader>
    </div>
    <Card :bordered="false" dis-hover class="ivu-mt">
      <div class="new_tab">
        <Tabs v-model="currentTab" @on-click="onhangeTab">
          <TabPane
            v-for="(item, index) in headTab"
            :key="index"
            :label="item.title"
            :name="item.name"
          ></TabPane>
        </Tabs>
      </div>
      <Form
        class="formValidate mt20"
        ref="formValidate"
        :rules="ruleValidate"
        :model="formValidate"
        :label-width="labelWidth"
        :label-position="labelPosition"
        @submit.native.prevent
      >
        <!-- 基础信息 -->
        <Row :gutter="24" type="flex" v-show="currentTab === '1'">
          <Col span="24">
            <FormItem label="商品名称：" prop="store_name">
              <Input
                v-model="formValidate.store_name"
                placeholder="请输入商品名称"
                v-width="'50%'"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品分类：" prop="cate_id">
              <el-cascader
                placeholder="请选择商品分类"
                v-width="'50%'"
                size="mini"
                v-model="formValidate.cate_id"
                :options="treeSelect"
                :props="props"
                filterable
                clearable
              >
              </el-cascader>
            </FormItem>
          </Col>
          <Col span="24" class="brandName">
            <FormItem label="商品品牌：" prop="">
              <Cascader
                :data="brandData"
                placeholder="请选择商品品牌"
                change-on-select
                v-model="formValidate.brand_id"
                filterable
                v-width="'50%'"
              ></Cascader>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="单位：" prop="unit_name">
              <Select
                v-model="formValidate.unit_name"
                clearable
                filterable
                v-width="'50%'"
                placeholder="请输入单位"
              >
                <Option
                  v-for="(item, index) in unitNameList"
                  :value="item.name"
                  :key="index"
                  >{{ item.name }}</Option
                >
              </Select>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem
              label="商品标签："
              prop="store_label_id"
              class="labelClass"
            >
              <div class="acea-row row-middle">
                <div
                  class="labelInput acea-row row-between-wrapper"
                  @click="openStoreLabel"
                >
                  <div style="width: 90%">
                    <div v-if="storeDataLabel.length">
                      <Tag
                        closable
                        v-for="(item, index) in storeDataLabel"
                        :key="item.id"
                        @on-close="closeStoreLabel(item)"
                        >{{ item.label_name }}</Tag
                      >
                    </div>
                    <span class="span" v-else>选择商品标签</span>
                  </div>
                  <div class="iconfont iconxiayi"></div>
                </div>
                <span class="addClass" @click="addStoreLabel">新增标签</span>
              </div>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品编码：" prop="">
              <Input
                v-model="formValidate.code"
                placeholder="请输入商品编码"
                v-width="'50%'"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品轮播图：" prop="slider_image">
              <div class="acea-row">
                <div
                  class="pictrue"
                  v-for="(item, index) in formValidate.slider_image"
                  :key="index"
                  draggable="true"
                  @dragstart="handleDragStart($event, item)"
                  @dragover.prevent="handleDragOver($event, item)"
                  @dragenter="handleDragEnter($event, item)"
                  @dragend="handleDragEnd($event, item)"
                >
                  <img v-lazy="item" />
                  <Button
                    shape="circle"
                    icon="md-close"
                    @click.native="handleRemove(index)"
                    class="btndel"
                  ></Button>
                </div>
                <div
                  v-if="formValidate.slider_image.length < 10"
                  class="upLoad acea-row row-center-wrapper"
                  @click="modalPicTap('duo')"
                >
                  <Icon type="ios-camera-outline" size="26" />
                </div>
                <Input
                  v-model="formValidate.slider_image[0]"
                  class="input-display"
                ></Input>
              </div>
              <div class="tips">
                建议尺寸：800 *
                800px，可拖拽改变图片顺序，默认首张图为主图，最多上传10张
              </div>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="添加视频：">
              <i-switch v-model="formValidate.video_open" size="large">
                <span slot="open">开启</span>
                <span slot="close">关闭</span>
              </i-switch>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.video_open">
            <FormItem label="视频类型：">
              <RadioGroup v-model="seletVideo" @on-change="changeVideo">
                <Radio :label="0" class="radio">本地视频</Radio>
                <Radio :label="1">视频链接</Radio>
              </RadioGroup>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.video_open">
            <FormItem label="" prop="video_link">
              <Input
                v-if="seletVideo == 1 && !formValidate.video_link"
                v-width="'50%'"
                v-model="videoLink"
                placeholder="请输入视频链接"
              />
              <input
                type="file"
                ref="refid"
                @change="zh_uploadFile_change"
                class="input-display"
              />
              <div
                v-if="
                  seletVideo == 0 &&
                  (upload_type !== '1' || videoLink) &&
                  !formValidate.video_link
                "
                class="ml10 videbox"
                @click="zh_uploadFile"
              >
                +
              </div>
              <Button
                v-if="
                  seletVideo == 1 &&
                  (upload_type !== '1' || videoLink) &&
                  !formValidate.video_link
                "
                type="primary"
                icon="ios-cloud-upload-outline"
                class="uploadVideo"
                @click="zh_uploadFile"
                >确认添加</Button
              >
              <Upload
                v-if="upload_type === '1' && !videoLink"
                :show-upload-list="false"
                :action="fileUrl2"
                :before-upload="videoSaveToUrl"
                :data="uploadData"
                :headers="header"
                :multiple="true"
                style="display: inline-block"
              >
                <div
                  v-if="seletVideo === 0 && !formValidate.video_link"
                  class="videbox"
                >
                  +
                </div>
              </Upload>
              <div class="iview-video-style" v-if="formValidate.video_link">
                <video
                  class="video-style"
                  :src="formValidate.video_link"
                  controls="controls"
                >
                  您的浏览器不支持 video 标签。
                </video>
                <div class="mark"></div>
                <Icon
                  type="ios-trash-outline"
                  class="iconv"
                  @click="delVideo"
                />
              </div>
              <Progress
                class="progress"
                :percent="progress"
                :stroke-width="5"
                v-if="upload.videoIng || videoIng"
              />
              <div class="tips">建议时长：9～30秒，视频宽高比16:9</div>
            </FormItem>
          </Col>
          <Col span="24" class="goodsShow">
            <FormItem label="上架时间：">
              <RadioGroup v-model="formValidate.is_show" @on-change="goodsOn">
                <Radio :label="1">
                  <Icon type="social-apple"></Icon>
                  <span>立即上架</span>
                </Radio>
                <Radio :label="2">
                  <Icon type="social-android"></Icon>
                  <span>定时上架</span>
                </Radio>
                <Radio :label="0">
                  <Icon type="social-windows"></Icon>
                  <span>放入仓库</span>
                </Radio>
              </RadioGroup>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.is_show == 2">
            <FormItem label="">
              <DatePicker
                type="datetime"
                @on-change="onchangeShow"
                :options="startPickOptions"
                :value="formValidate.auto_on_time"
                v-model="formValidate.auto_on_time"
                placeholder="请选择上架时间"
                format="yyyy-MM-dd HH:mm"
                style="width: 260px"
              ></DatePicker>
            </FormItem>
          </Col>
          <Col span="24" class="goodsShow">
            <FormItem label="定时下架：">
              <Switch
                v-model="off_show"
                :true-value="1"
                :false-value="0"
                size="large"
                @on-change="goodsOff"
              >
                <span slot="open">开启</span>
                <span slot="close">关闭</span>
              </Switch>
            </FormItem>
          </Col>
          <Col span="24" v-if="off_show == 1">
            <FormItem label="">
              <DatePicker
                type="datetime"
                @on-change="onchangeOff"
                :options="endPickOptions"
                :value="formValidate.auto_off_time"
                v-model="formValidate.auto_off_time"
                placeholder="请选择下架时间"
                format="yyyy-MM-dd HH:mm"
                style="width: 260px"
              ></DatePicker>
              <div class="tips">
                开启定时下架后，系统会在设置时间下架该商品。下架时间需晚于开售时间，商品才能定时开售。
              </div>
            </FormItem>
          </Col>
        </Row>
        <!-- 规格库存 -->
        <Row :gutter="24" type="flex" v-show="currentTab === '2'">
          <Col span="24">
            <FormItem label="商品规格：" props="spec_type">
              <div class="flex-y-center">
                <RadioGroup v-model="formValidate.spec_type">
                  <Radio :label="0" class="radio">单规格</Radio>
                  <Radio :label="1">多规格</Radio>
                </RadioGroup>
                <Dropdown v-if="formValidate.spec_type == 1 && ruleList.length" @on-click="confirm">
                  <span class="pl-14 text-blue pointer">
                    选择规格模板
                    <Icon type="ios-arrow-down"></Icon>
                  </span>
                  <template #list>
                    <DropdownMenu>
                      <DropdownItem
                        v-for="(item, index) in ruleList"
                        :key="item.id"
                        :name="item.id"
                        >{{ item.rule_name }}</DropdownItem
                      >
                    </DropdownMenu>
                  </template>
                </Dropdown>
              </div>
            </FormItem>
          </Col>
          <!-- 多规格 -->
          <Col span="24" v-if="formValidate.spec_type === 1" class="noForm">
            <FormItem label="商品规格：">
              <div class="specifications" v-show="attrs.length">
                <draggable
                  group="specifications"
                  :list="attrs"
                  handle=".move-icon"
                  @end="onMoveSpec"
                  animation="300"
                >
                  <div
                    class="specifications-item pointer active"
                    v-for="(item, index) in attrs"
                    :key="index"
                    @click="changeCurrentIndex(index)"
                  >
                    <div class="move-icon">
                      <span class="iconfont icondrag2"></span>
                    </div>
                    <i
                      class="del ivu-icon ivu-icon-md-close-circle"
                      @click="handleRemoveRole(index)"
                    />
                    <div class="specifications-item-box">
                      <div class="lineBox"></div>
                      <div class="specifications-item-name mb18">
                        <Input
                          v-model="item.value"
                          placeholder="规格名称"
                          :maxlength="30"
                          show-word-limit
                          @on-change="attrChangeValue(index, item.value)"
                          @on-focus="handleFocus(item.value)"
                          class="specifications-item-name-input"
                        ></Input>
                        <Checkbox
                          class="ml20"
                          v-model="item.add_pic"
                          :disabled="!item.add_pic && !canSel"
                          :true-value="1"
                          :false-value="0"
                          @on-change="(e) => addPic(e, index)"
                          >添加规格图</Checkbox
                        >
                        <el-tooltip
                          class="item"
                          effect="dark"
                          content="添加规格图片, 仅支持打开一个(建议尺寸:800*800)"
                          placement="right"
                        >
                          <Icon type="md-information-circle" />
                        </el-tooltip>
                      </div>
                      <div class="rulesBox ml30">
                        <draggable
                          class="item"
                          :list="item.detail"
                          handle=".drag"
                          @end="onMoveSpec"
                        >
                          <div
                            v-for="(j, indexn) in item.detail"
                            :key="indexn"
                            class="mr10 spec drag relative"
                          >
                            <i
                              class="del2 ivu-icon ivu-icon-md-close-circle"
                              @click="
                                handleRemove2(item.detail, indexn, j.value)
                              "
                            />
                            <Input
                              v-model="j.value"
                              placeholder="规格值"
                              :maxlength="30"
                              show-word-limit
                              @on-change="attrDetailChangeValue(j.value, index)"
                              @on-focus="handleFocus(j.value)"
                              @on-blur="handleBlur()"
                            >
                              <template slot="prefix">
                                <span class="iconfont icondrag2"></span>
                              </template>
                            </Input>
                            <div class="img-popover" v-if="item.add_pic">
                              <div class="popper-arrow"></div>
                              <div
                                class="popper"
                                @click="handleSelImg(index, indexn)"
                              >
                                <img class="img" v-if="j.pic" :src="j.pic" />
                                <i v-else class="el-icon-plus"></i>
                              </div>
                              <i
                                v-if="j.pic"
                                class="img-del el-icon-error"
                                @click="handleRemoveImg(j)"
                              ></i>
                            </div>
                          </div>
                          <el-popover
                            :ref="'popoverRef_' + index"
                            placement=""
                            width="210"
                            trigger="click"
                            @after-enter="handleShowPop(index)"
                            :style="{'min-height': (item.add_pic == 1 && item.detail.length) ? '121px' : ''}"
                          >
                            <Input
                              :ref="'inputRef_' + index"
                              placeholder="请输入规格值"
                              :maxlength="30"
                              show-word-limit
                              v-model="formDynamic.attrsVal"
                              @keyup.enter.native="
                                createAttr(formDynamic.attrsVal, index)
                              "
                              @on-blur="createAttr(formDynamic.attrsVal, index)"
                            >
                            </Input>
                            <a class="addfont" slot="reference">添加规格值</a>
                          </el-popover>
                        </draggable>
                      </div>
                    </div>
                  </div>
                </draggable>
              </div>
              <Button v-if="attrs.length < 4" @click="handleAddRole()"
                >添加新规格</Button
              >
              <Button
                v-if="attrs.length"
                class="save-btn"
                @click="handleSaveAsTemplate()"
                >另存为模板</Button
              >
            </FormItem>
            <FormItem
              label="商品属性："
              prop=""
              v-show="manyFormValidate.length"
            >
              <el-table
                size="small"
                :data="manyFormValidate"
                style="width: 100%"
                :cell-class-name="tableCellClassName"
                :span-method="objectSpanMethod"
                :header-row-class-name="headerRowClassName"
                border
              >
                <el-table-column
                  v-for="(item, index) in formData.header"
                  :key="index"
                  :label="item.title"
                  :min-width="item.minWidth || '100'"
                  :fixed="item.fixed"
                >
                  <template slot-scope="scope">
                    <!-- 批量设置 -->
                    <template v-if="scope.$index == 0">
                      <template v-if="item.key">
                        <div
                          v-if="
                            attrs.length &&
                            attrs[scope.column.index] &&
                            manyFormValidate.length
                          "
                        >
                          <el-select
                            size="small"
                            v-model="oneFormBatch[0][item.title]"
                            :placeholder="`请选择${item.title}`"
                            clearable
                          >
                            <el-option
                              v-for="val in attrs[scope.column.index].detail"
                              :key="val.value"
                              :label="val.value"
                              :value="val.value"
                            >
                            </el-option>
                          </el-select>
                        </div>
                      </template>
                      <template v-else-if="item.slot === 'pic'">
                        <div
                          class="pictrueBox small flex-center"
                          @click="setAllPic()"
                        >
                          <div class="pictrue" v-if="oneFormBatch[0].pic">
                            <img v-lazy="oneFormBatch[0].pic" />
                          </div>
                          <div
                            class="upLoad acea-row row-center-wrapper"
                            v-else
                          >
                            <Icon type="ios-camera-outline" size="26" />
                          </div>
                        </div>
                      </template>
                      <template v-else-if="item.slot === 'settle_price'">
                        <InputNumber
                          :controls="false"
                          v-model="oneFormBatch[0].settle_price"
                          :min="0"
                          :max="9999999999"
                          class="priceBox"
                        ></InputNumber>
                      </template>
                      <template v-else-if="item.slot === 'stock'">
						<div v-if="$route.params.id">--</div>
                        <InputNumber
						  v-else
                          :controls="false"
                          v-model="oneFormBatch[0].stock"
                          :disabled="formValidate.virtual_type == 1"
                          :min="0"
                          :max="9999999999"
                          class="priceBox"
                          clearable
                        ></InputNumber>
                      </template>
					  <template v-else-if="item.slot === 'inventory'">
						  <Input v-model="oneFormBatch[0].inventory" type="number" @on-change="handleChange($event)" @on-keypress="handleKeyPress">
						  	<Select v-model="oneFormBatch[0].pm" slot="prepend" style="width: 70px" transfer>
						  		<Option :value="1" style="font-size: 12px !important;">入库</Option>
						  		<Option :value="0" style="font-size: 12px !important;">出库</Option>
						  	</Select>
						  </Input>
					  </template>
                      <template v-else-if="item.slot === 'fictitious'">
                        --
                      </template>
                      <template v-else-if="item.slot === 'code'">
                        <Input v-model="oneFormBatch[0].code"></Input>
                      </template>
                      <template v-else-if="item.slot === 'bar_code'">
                        <Input v-model="oneFormBatch[0].bar_code"></Input>
                      </template>
                      <template v-else-if="item.slot === 'weight'">
                        <InputNumber
                          :controls="false"
                          v-model="oneFormBatch[0].weight"
                          :step="0.1"
                          :min="0"
                          :max="9999999999"
                          class="priceBox"
                          clearable
                        ></InputNumber>
                      </template>
                      <template v-else-if="item.slot === 'volume'">
                        <InputNumber
                          :controls="false"
                          v-model="oneFormBatch[0].volume"
                          :step="0.1"
                          :min="0"
                          :max="9999999999"
                          class="priceBox"
                          clearable
                        ></InputNumber>
                      </template>
                      <template v-else-if="item.slot === 'selected_spec'">
                        --
                      </template>
                      <template v-else-if="item.slot === 'action'">
                        <a @click="batchAdd">批量修改</a>
                        <Divider type="vertical" />
                        <a @click="batchDel">清空</a>
                      </template>
                    </template>
                    <template v-else>
                      <template v-if="item.key">
                        <div>
                          <span>{{ scope.row.detail[item.key] }}</span>
                        </div>
                      </template>
                      <template v-if="item.slot === 'pic'">
                        <div
                          class="pictrueBox small flex-center"
                          @click="setAttrPic(scope.$index)"
                        >
                          <div
                            class="pictrue"
                            v-if="manyFormValidate[scope.$index].pic"
                          >
                            <img v-lazy="manyFormValidate[scope.$index].pic" />
                          </div>
                          <div
                            class="upLoad acea-row row-center-wrapper"
                            v-else
                          >
                            <Icon type="ios-camera-outline" size="26" />
                          </div>
                        </div>
                      </template>
                      <template v-else-if="item.slot === 'settle_price'">
                        <InputNumber
                          :controls="false"
                          v-model="manyFormValidate[scope.$index].settle_price"
                          :min="0"
                          :max="9999999999"
                          class="priceBox"
                        ></InputNumber>
                      </template>
                      <template v-else-if="item.slot === 'stock'">
						<div class="stock-input-box on" v-if="$route.params.id">{{ manyFormValidate[scope.$index].stock }}
						  <span v-show="manyFormValidate[scope.$index].pm == 1">(调整后{{ manyFormValidate[scope.$index].stock + Number(manyFormValidate[scope.$index].inventory) }})</span>
						  <span v-show="manyFormValidate[scope.$index].pm == 0">(调整后{{ manyFormValidate[scope.$index].stock - Number(manyFormValidate[scope.$index].inventory) }})</span>
						</div>
                        <InputNumber
						  v-else
                          :controls="false"
                          v-model="manyFormValidate[scope.$index].stock"
                          :min="0"
                          :max="9999999999"
                          :precision="0"
                          class="priceBox"
                        ></InputNumber>
                      </template>
					  <template v-else-if="item.slot === 'inventory'">
						  <Input v-model="manyFormValidate[scope.$index].inventory" type="number" transfer @on-change="handleChange($event,scope.$index,1)" @on-keypress="handleKeyPress">
						  	<Select v-model="manyFormValidate[scope.$index].pm" slot="prepend" style="width: 70px" transfer>
						  		<Option :value="1" style="font-size: 12px !important;">入库</Option>
						  		<Option :value="0" style="font-size: 12px !important;">出库</Option>
						  	</Select>
						  </Input>
					  </template>
                      <template v-else-if="item.slot === 'code'">
                        <Input
                          v-model="manyFormValidate[scope.$index].code"
                        ></Input>
                      </template>
                      <template v-else-if="item.slot === 'bar_code'">
                        <Input
                          v-model="manyFormValidate[scope.$index].bar_code"
                        ></Input>
                      </template>
                      <template v-else-if="item.slot === 'weight'">
                        <InputNumber
                          :controls="false"
                          v-model="manyFormValidate[scope.$index].weight"
                          :min="0"
                          :max="9999999999"
                          class="priceBox"
                        ></InputNumber>
                      </template>
                      <template v-else-if="item.slot === 'volume'">
                        <InputNumber
                          :controls="false"
                          v-model="manyFormValidate[scope.$index].volume"
                          :min="0"
                          :max="9999999999"
                          class="priceBox"
                        ></InputNumber>
                      </template>
                      <template v-else-if="item.slot === 'selected_spec'">
                        <Switch
                          v-model="
                            manyFormValidate[scope.$index].is_default_select
                          "
                          :true-value="1"
                          :false-value="0"
                          @on-change="changeDefaultSelect(scope.$index)"
                        />
                      </template>
                      <template v-else-if="item.slot === 'action'">
                        <Switch
                          size="large"
                          v-model="manyFormValidate[scope.$index].is_show"
                          :true-value="1"
                          :false-value="0"
                          @on-change="changeDefaultShow(scope.$index)"
                        >
                          <template #open>
                            <span>显示</span>
                          </template>
                          <template #close>
                            <span>隐藏</span>
                          </template>
                        </Switch>
                      </template>
                    </template>
                  </template>
                </el-table-column>
              </el-table>
            </FormItem>
          </Col>
          <!-- 单规格-->
          <div v-if="formValidate.spec_type === 0" style="width: 100%">
            <Col span="24">
              <FormItem label="图片：" prop="image">
                <div
                  class="pictrueBox"
                  @click="modalPicTap('dan', 'danTable', 0)"
                >
                  <div class="pictrue" v-if="formValidate.attr.pic">
                    <img v-lazy="formValidate.attr.pic" />
                  </div>
                  <div class="upLoad acea-row row-center-wrapper" v-else>
                    <Icon type="ios-camera-outline" size="26" />
                  </div>
                </div>
              </FormItem>
            </Col>
            <Col span="24" class="asterisk">
              <div class="asteriskInfo on">*</div>
              <FormItem label="结算价：">
                <InputNumber
                  v-model="formValidate.attr.settle_price"
                  :min="0"
                  :max="99999999"
                  v-width="260"
                ></InputNumber>
              </FormItem>
            </Col>
            <Col span="24" class="asterisk">
			  <FormItem label="初始库存：" v-if="$route.params.id" prop="stock">
			  	<div class="stock-input-box">
			  		{{formValidate.attr.stock}}
			  		<span v-show="formValidate.attr.pm == 1">(调整后{{ formValidate.attr.stock + Number(formValidate.attr.inventory) }})</span>
			  		<span v-show="formValidate.attr.pm == 0">(调整后{{ formValidate.attr.stock - Number(formValidate.attr.inventory) }})</span>
			  	</div>
			  </FormItem>
              <FormItem label="库存：" v-else required prop="attr.stock">
                <InputNumber
                  v-model="formValidate.attr.stock"
                  :min="0"
                  :max="99999999"
                  :disabled="openErp"
                  :precision="0"
                  v-width="260"
                ></InputNumber>
              </FormItem>
			  <FormItem label="调整库存：" v-if="$route.params.id">
			  	<Input v-model="formValidate.attr.inventory" type="number" v-width="260" @on-change="handleChange($event)" @on-keypress="handleKeyPress">
			  		<Select v-model="formValidate.attr.pm" slot="prepend" style="width: 70px">
			  			<Option :value="1">入库</Option>
			  			<Option :value="0">出库</Option>
			  		</Select>
			  	</Input>
			  </FormItem>
            </Col>
            <Col span="24">
              <FormItem label="商品条形码：">
                <Input
                  v-model.trim="formValidate.attr.bar_code"
                  v-width="260"
                  placeholder="请输入商品条形码"
                ></Input>
              </FormItem>
            </Col>
            <Col span="24">
              <FormItem label="商品编号：">
                <Input
                  v-model.trim="formValidate.attr.code"
                  v-width="260"
                  placeholder="请输入商品编码"
                ></Input>
              </FormItem>
            </Col>
            <Col span="24">
              <FormItem label="重量（KG）：">
                <InputNumber
                  v-model="formValidate.attr.weight"
                  :min="0"
                  :max="99999999"
                  v-width="260"
                ></InputNumber>
              </FormItem>
            </Col>
            <Col span="24">
              <FormItem label="体积(m³)：">
                <InputNumber
                  v-model="formValidate.attr.volume"
                  :min="0"
                  :max="99999999"
                  v-width="260"
                ></InputNumber>
              </FormItem>
            </Col>
          </div>
        </Row>
        <!-- 商品详情 -->
        <Row v-show="currentTab === '3'" class="mb10">
          <Col span="16">
            <wangeditor
              style="width: 100%"
              :content="contents"
              @editorContent="getEditorContent"
            ></wangeditor>
          </Col>
          <Col span="6" style="width: 33%">
            <div class="ifam">
              <div class="content" v-html="content"></div>
            </div>
          </Col>
        </Row>
        <!-- 其他设置-->
        <Row v-show="currentTab === '4'">
          <Col v-bind="grid3">
            <FormItem label="配送方式：" prop="" required>
              <CheckboxGroup v-model="formValidate.delivery_type">
                <Checkbox label="1">快递</Checkbox>
              </CheckboxGroup>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="运费设置：">
              <RadioGroup v-model="formValidate.freight">
                <Radio :label="1">包邮</Radio>
                <Radio :label="2">固定邮费</Radio>
                <Radio :label="3">运费模板</Radio>
              </RadioGroup>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.freight == 2">
            <FormItem label="" prop="freight">
              <div class="acea-row row-middle">
                <InputNumber
                  :min="0"
                  v-model="formValidate.postage"
                  placeholder="请输入金额"
                  class="perW20 maxW"
                />
                <span class="ml10">元</span>
              </div>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.freight == 3">
            <FormItem label="" prop="">
              <div class="acea-row">
                <Select
                  v-model="formValidate.temp_id"
                  clearable
                  class="perW20 maxW"
                >
                  <Option
                    v-for="(item, index) in templateList"
                    :value="item.id"
                    :key="index"
                    >{{ item.name }}</Option
                  >
                </Select>
                <Button
                  @click="editTemp"
                  class="ml15"
                  v-if="formValidate.temp_id"
                  >查看运费模板</Button
                >
                <Button @click="addTemp" class="ml15" v-else
                  >添加运费模板</Button
                >
              </div>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="已售数量：">
              <InputNumber
                v-width="'50%'"
                :min="0"
                :max="999999"
                v-model="formValidate.ficti"
                placeholder="请输入已售数量"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="是否限购：">
              <i-switch
                v-model="formValidate.is_limit"
                :true-value="1"
                :false-value="0"
                size="large"
                @on-change="limitTap"
              >
                <span slot="open">开启</span>
                <span slot="close">关闭</span>
              </i-switch>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.is_limit">
            <FormItem label="限购类型：">
              <RadioGroup v-model="formValidate.limit_type">
                <Radio :label="1">单次限购</Radio>
                <Radio :label="2">长期限购</Radio>
              </RadioGroup>
              <div class="tips">
                单次限购是限制每次下单最多购买的数量，长期限购是限制一个用户总共可以购买的数量
              </div>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.is_limit">
            <FormItem label="限购数量：">
              <InputNumber
                :min="1"
                v-model="formValidate.limit_num"
                placeholder="请输入限购数量"
                class="perW20 maxW"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="排序：">
              <InputNumber
                :min="0"
                :max="999999"
                v-width="'50%'"
                v-model="formValidate.sort"
                placeholder="请输入排序"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品关键字：" prop="">
              <Input
                v-model="formValidate.keyword"
                placeholder="请输入商品关键字"
                v-width="'50%'"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品简介：" prop="">
              <Input
                v-model="formValidate.store_info"
                type="textarea"
                :rows="3"
                placeholder="请输入商品简介"
                v-width="'50%'"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品口令：">
              <Input
                v-model="formValidate.command_word"
                type="textarea"
                :rows="3"
                placeholder="请输入商品口令"
                v-width="'50%'"
              />
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品推荐图：">
              <div
                class="pictrueBox"
                @click="modalPicTap('dan', 'recommend_image')"
              >
                <div class="pictrue" v-if="formValidate.recommend_image">
                  <img v-lazy="formValidate.recommend_image" />
                  <Input
                    v-model="formValidate.recommend_image"
                    class="input-display"
                  ></Input>
                </div>
                <div class="upLoad acea-row row-center-wrapper" v-else>
                  <Input
                    v-model="formValidate.recommend_image"
                    class="input-display"
                  ></Input>
                  <Icon type="ios-camera-outline" size="26" />
                </div>
              </div>
              <div class="tips">(建议图片比例5:2)</div>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="服务保障：">
              <CheckboxGroup v-model="formValidate.ensure_id" class="checkAlls">
                <Checkbox
                  :label="item.id"
                  v-for="(item, index) in ensureData"
                  :key="item.id"
                  >{{ item.name }}</Checkbox
                >
              </CheckboxGroup>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="商品参数：" prop="">
              <Select
                v-model="formValidate.specs_id"
                clearable
                filterable
                v-width="'50%'"
                placeholder="请输入商品参数"
                @on-change="specsInfo"
              >
                <Option
                  v-for="item in specsData"
                  :value="item.id"
                  :key="item.id"
                  >{{ item.name }}</Option
                >
              </Select>
            </FormItem>
          </Col>
          <Col span="24" v-if="formValidate.specs_id">
            <FormItem label="" props="">
              <Table
                border
                :columns="specsColumns"
                :data="specsList"
                ref="table"
                class="specsList"
                width="700"
              >
                <template slot-scope="{ row, index }" slot="action">
                  <a @click="delSpecs(index)" v-if="index > 0">删除</a>
                </template>
              </Table>
              <Button class="mt20" @click="addSpecs">添加参数</Button>
            </FormItem>
          </Col>
          <Col span="24">
            <FormItem label="自定义留言：">
              <i-switch
                v-model="customBtn"
                @on-change="customMessBtn"
                size="large"
              >
                <span slot="open">开启</span>
                <span slot="close">关闭</span>
              </i-switch>
              <div class="mt10" v-if="customBtn">
                <Select
                  v-model="formValidate.system_form_id"
                  filterable
                  v-width="'50%'"
                  placeholder="请选择"
                  @on-change="changeForm"
                >
                  <Option
                    v-for="item in formList"
                    :value="item.id"
                    :key="item.id"
                    >{{ item.name }}</Option
                  >
                </Select>
              </div>
            </FormItem>
          </Col>
		  <Col span="24">
			<FormItem label="表单信息：" v-if="customBtn">
			  <RadioGroup v-model="formValidate.system_form_type">
			    <Radio :label="1">按照商品填写</Radio>
			    <Radio :label="2">按照订单填写</Radio>
			  </RadioGroup>
			  <div class="tips">按照商品：一个订单买2个商品，需填写2份表单；按照订单：一个订单买两个商品，需填写1份表单</div>
			</FormItem>
		  </Col>
          <Col span="24" v-if="customBtn && formValidate.system_form_id">
            <FormItem label="" props="">
              <Table
                border
                :columns="formColumns"
                :data="formTypeList"
                ref="table"
                class="specsList on"
              >
                <template slot-scope="{ row }" slot="require">
                  <span>{{ row.require ? '必填' : '不必填' }}</span>
                </template>
              </Table>
            </FormItem>
          </Col>
        </Row>
        <Spin size="large" fix v-if="spinShow"></Spin>
      </Form>
      <Modal
        v-model="modalPic"
        width="960px"
        scrollable
        footer-hide
        closable
        title="上传商品图"
        :mask-closable="false"
        :z-index="1"
      >
        <uploadPictures
          :isChoice="isChoice"
          @getPic="getPic"
          @getPicD="getPicD"
          :gridBtn="gridBtn"
          :gridPic="gridPic"
          v-if="modalPic"
        ></uploadPictures>
      </Modal>
    </Card>
    <Card
      :bordered="false"
      dis-hover
      class="fixed-card"
      :style="{ left: `${!menuCollapse ? '200px' : isMobile ? '0' : '80px'}` }"
    >
      <Form>
        <FormItem>
          <Button v-if="currentTab !== '1'" @click="upTab">上一步</Button>
          <Button
            type="primary"
            class="submission"
            v-if="currentTab !== '4'"
            @click="downTab('formValidate')"
            >下一步</Button
          >
          <Button
            type="primary"
            :disabled="openSubimit"
            class="submission"
            @click="handleSubmit('formValidate')"
            v-if="$route.params.id || currentTab === '4'"
            >保存</Button
          >
        </FormItem>
      </Form>
    </Card>
    <freightTemplate
      :template="template"
      v-on:changeTemplate="changeTemplate"
      ref="templates"
    ></freightTemplate>
    <!-- 商品标签 -->
    <Modal
      v-model="storeLabelShow"
      scrollable
      title="选择商品标签"
      :closable="true"
      width="540"
      :footer-hide="true"
      :mask-closable="false"
    >
      <labelList
        ref="storeLabel"
        @activeData="activeStoreData"
        @close="storeLabelClose"
      ></labelList>
    </Modal>
  </div>
</template>

<script>
import { mapState, mapMutations } from 'vuex';
import Setting from '@/setting';
import util from '@/libs/util';
import vuedraggable from 'vuedraggable';
import uploadPictures from '@/components/uploadPictures';
import freightTemplate from '@/components/freightTemplate';
import wangeditor from '@/components/wangEditor/index.vue';
import labelList from '@/components/labelList';
import {
  productInfoApi,
  cascaderList,
  productAddApi,
  generateAttrApi,
  productGetRuleApi,
  productGetTemplateApi,
  productGetTempKeysApi,
  checkActivityApi,
  productCache,
  cacheDelete,
  brandList,
  productCreateApi,
  productAllUnit,
  productUnitCreate,
  uploadType,
  productAllEnsure,
  productLabelAdd,
  productAllSpecs,
  allSystemForm,
  systemFormInfo,
  ruleAddApi,
} from '@/api/product';
import { erpConfig } from '@/api/erp';
import { uploadByPieces } from '@/utils/upload'; //引入uploadByPieces方法
import { arraysEqual } from '@/utils';
const GoodsTableHead = [
  {
    title: '图片',
    slot: 'pic',
    align: 'center',
    minWidth: '80',
  },
  {
    title: '结算价',
    slot: 'settle_price',
    align: 'center',
    minWidth: '120',
  },
  {
    title: '库存',
    slot: 'stock',
    align: 'center',
    minWidth: '150',
  },
  {
    title: '商品编号',
    slot: 'code',
    align: 'center',
    minWidth: '120',
  },
  {
    title: '商品条形码',
    slot: 'bar_code',
    align: 'center',
    minWidth: '120',
  },
  {
    title: '重量（KG）',
    slot: 'weight',
    align: 'center',
    minWidth: '100',
  },
  {
    title: '体积(m³)',
    slot: 'volume',
    align: 'center',
    minWidth: '100',
  },
  {
    title: '默认选中规格',
    slot: 'selected_spec',
    fixed: 'right',
    align: 'center',
    minWidth: '100',
  },
  {
    title: '操作',
    slot: 'action',
    fixed: 'right',
    align: 'center',
    minWidth: '120',
  },
];
export default {
  name: 'product_productAdd',
  components: {
    uploadPictures,
    freightTemplate,
    labelList,
    wangeditor,
    draggable: vuedraggable,
  },
  data() {
    return {
      roterPre: Setting.roterPre,
      formTypeList: [],
      formColumns: [
        {
          title: '表单标题',
          key: 'title',
          minWidth: 100,
        },
        {
          title: '表单类型',
          key: 'name',
          minWidth: 100,
        },
        {
          title: '是否必填',
          slot: 'require',
          minWidth: 100,
        },
      ],
      specsList: [],
      specsColumns: [
        {
          title: '参数名称',
          key: 'name',
          align: 'center',
          width: 150,
          render: (h, params) => {
            return h('div', [
              h('Input', {
                props: {
                  value: params.row.name,
                  placeholder: '请输入参数名称',
                },
                on: {
                  'on-change': (e) => {
                    params.row.name = e.target.value;
                    this.specsList[params.index].name = e.target.value;
                  },
                },
              }),
            ]);
          },
        },
        {
          title: '参数值',
          key: 'value',
          align: 'center',
          width: 300,
          render: (h, params) => {
            return h('div', [
              h('Input', {
                props: {
                  value: params.row.value,
                  placeholder: '请输入参数值',
                },
                on: {
                  'on-change': (e) => {
                    params.row.value = e.target.value;
                    this.specsList[params.index].value = e.target.value;
                  },
                },
              }),
            ]);
          },
        },
        {
          title: '排序',
          key: 'sort',
          align: 'center',
          width: 100,
          render: (h, params) => {
            return h('div', [
              h('InputNumber', {
                props: {
                  value: parseInt(params.row.sort) || 0,
                  placeholder: '排序',
                  precision: 0,
                },
                on: {
                  'on-change': (e) => {
                    params.row.sort = e;
                    this.specsList[params.index].sort = e;
                  },
                },
              }),
            ]);
          },
        },
        {
          title: '操作',
          slot: 'action',
          align: 'center',
          minWidth: 120,
        },
      ],
      headTab: [
        { title: '基础信息', name: '1' },
        { title: '规格库存', name: '2' },
        { title: '商品详情', name: '3' },
        { title: '其他设置', name: '4' },
      ],
      customBtn: false, //自定义留言开关
      content: '',
      contents: '',
      seletVideo: 0,
      fileUrl: Setting.apiBaseURL + '/file/upload',
      fileUrl2: Setting.apiBaseURL + '/file/video_upload',
      upload_type: '', //视频上传类型 1 本地上传 2 3 4 OSS上传
      uploadData: {}, // 上传参数
      header: {},
      storeDataLabel: [],
      storeLabelShow: false,
      props: { emitPath: false, multiple: true, checkStrictly: true },
      type: 0,
      off_show: 0,
      spinShow: false,
      openSubimit: false,
      grid3: {
        xl: 18,
        lg: 18,
        md: 20,
        sm: 24,
        xs: 24,
      },
      // 商品属性批量修改数据
      oneFormBatch: [
        {
          detail: {},
          pic: '', //图片
          settle_price: null, //结算价
          stock: null, //库存
          bar_code: '', //商品条形码
          code: '', //商品编码
          weight: null, //重量（KG）
          volume: null, //体积
		  pm: 1,
		  inventory: 0
        },
      ],
      // 规格数据
      formDynamic: {
        attrsName: '',
        attrsVal: '',
      },
      gridPic: {
        xl: 6,
        lg: 8,
        md: 12,
        sm: 12,
        xs: 12,
      },
      gridBtn: {
        xl: 4,
        lg: 8,
        md: 8,
        sm: 8,
        xs: 8,
      },
      formValidate: {
        id: 0,
        store_name: '', //商品名称
        cate_id: [], //商品分类
        unit_name: '', //单位
        store_label_id: [], //商品标签
        code: '', //商品编码
        slider_image: [], //商品轮播图
        video_open: false, //添加视频开关
        video_link: '', //视频链接
        is_show: 1, //上架时间类型 1：立即上架 2：定时上架 0：放入仓库
        auto_on_time: '', //定时上架时间
        auto_off_time: '', //定时下架时间
        spec_type: 0, //商品规格 0：单规格 1：多规格
        description: '', //商品详情
        delivery_type: ['1'], //配送方式 1：快递
        freight: 1, //运费设置 1：包邮 2：固定邮费 3：运费模板
        postage: 0, //固定邮费金额
        temp_id: '', //运费模板ID
        ficti: 0, //已售数量
        is_limit: 0, //限购开关
        limit_type: 1, //限购类型 1：单次限购 2：长期限购
        limit_num: 1, //限购数量
        sort: 0, //排序
        keyword: '', //商品关键字
        store_info: '', //商品简介
        command_word: '', //商品口令
        recommend_image: '', //商品推荐图
        ensure_id: [], //服务保障
        specs_id: 0, //商品参数
        system_form_id: 0, //自定义留言ID
		system_form_type:1, //自定义表单类型；
        // 单规格设置
        attr: {
          pic: '', //图片
          settle_price: 0, //结算价
          stock: 0, //库存
          bar_code: '', //商品条形码
          code: '', //商品编码
          weight: 0, //重量（KG）
          volume: 0, //体积
        },
        items: [], //商品规格
        attrs: [], //商品属性
      },
      ruleList: [], //商品规格模板
      templateList: [],
      manyFormValidate: [],
      images: [],
      currentTab: '1',
      isChoice: '',
      modalPic: false,
      template: false,
      treeSelect: [],
      ensureData: [],
      specsData: [],
      picTit: '',
      tableIndex: 0,
      ruleValidate: {
        store_name: [
          { required: true, message: '请输入商品名称', trigger: 'blur' },
        ],
        cate_id: [
          {
            required: true,
            message: '请选择商品分类',
            trigger: 'change',
            type: 'array',
          },
        ],
        keyword: [
          { required: true, message: '请输入商品关键字', trigger: 'blur' },
        ],
        unit_name: [
          {
            required: true,
            message: '请输入单位',
            trigger: 'change',
          },
        ],
        store_info: [
          { required: true, message: '请输入商品简介', trigger: 'blur' },
        ],
        slider_image: [
          {
            required: true,
            message: '请上传商品轮播图',
            type: 'array',
            trigger: 'change',
          },
        ],
        spec_type: [
          { required: true, message: '请选择商品规格', trigger: 'change' },
        ],
        selectRule: [
          { required: true, message: '请选择商品规格属性', trigger: 'change' },
        ],
      },
      upload: {
        videoIng: false, // 是否显示进度条；
      },
      videoIng: false, // 是否显示进度条；
      progress: 0, // 进度条默认0
      videoLink: '',
      attrs: [],
      brandData: [],
      unitNameList: [],
      activeAtter: [],
      openErp: false,
      formList: [],
      formData: {
        header: [],
      },
      canSel: true, // 规格图片添加判断
    };
  },
  computed: {
    ...mapState('admin/layout', ['isMobile', 'menuCollapse']),
    labelWidth() {
      return this.isMobile ? undefined : 120;
    },
    labelPosition() {
      return this.isMobile ? 'top' : 'right';
    },
    labelBottom() {
      return this.isMobile ? undefined : 15;
    },
    startPickOptions() {
      const that = this;
      return {
        disabledDate(time) {
          if (that.formValidate.auto_off_time) {
            return (
              time.getTime() >
              new Date(that.formValidate.auto_off_time).getTime() - 86400000
            );
          }
          return '';
        },
      };
    },
    endPickOptions() {
      const that = this;
      return {
        disabledDate(time) {
          if (that.formValidate.is_show == '1') {
            return time.getTime() < Date.now();
          }
          if (that.formValidate.auto_on_time) {
            return (
              time.getTime() <
              new Date(that.formValidate.auto_on_time).getTime() + 86400000
            );
          }
          return '';
        },
      };
    },
  },
  created() {
    this.setCopyrightShow({ value: false });
    this.getToken();
    this.getErpConfig();
    this.productGetRule();
    this.goodsCategory();
    this.getList();
    this.getBrandList();
    this.getAllUnit();
    this.uploadType();
    this.getProductAllEnsure();
    this.getProductAllSpecs();
    this.getAllSystemForm();
    if (
      (this.$route.params.id !== '0' && this.$route.params.id) ||
      this.$route.query.copy
    ) {
      this.getInfo();
    }
    if (this.$route.query.type) {
      this.type = this.$route.query.type;
    } else {
      this.type = 0;
    }
  },
  destroyed() {
    this.setCopyrightShow({ value: true });
  },
  methods: {
    ...mapMutations('admin/layout', ['setCopyrightShow']),
    changeForm(e) {
      this.getSystemFormInfo(e, { type: 1 });
    },
    getSystemFormInfo(e, data) {
      systemFormInfo(e, data)
        .then((res) => {
          this.formTypeList = res.data.info;
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    getAllSystemForm() {
      allSystemForm()
        .then((res) => {
          this.formList = res.data;
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    limitTap(e) {
      if (e) {
        this.formValidate.limit_type =
          this.formValidate.is_limit && !this.formValidate.limit_type ? 1 : 0;
        this.formValidate.limit_num =
          this.formValidate.is_limit && this.formValidate.limit_num == 0
            ? 1
            : 0;
      } else {
        this.formValidate.limit_type = 0;
        this.formValidate.limit_num = 0;
      }
    },
    //erp配置
    getErpConfig() {
      erpConfig()
        .then((res) => {
          this.openErp = res.data.open_erp;
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    delSpecs(index) {
      this.specsList.splice(index, 1);
    },
    // 添加参数
    addSpecs() {
      let obj = { name: '', value: '', sort: 0 };
      this.specsList.push(obj);
    },
    specsInfo(e) {
      this.specsData.forEach((item) => {
        if (item.id == e) {
          this.specsList = item.specs;
        }
      });
    },
    getProductAllSpecs() {
      productAllSpecs()
        .then((res) => {
          this.specsData = res.data;
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    getProductAllEnsure() {
      productAllEnsure()
        .then((res) => {
          this.ensureData = res.data;
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    customMessBtn(e) {
      if (!e) {
        this.formValidate.system_form_id = 0;
      }
    },
    //定时上架
    onchangeShow(e) {
      this.formValidate.auto_on_time = e;
    },
    //定时下架
    onchangeOff(e) {
      this.formValidate.auto_off_time = e;
    },
    doCombination(arr) {
      var count = arr.length - 1; //数组长度(从0开始)
      var tmp = [];
      var totalArr = []; // 总数组

      return doCombinationCallback(arr, 0); //从第一个开始
      //js 没有静态数据，为了避免和外部数据混淆，需要使用闭包的形式
      function doCombinationCallback(arr, curr_index) {
        for (let val of arr[curr_index]) {
          tmp[curr_index] = val; //以curr_index为索引，加入数组
          //当前循环下标小于数组总长度，则需要继续调用方法
          if (curr_index < count) {
            doCombinationCallback(arr, curr_index + 1); //继续调用
          } else {
            totalArr.push(tmp.join(',')); //(直接给push进去，push进去的不是值，而是值的地址)
          }

          //js  对象都是 地址引用(引用关系)，每次都需要重新初始化，否则 totalArr的数据都会是最后一次的 tmp 数据；
          let oldTmp = tmp;
          tmp = [];
          for (let index of oldTmp) {
            tmp.push(index);
          }
        }
        return totalArr;
      }
    },
    goodsOn(e) {
      if (e == 0 || e == 1) {
        this.formValidate.auto_on_time = '';
      }
    },
    goodsOff(e) {
      if (!e) {
        this.formValidate.auto_off_time = '';
      }
    },
    getAllUnit() {
      productAllUnit()
        .then((res) => {
          this.unitNameList = res.data;
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    // 新增标签
    addStoreLabel() {
      this.$modalForm(productLabelAdd()).then(() => {});
    },
    closeStoreLabel(label) {
      let index = this.storeDataLabel.indexOf(
        this.storeDataLabel.filter((d) => d.id == label.id)[0]
      );
      this.storeDataLabel.splice(index, 1);
    },
    activeStoreData(storeDataLabel) {
      this.storeLabelShow = false;
      this.storeDataLabel = storeDataLabel;
    },
    openStoreLabel() {
      this.storeLabelShow = true;
      this.$refs.storeLabel.userLabel(
        JSON.parse(JSON.stringify(this.storeDataLabel))
      );
    },
    // 标签弹窗关闭
    storeLabelClose() {
      this.storeLabelShow = false;
    },
    // 品牌列表
    getBrandList() {
      brandList()
        .then((res) => {
          //initBran()函数作用iview中规定value必须是字符串，后台返回成了数字，用于处理这个，给了个递归；
          this.initBran(res.data);
          this.brandData = res.data;
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    initBran(data) {
      data.map((item) => {
        item.value = item.value.toString();
        if (item.children && item.children.length) {
          this.initBran(item.children);
        }
      });
    },
    videoSaveToUrl(file) {
      let imgTypeArr = ['video/mp4'];
      let imgType = imgTypeArr.indexOf(file.type) !== -1;
      if (!imgType) {
        return this.$Message.warning({
          content: '文件  ' + file.name + '  格式不正确, 请选择格式正确的视频',
          duration: 5,
        });
      }
      uploadByPieces({
        randoms: '', // 随机数，这里作为给后端处理分片的标识 根据项目看情况 是否要加
        file: file, // 视频实体
        pieceSize: 3, // 分片大小
        success: (data) => {
          this.formValidate.video_link = data.file_path;
          this.progress = 100;
        },
        error: (e) => {
          this.$Message.error(e.msg);
        },
        uploading: (chunk, allChunk) => {
          this.videoIng = true;
          let st = Math.floor((chunk / allChunk) * 100);
          this.progress = st;
        },
      });
      return false;
    },
    // 上传头部token
    getToken() {
      this.header['Authori-zation'] = 'Bearer ' + util.cookies.get('token');
    },
    //获取视频上传类型
    uploadType() {
      uploadType().then((res) => {
        this.upload_type = res.data.upload_type;
      });
    },
    getEditorContent(data) {
      this.content = data;
    },
    infoData(data) {
      Object.keys(this.formValidate).forEach((key) => {
        if (data.hasOwnProperty(key)) {
          const formItem = data[key];
          if (key === 'delivery_type') {
            this.formValidate[key] = formItem.filter((item) => item === '1');
          } else {
            this.formValidate[key] = formItem;
          }
        }
      });
      // 商品规格
      this.attrs = data.items || [];
      // 定时下架
      this.off_show = data.auto_off_time ? 1 : 0;
      this.formValidate.brand_id = data.brand_id.map(String);
      this.formValidate.is_limit = this.formValidate.is_limit ? 1 : 0;
      this.formTypeList = data.custom_form_info;
      this.contents = data.description;
      this.storeDataLabel = data.store_label_id;
      this.specsList = data.specs;
      if (this.formValidate.system_form_id) {
        this.customBtn = true;
      }
      // 多规格
      if (data.spec_type) {
        // 生成规格表头
        this.generateHeader(this.attrs);
		data.attrs.map(item=>{
			if(this.$route.params.id){
			  this.$set(item, "inventory", 0);
			  this.$set(item, "pm", 1);
			}
		})
        this.manyFormValidate = [...this.oneFormBatch, ...data.attrs];
      }
	  if(this.$route.params.id) {
	    this.$set(this.formValidate.attr, "inventory", 0);
	    this.$set(this.formValidate.attr, "pm", 1);
	  }
    },
    // 添加运费模板
    addTemp() {
      this.$refs.templates.isTemplate = true;
    },
    //查看、编辑运费模板
    editTemp() {
      this.$refs.templates.isTemplate = true;
      this.$refs.templates.editFrom(this.formValidate.temp_id);
    },
    // 删除视频；
    delVideo() {
      let that = this;
      that.$set(that.formValidate, 'video_link', '');
      that.$set(that, 'progress', 0);
      that.videoIng = false;
      that.upload.videoIng = false;
    },
    zh_uploadFile() {
      if (this.seletVideo == 1) {
        if (this.videoLink && this.$getFileType(this.videoLink) == 'video') {
          this.formValidate.video_link = this.videoLink;
        } else {
          return this.$Message.error('请输入正确的视频链接');
        }
      } else {
        this.$refs.refid.click();
      }
    },
    zh_uploadFile_change(evfile) {
      let that = this;
      let suffix = evfile.target.files[0].name.substr(
        evfile.target.files[0].name.indexOf('.')
      );
      if (suffix.indexOf('.mp4') === -1) {
        return that.$Message.error('只能上传MP4文件');
      }
      let types = {
        key: evfile.target.files[0].name,
        contentType: evfile.target.files[0].type,
      };
      productGetTempKeysApi(types)
        .then((res) => {
          that.$videoCloud
            .videoUpload({
              type: res.data.type,
              evfile: evfile,
              res: res,
              uploading(status, progress) {
                that.upload.videoIng = status;
                if (res.status == 200) {
                  that.progress = 100;
                }
              },
            })
            .then((res) => {
              that.formValidate.video_link = res.url;
              that.$Message.success('视频上传成功');
              that.upload.videoIng = false;
            })
            .catch((res) => {
              that.$Message.error(res);
            });
        })
        .catch((res) => {
          that.$Message.error(res.msg);
        });
    },
    // 上一页；
    upTab() {
      // if (this.currentTab == 3 && this.formValidate.product_type != 0) {
      //   this.currentTab = (Number(this.currentTab) - 2).toString();
      // } else {
      //   this.currentTab = (Number(this.currentTab) - 1).toString();
      // }
      const index = this.headTab.findIndex((tab) => {
        return this.currentTab == tab.name;
      });
      this.currentTab = this.headTab[index - 1].name;
    },
    // 下一页；
    downTab(name) {
      this.$refs[name].validate((valid) => {
        if (valid) {
          if (
            this.formValidate.is_show == 2 &&
            !this.formValidate.auto_on_time
          ) {
            return this.$Message.warning('请填写定时上架时间');
          }
          if (this.off_show == 1 && !this.formValidate.auto_off_time) {
            return this.$Message.warning('请填写定时下架时间');
          }
          // if (this.currentTab == 3 && this.formValidate.product_type != 0) {
          //   this.currentTab = (Number(this.currentTab) + 2).toString();
          // } else {
          //   this.currentTab = (Number(this.currentTab) + 1).toString();
          // }
          const index = this.headTab.findIndex((tab) => {
            return this.currentTab == tab.name;
          });
          this.currentTab = this.headTab[index + 1].name;
        } else {
          this.$Message.warning('请完善数据');
        }
      });
    },
    // 批量设置图片
    setAllPic() {
      this.modalPicTap('dan', 'oneFormBatch');
    },
    // 设置某个商品属性图片
    setAttrPic(index) {
      this.modalPicTap('dan', 'manyFormValidate', index);
    },
    batchDel() {
      this.oneFormBatch = [
        {
          detail: {},
          pic: '',
          settle_price: null,
          stock: null,
          bar_code: '',
          code: '',
          weight: null,
          volume: null,
        },
      ];
    },
    // 选择商品规格模版
    confirm(id) {
      const { rule_value } = this.ruleList.find((item) => item.id === id) || {};
      const attrs = rule_value.map((item) => ({
        ...item,
        add_pic: 0,
      }));
      this.attrs = attrs;
      this.canSel = true;
      this.generateAttr(this.attrs);
    },
    // 获取商品规格模板
    productGetRule() {
      productGetRuleApi().then((res) => {
        this.ruleList = res.data;
      });
    },
    // 切换默认选中规格
    changeDefaultSelect(index) {
      // 一个开启 其他关闭
      this.manyFormValidate.map((item, i) => {
        if (i !== index) {
          item.is_default_select = 0;
        }
      });
    },
    // 改变是否显示
    changeDefaultShow(index) {
      // 如果默认选中开启 则不可隐藏
      if (this.manyFormValidate[index].is_default_select === 1) {
        this.manyFormValidate[index].is_show = 1;
        this.$message.error('默认规格不可隐藏');
      }
    },
    // 获取运费模板；
    getList() {
      productGetTemplateApi().then((res) => {
        this.templateList = res.data;
      });
    },
    // 删除表格中 对应属性
    delAttrTable(val) {
      for (let i = 0; i < this.manyFormValidate.length; i++) {
        let item = this.manyFormValidate[i];
        if (
          Object.values(item.detail) &&
          Object.values(item.detail).includes(val)
        ) {
          this.manyFormValidate.splice(i, 1);
          i--;
        }
      }
    },
    isSubset(arr1, arr2) {
      // 将数组转换为 Set，以便进行高效的包含检查
      const set1 = new Set(arr1);
      const set2 = new Set(arr2);

      // 检查 set2 中的每个元素是否都在 set1 中
      for (let elem of set2) {
        if (!set1.has(elem)) {
          return false;
        }
      }
      return true;
    },
    // 批量添加
    batchAdd() {
      let arr = [];
      for (let val of this.attrs) {
        if (this.oneFormBatch[0][val.value]) {
          arr.push(this.oneFormBatch[0][val.value]);
        }
      }
      for (let val of this.manyFormValidate) {
        if (arr.length) {
          if (this.isSubset(val.attr_arr, arr)) {
            if (this.oneFormBatch[0].pic) {
              this.$set(val, 'pic', this.oneFormBatch[0].pic);
            }
            // this.$set(val, 'price', this.oneFormBatch[0].price);
            // if (this.oneFormBatch[0].price !== null) {
            // }
            // if (this.oneFormBatch[0].cost !== null) {
            //   this.$set(val, 'cost', this.oneFormBatch[0].cost);
            // }
            // if (this.oneFormBatch[0].ot_price !== null) {
            //   this.$set(val, 'ot_price', this.oneFormBatch[0].ot_price);
            // }
            if (this.oneFormBatch[0].stock !== null) {
              this.$set(val, 'stock', this.oneFormBatch[0].stock);
            }
			if (this.oneFormBatch[0].inventory !== null) {
			  this.$set(val, 'inventory', this.oneFormBatch[0].inventory);
			}
			if (this.oneFormBatch[0].pm !== null) {
			  this.$set(val, 'pm', this.oneFormBatch[0].pm);
			}
            if (this.oneFormBatch[0].weight !== null) {
              this.$set(val, 'weight', this.oneFormBatch[0].weight);
            }
            if (this.oneFormBatch[0].volume !== null) {
              this.$set(val, 'volume', this.oneFormBatch[0].volume);
            }
            if (this.oneFormBatch[0].settle_price !== null) {
              this.$set(val, 'settle_price', this.oneFormBatch[0].settle_price);
            }
            this.$set(val, 'bar_code', this.oneFormBatch[0].bar_code);
            this.$set(val, 'code', this.oneFormBatch[0].code);
          }
        } else {
          if (this.oneFormBatch[0].pic) {
            this.$set(val, 'pic', this.oneFormBatch[0].pic);
          }
          // if (this.oneFormBatch[0].price !== null) {
          //   this.$set(val, 'price', this.oneFormBatch[0].price);
          // }
          // if (this.oneFormBatch[0].cost !== null) {
          //   this.$set(val, 'cost', this.oneFormBatch[0].cost);
          // }
          // if (this.oneFormBatch[0].ot_price !== null) {
          //   this.$set(val, 'ot_price', this.oneFormBatch[0].ot_price);
          // }
          if (this.oneFormBatch[0].stock !== null) {
            this.$set(val, 'stock', this.oneFormBatch[0].stock);
          }
		  if (this.oneFormBatch[0].inventory !== null) {
		    this.$set(val, 'inventory', this.oneFormBatch[0].inventory);
		  }
		  if (this.oneFormBatch[0].pm !== null) {
		    this.$set(val, 'pm', this.oneFormBatch[0].pm);
		  }
          if (this.oneFormBatch[0].weight !== null) {
            this.$set(val, 'weight', this.oneFormBatch[0].weight);
          }
          if (this.oneFormBatch[0].volume !== null) {
            this.$set(val, 'volume', this.oneFormBatch[0].volume);
          }
          if (this.oneFormBatch[0].settle_price !== null) {
            this.$set(val, 'settle_price', this.oneFormBatch[0].settle_price);
          }
          this.$set(val, 'bar_code', this.oneFormBatch[0].bar_code);
          this.$set(val, 'code', this.oneFormBatch[0].code);
        }
      }
    },
    // 删除规格
    handleRemoveRole(index) {
      this.attrs.splice(index, 1);
      this.manyFormValidate.splice(index, 1);
      if (!this.attrs.length) {
        this.formData.header = [];
        this.manyFormValidate = [];
      } else {
        this.generateAttr(this.attrs);
      }
    },
    // 商品分类；
    goodsCategory() {
      cascaderList(1)
        .then((res) => {
          this.treeSelect = res.data;
        })
        .catch((res) => {
          this.$Message.error(res.msg);
        });
    },
    //视视上传类型
    changeVideo(e) {
      this.formValidate.video_link = '';
      this.videoLink = '';
    },
    // 改变规格
    changeSpec() {
      // this.formValidate.is_sub = [];
      // let id = this.$route.params.id;
      // if (id) {
      //     checkActivityApi(id)
      //         .then((res) => {})
      //         .catch((res) => {
      //             this.formValidate.spec_type = this.spec_type;
      //             this.$Message.error(res.msg);
      //         });
      // }
    },
    // 详情
    getInfo() {
      this.spinShow = true;
      productInfoApi(this.$route.params.id || this.$route.query.copy)
        .then((res) => {
          this.infoData(res.data.productInfo);
          this.spinShow = false;
        })
        .catch((res) => {
          this.spinShow = false;
          this.$Message.error(res.msg);
        });
    },
    // tab切换
    onhangeTab(name) {
      this.currentTab = name;
    },
    handleRemove(i) {
      this.formValidate.slider_image.splice(i, 1);
    },
    // 点击商品图
    modalPicTap(tit, picTit, index) {
      this.modalPic = true;
      this.isChoice = tit === 'dan' ? '单选' : '多选';
      this.picTit = picTit;
      this.tableIndex = index;
    },
    // 获取单张图片信息
    getPic(pc) {
      switch (this.picTit) {
        // 单规格图片
        case 'danTable':
          this.formValidate.attr.pic = pc.att_dir;
          break;
        // 商品推荐图
        case 'recommend_image':
          this.formValidate.recommend_image = pc.att_dir;
          break;
        // 批量设置图片
        case 'oneFormBatch':
          this.oneFormBatch[0].pic = pc.att_dir;
          break;
        case 'manyFormValidate':
          this.manyFormValidate[this.tableIndex].pic = pc.att_dir;
          break;
        case 'attrs':
          this.attrs[this.tableIndex[0]].detail[this.tableIndex[1]].pic =
            pc.att_dir;
          this.changeSpecImg(
            [this.attrs[this.tableIndex[0]].detail[this.tableIndex[1]].value],
            pc.att_dir
          );
          break;
      }
      this.modalPic = false;
    },
    // 获取多张图信息
    getPicD(pc) {
      this.images = pc;
      this.images.map((item) => {
        this.formValidate.slider_image.push(item.att_dir);
        this.formValidate.slider_image = this.formValidate.slider_image.splice(
          0,
          10
        );
      });
      this.modalPic = false;
    },
    // 提交
    handleSubmit(name) {
      this.$refs[name].validate((valid) => {
        if (valid) {
          if (!this.formValidate.store_name.trim()) {
            return this.$Message.warning('基础信息-商品名称不能为空');
          }
          if (
            this.formValidate.is_show == 2 &&
            !this.formValidate.auto_on_time
          ) {
            return this.$Message.warning('基础信息-定时上架时间不能为空');
          }
          if (this.off_show == 1 && !this.formValidate.auto_off_time) {
            return this.$Message.warning('基础信息-定时下架时间不能为空');
          }
          if (
            this.formValidate.freight == 2 &&
            this.formValidate.product_type == 0 &&
            this.formValidate.postage <= 0
          ) {
            return this.$Message.warning('物流设置-固定邮费不能为0');
          }
          if (
            this.formValidate.freight == 3 &&
            this.formValidate.product_type == 0 &&
            !this.formValidate.temp_id
          ) {
            return this.$Message.warning('物流设置-运费模板不能为空');
          }
          if (this.currentTab == 4 && !this.formValidate.delivery_type.length) {
            return this.$Message.warning('请选择配送方式');
          }
          if (this.customBtn && this.formValidate.system_form_id == 0) {
            return this.$Message.warning('其他设置-请选择自定义表单模板');
          }
          this.formValidate.type = this.type;
          if (this.formValidate.spec_type === 0) {
            // this.formValidate.header = [];
            this.formValidate.items = [];
          } else {
            this.formValidate.items = this.attrs;
            this.formValidate.attrs = this.manyFormValidate.slice(1);
          }
          if (
            this.formValidate.spec_type === 1 &&
            this.manyFormValidate.length === 0
          ) {
            return this.$Message.warning('规格库存-请点击生成多规格');
          }
          let item = this.formValidate.attrs;
          for (let i = 0; i < this.specsList.length; i++) {
            let data = this.specsList[i];
            if (!data.name.trim()) {
              return this.$Message.error('请输入参数名称');
            }
            if (!data.value.trim()) {
              return this.$Message.error('请输入参数值');
            }
          }
          this.openSubimit = false;
          this.formValidate.description = this.formatRichText(this.content);
          // 商品标签
          let storeActiveIds = [];
          this.storeDataLabel.forEach((item) => {
            storeActiveIds.push(item.id);
          });
          this.formValidate.store_label_id = storeActiveIds;
          // 商品参数
          this.formValidate.specs = this.specsList;
          if (this.$route.query.copy) {
            this.formValidate.id = 0;
            this.formValidate.soure_link = '';
          }
          productAddApi(this.formValidate)
            .then(async (res) => {
              this.openSubimit = true;
              this.$Message.success(res.msg);
              if (this.$route.params.id === '0') {
                cacheDelete().catch((err) => {
                  this.$Message.error(err.msg);
                });
              }
              setTimeout(() => {
                this.$router.push({
                  path: `${this.roterPre}/product/index`,
                });
              }, 500);
            })
            .catch((res) => {
              this.openSubimit = false;
              this.$Message.error(res.msg);
            });
        } else {
          if (!this.formValidate.store_name) {
            return this.$Message.warning('基础信息-商品名称不能为空');
          } else if (!this.formValidate.cate_id.length) {
            return this.$Message.warning('基础信息-商品分类不能为空');
          } else if (!this.formValidate.unit_name) {
            return this.$Message.warning('基础信息-商品单位不能为空');
          } else if (!this.formValidate.slider_image.length) {
            return this.$Message.warning('基础信息-商品轮播图不能为空');
          }
        }
      });
    },
    changeTemplate(msg) {
      this.template = msg;
    },
    // 表单验证
    validate(prop, status, error) {
      if (status === false) {
        this.$Message.warning(error);
      }
    },
    // 移动
    handleDragStart(e, item) {
      this.dragging = item;
    },
    handleDragEnd(e, item) {
      this.dragging = null;
    },
    handleDragOver(e) {
      e.dataTransfer.dropEffect = 'move';
    },
    handleDragEnter(e, item) {
      e.dataTransfer.effectAllowed = 'move';
      if (item === this.dragging) {
        return;
      }
      const newItems = [...this.formValidate.slider_image];
      const src = newItems.indexOf(this.dragging);
      const dst = newItems.indexOf(item);
      newItems.splice(dst, 0, ...newItems.splice(src, 1));
      this.formValidate.slider_image = newItems;
    },
    formatRichText(html) {
      let newContent = html.replace(/<img[^>]*>/gi, function (match, capture) {
        match = match
          .replace(/style="[^"]+"/gi, '')
          .replace(/style='[^']+'/gi, '');
        match = match
          .replace(/width="[^"]+"/gi, '')
          .replace(/width='[^']+'/gi, '');
        match = match
          .replace(/height="[^"]+"/gi, '')
          .replace(/height='[^']+'/gi, '');
        return match;
      });
      newContent = newContent.replace(
        /style="[^"]+"/gi,
        function (match, capture) {
          match = match
            .replace(/width:[^;]+;/gi, 'max-width:100%;')
            .replace(/width:[^;]+;/gi, 'max-width:100%;');
          return match;
        }
      );
      // newContent = newContent.replace(/<br[^>]*\/>/gi, "");
      newContent = newContent.replace(
        /\<img/gi,
        '<img style="max-width:100%;height:auto;display:block;margin-top:0;margin-bottom:0;"'
      );
      return newContent;
    },
    // 商品规格拖拽排序后
    onMoveSpec() {
      this.generateAttr(this.attrs);
    },
    changeCurrentIndex(i) {
      this.currentIndex = i;
    },
    // 商品规格名称改变
    attrChangeValue(i, val) {
      if (val.trim().length && this.attrs[i].detail.length) {
        this.generateHeader(this.attrs);
        if (this.manyFormValidate.length) {
          this.manyFormValidate.map((item, i) => {
            if (i > 0) {
              if (Object.keys(item.detail).includes(this.changeAttrValue)) {
                item.detail[val] = item.detail[this.changeAttrValue];
                item[val] = item[this.changeAttrValue];
                delete item.detail[this.changeAttrValue];
                delete item[this.changeAttrValue];
              }
            }
          });
          this.changeAttrValue = val;
        }
      } else {
        this.generateAttr(this.attrs);
      }
    },
    // 商品规格图片添加开关
    addPic(e, i) {
      if (e) {
        this.attrs.map((item, ii) => {
          if (ii !== i) {
            this.$set(item, 'add_pic', 0);
          }
        });
        this.canSel = false;
      } else {
        this.canSel = true;
      }
    },
    handleRemove2(item, index, val) {
      item.splice(index, 1);
      this.delAttrTable(val);
    },
    attrDetailChangeValue(val, i) {
      if (this.manyFormValidate.length) {
        let key = this.attrs[i].value;
        this.manyFormValidate.map((item, i) => {
          if (i > 0) {
            if (
              Object.keys(item.detail).includes(key) &&
              item.detail[key] === this.changeAttrValue
            ) {
              item.detail[key] = val;
            }
          }
        });
        this.changeAttrValue = val;
      } else {
        this.generateAttr(this.attrs, 1);
      }
    },
    handleFocus(val) {
      this.changeAttrValue = val;
    },
    handleBlur() {
      this.changeAttrValue = '';
    },
    handleSelImg(index, indexn) {
      this.modalPicTap('dan', 'attrs', [index, indexn]);
    },
    changeSpecImg(arr, img) {
      this.$Modal.confirm({
        title: '提示',
        content: '可以同步修改商品属性中该规格图片，确定使用吗？',
        onOk: () => {
          for (let val of this.manyFormValidate) {
            if (this.isSubset(Object.values(val.detail), arr)) {
              this.$set(val, 'pic', img);
            }
          }
        },
      });
    },
    handleRemoveImg(item) {
      item.pic = '';
    },
    handleShowPop(index) {
      this.$refs['inputRef_' + index][0].focus();
    },
    createAttr(num, idx) {
      if (num) {
        var isExist = this.attrs[idx].detail.some((item) => item.value === num);
        if (isExist) {
          this.$Message.error('规格值已存在');
          return;
        }
        var hash = {};
        this.attrs[idx].detail.push({ value: num, pic: '' });
        if (this.manyFormValidate.length) {
          this.addOneAttr(this.attrs[idx].value, num);
        } else {
          this.generateAttr(this.attrs);
        }
        this.$refs['popoverRef_' + idx][0].doClose(); //关闭的
        //清除刚才输入的内容
        this.formDynamic.attrsName = '';
        this.formDynamic.attrsVal = '';
        setTimeout(() => {
          if (this.$refs['popoverRef_' + idx]) {
            //重点是以下两句
            this.$refs['popoverRef_' + idx][0].doShow(); //打开的
            //重点是以上两句
          }
        }, 20);
      } else {
        // this.$Message.warning('请添加属性');
        this.$refs['popoverRef_' + idx][0].doClose(); //关闭的
      }
    },
    // 新增规格
    handleAddRole() {
      let data = {
        value: this.formDynamic.attrsName,
        add_pic: 0,
        detail: [],
      };
      this.attrs.push(data);
    },
    // 新增一条属性
    addOneAttr() {
      this.generateAttr(this.attrs);
    },
    handleSaveAsTemplate() {
      let that = this;
      that.$Modal.confirm({
        title: '另存为模板',
        render(h) {
          return h('div', [
            h('Input', {
              props: {
                placeholder: '请输入模板名称',
                value: '',
              },
              style: {
                marginTop: '20px',
              },
              on: {
                input: (val) => {
                  that.templateName = val;
                },
              },
            }),
          ]);
        },
        onOk: () => {
          let spec = this.attrs.map((item) => {
            return {
              value: item.value,
              detail: item.detail.map((e) => e.value),
            };
          });
          let formDynamic = {
            rule_name: that.templateName,
            spec: spec,
          };
          ruleAddApi(formDynamic, 0)
            .then((res) => {
              that.$Message.success(res.msg);
              that.productGetRule();
            })
            .catch((res) => {
              this.$message.error(res.msg);
            });
        },
      });
    },
    generateAttr(data) {
      this.generateHeader(data);
      const combinations = this.generateCombinations(data);
      let rows = combinations.map((combination) => {
        const row = {
          detail: {},
          pic: '',
          settle_price: 0,
          stock: 0,
          bar_code: '',
          code: '',
          weight: 0,
          volume: 0,
          attr_arr: combination,
          title: '',
          key: '',
          ot_price: 0,
          cost: 0,
          is_show: 1,
          is_default_select: 0,
          unique: '',
          brokerage: 0,
          brokerage_two: 0,
          vip_price: 0,
          vip_proportion: 0,
        };
        for (let i = 0; i < combination.length; i++) {
          row[data[i].value] = combination[i];
          row['title'] = data[i].value;
          row['key'] = data[i].value;
          row['detail'][data[i].value] = combination[i];
		  if(this.$route.params.id){
		    this.$set(row,'pm', 1);
		    this.$set(row,'inventory', 0);
		  }
          // 如果manyFormValidate中存在该属性值，则赋值
          for (let k = 0; k < this.manyFormValidate.length; k++) {
            const manyItem = this.manyFormValidate[k];
            // 对比两个数组是否完全相等
            let attrDetail = Object.values(manyItem.detail);
            if (k > 0 && attrDetail && arraysEqual(attrDetail, combination)) {
              Object.assign(row, {
                price: manyItem.price,
                cost: manyItem.cost,
                ot_price: manyItem.ot_price,
                stock: manyItem.stock,
                pic: manyItem.pic,
                unique: manyItem.unique || '',
                weight: manyItem.weight || 0,
                is_show: manyItem.is_show || 1,
                is_default_select: manyItem.is_default_select || 0,
                volume: manyItem.volume || 0,
                code: manyItem.code || 0,
                is_virtual: manyItem.is_virtual,
                brokerage: manyItem.brokerage,
                brokerage_two: manyItem.brokerage_two,
                vip_price: manyItem.vip_price,
                vip_proportion: manyItem.vip_proportion,
				inventory: 0,
				pm: 1
              });
            }
          }
        }
        return row;
      });
      this.$nextTick(() => {
        // rows数组第一项 新增默认数据 oneFormBatch
        this.manyFormValidate = [...this.oneFormBatch, ...rows];
      });
    },
    // 生成规格组合
    generateCombinations(arr, prefix = []) {
      if (arr.length === 0) {
        return [prefix];
      }
      const [first, ...other] = arr;
      // 生成组合
      return first.detail.flatMap((detail) =>
        this.generateCombinations(other, [...prefix, detail.value])
      );
    },
    generateHeader(data) {
      let specificationsColumns = data.map((item) => ({
        title: item.value,
        key: item.value,
        minWidth: '140',
        fixed: 'left',
      }));
      let headerList = [...specificationsColumns, ...GoodsTableHead];
      // 找到售价的索引
      // const priceIndex = headerList.findIndex((item) => item.title === '售价');
      // 在售价后面插入结算价对象
      // if (priceIndex !== -1 && this.merchantType == 2) {
      //   headerList.splice(priceIndex + 1, 0, {
      //     title: '结算价',
      //     slot: 'settle_price',
      //     align: 'center',
      //     minWidth: '120px',
      //   });
      // }
	  if(this.$route.params.id){
	    const stockIndex = headerList.findIndex(
	      (item) => item.slot === "stock"
	    );
	    headerList.splice(stockIndex + 1, 0, {
	      title: "调整库存",
	      slot: "inventory",
	      align: "center",
	      minWidth: "180px",
	    })
	  }
      this.formData.header = headerList;
    },
    // 生成列表 行 列 数据
    tableCellClassName({ row, column, rowIndex, columnIndex }) {
      //注意这里是解构
      //利用单元格的 className 的回调方法，给行列索引赋值
      row.index = rowIndex || '';
      column.index = columnIndex;
      console.log(row)
      console.log(column)
      if (column.label === '图片') {
        return 'pic-cell';
      }
    },
    // 合并单元格
    objectSpanMethod({ row, column, rowIndex, columnIndex }) {
      if (columnIndex === 0 && rowIndex > 0) {
        let lable = column.label;
        //这里判断第几列需要合并
        const tagFamily = this.manyFormValidate[rowIndex].detail[lable];
        const index = this.manyFormValidate.findIndex((item, index) => {
          if (index > 0) return item.detail[lable] == tagFamily;
        });
        if (rowIndex == index) {
          let len = 1;
          for (let i = index + 1; i < this.manyFormValidate.length; i++) {
            if (this.manyFormValidate[i].detail[lable] !== tagFamily) {
              break;
            }
            len++;
          }
          return {
            rowspan: len,
            colspan: 1,
          };
        } else {
          return {
            rowspan: 0,
            colspan: 0,
          };
        }
      }
    },
    headerRowClassName() {
      return 'custom-header-class'; // 返回自定义的 CSS 类名
    },
	changeInventory(value, index){
	  this.manyFormValidate[index].inventory = value.replace(/[^\d]/g, '');
	},
	changeOneInventory(value){
	  this.oneFormBatch[0].inventory = value.replace(/[^\d]/g, '');
	},
	changeOnePm(val){
	  this.manyFormValidate.map(item=>{
	    this.$set(item, 'pm', val);
	  })
	},
	// 调整库存
	handleChange(event,index,num){
		let value = event.target.value;
		value = Number(value);
		let that = this
		if(value < 0){
			clearTimeout(that.timeoutId)
			that.timeoutId = setTimeout(function(){
				that.formValidate.attr.inventory = 0;
				that.oneFormBatch[0].inventory = 0;
				if(num){
					that.manyFormValidate[index].inventory = 0;
				}
			},1200)
		}
	}
  },
};
</script>
<style scoped lang="stylus">
/deep/.el-table .pic-cell .cell {
  text-overflow: clip;
}
/deep/.ivu-select-item{
	font-size: 12px !important;
}
/deep/.ivu-select-single .ivu-select-selection .ivu-select-selected-value{
	font-size: 12px !important;
}
/deep/.ivu-input-group .ivu-input{
	font-size: 14px !important;
}
.stock-input-box{
  width: 260px;
  height: 32px;
  border-radius: 4px;
  background-color: #f5f7fa;
  padding: 0 7px;
  line-height: 32px;
  font-size: 14px;
  border:1px solid #dcdee2;
  &.on{
	  width: 100%;
	  font-size: 12px;
  }
}
.video-style {
  width: 100%;
  height: 100% !important;
  border-radius: 10px;
}

.input-display {
  display: none;
}

.asterisk {
  position: relative;

  .asteriskInfo {
    position: absolute;
    color: #ed4014;
    left: 73px;
    top: 8px;

    &.on {
      left: 62px;
    }
  }
}

.specsList {
  /deep/.ivu-table-header table {
    border: 0 !important;
  }

  /deep/.ivu-table-header thead tr th {
    padding: 0 !important;
    background-color: #EEEEEE !important;
  }

  /deep/.ivu-table-cell {
    padding: 0 !important;
  }

  /deep/.ivu-table-border th, /deep/.ivu-table-border td {
    border-right: unset;
  }

  /deep/.ivu-table td {
    height: 59px;
  }

  &.on {
    width: 50% !important;

    /deep/.ivu-table {
      width: 100% !important;
    }

    /deep/.ivu-table td {
      height: 40px;
      padding: 0 !important;
    }

    /deep/.ivu-table-cell {
      padding: 0 16px !important;
    }
  }
}

.form-submit {
  /deep/.ivu-card {
    border-radius: 0;
  }

  margin-bottom: 79px;

  .fixed-card {
    position: fixed;
    right: 0;
    bottom: 0;
    left: 200px;
    z-index: 20;
    box-shadow: 0 -1px 2px rgb(240, 240, 240);

    /deep/ .ivu-card-body {
      padding: 15px 16px 14px;
    }

    .ivu-form-item {
      margin-bottom: 0;
    }

    /deep/ .ivu-form-item-content {
      margin-right: 124px;
      text-align: center;
    }

    .ivu-btn {
      height: 36px;
      padding: 0 20px;
    }
  }
}

.checkAlls /deep/.ivu-checkbox-inner {
  width: 14px;
  height: 14px;
}

.checkAlls /deep/.ivu-checkbox-wrapper {
  font-size: 12px;
}

.ifam {
  width: 344px;
  height: 644px;
  background: url('../../../assets/images/phonebg.png') no-repeat center top;
  background-size: 344px 644px;
  padding: 40px 20px;
  padding-top: 50px;
  margin: 0 auto 0 20px;

  .content {
    height: 560px;
    overflow: hidden;
    scrollbar-width: none; /* firefox */
    -ms-overflow-style: none; /* IE 10+ */
    overflow-x: hidden;
    overflow-y: auto;
  }

  .content::-webkit-scrollbar {
    display: none; /* Chrome Safari */
  }
}

.goodsShow /deep/.ivu-radio-group-vertical .ivu-radio-wrapper {
  height: 35px;
  line-height: 35px;
}

.videbox {
  width: 60px;
  height: 60px;
  background: rgba(0, 0, 0, 0.02);
  border-radius: 4px;
  border: 1px dashed #DDDDDD;
  line-height: 50px;
  text-align: center;
  color: #898989;
  font-size: 30px;
  font-weight: 400;
  cursor: pointer;
}

.brandName {
  /deep/.ivu-cascader {
    display: inline-block;
  }
}

.formValidate {
  .addClass {
    color: #1890FF;
    margin-left: 14px;
    padding: 9px 0;
    cursor: pointer;
  }
}

.labelInput {
  border: 1px solid #dcdee2;
  width: 50%;
  padding: 0 5px;
  border-radius: 5px;
  min-height: 30px;
  cursor: pointer;

  .span {
    color: #c5c8ce;
  }

  .iconxiayi {
    font-size: 12px;
  }
}

.labelClass {
  /deep/.ivu-form-item-content {
    line-height: unset;
  }
}

.ivu-checkbox-wrapper {
  margin-right: 19px;
}

.drag {
  cursor: move;
}

.move-icon {
  width: 30px;
  cursor: move;
  margin-right: 10px;
}

.move-icon .icondrag2 {
  font-size: 26px;
  color: #d8d8d8;
}

.maxW /deep/.ivu-select-dropdown {
  max-width: 600px;
}

#shopp-manager .ivu-table-wrapper {
  border-left: 1px solid #dcdee2;
  border-top: 1px solid #dcdee2;
}

#shopp-manager .ivu-form-item .tips {
  display: inline-bolck;
  font-size: 12px;
  font-weight: 400;
  color: #999999;
  margin-top: 14px;
}

.iview-video-style {
  width: 40%;
  height: 180px;
  border-radius: 10px;
  background-color: #707070;
  margin-top: 10px;
  position: relative;
  overflow: hidden;
}

.iview-video-style .iconv {
  color: #fff;
  line-height: 180px;
  width: 50px;
  height: 50px;
  display: inherit;
  font-size: 26px;
  position: absolute;
  top: -74px;
  left: 50%;
  margin-left: -25px;
}

.iview-video-style .mark {
  position: absolute;
  width: 100%;
  height: 30px;
  top: 0;
  background-color: rgba(0, 0, 0, 0.5);
  text-align: center;
}

.uploadVideo {
  margin-left: 10px;
}

.submission {
  margin-left: 10px;
}

.form-submit .fixed-card .ivu-btn {
  height: 32px;
}

.priceBox {
  width: 100%;
}

.rulesBox {
  display: flex;
  flex-wrap: wrap;
  align-items: center;

  .item {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
  }

  .addfont {
    margin-top: 5px;
  }

  /deep/ .el-popover {
    border: none;
    box-shadow: none;
    padding: 0;
    line-height: 1.5;
  }
}

.pictrueBox {
  display: inline-block;
}

.pictrue {
  width: 60px;
  height: 60px;
  border: 1px dotted rgba(0, 0, 0, 0.1);
  margin-right: 15px;
  margin-bottom: 10px;
  display: inline-block;
  position: relative;
  cursor: pointer;

  img {
    width: 100%;
    height: 100%;
  }

  .btndel {
    position: absolute;
    z-index: 1;
    width: 20px !important;
    height: 20px !important;
    left: 46px;
    top: -4px;
  }
}

.upLoad {
  width: 58px;
  height: 58px;
  line-height: 58px;
  border: 1px dotted rgba(0, 0, 0, 0.1);
  border-radius: 4px;
  background: rgba(0, 0, 0, 0.02);
  cursor: pointer;
}

.curs {
  cursor: pointer;
}

.video-icon {
  background-image: url('https://cdn.oss.9gt.net/prov1.1/1/icons.png'); // cdn.oss.9gt.net/prov1.1/1/icons.png);
  background-position: -9999px;
  background-repeat: no-repeat;
}

.progress {
  margin-top: 10px;
}

.new_tab {
  >>>.ivu-tabs-nav .ivu-tabs-tab {
    padding: 4px 16px 20px !important;
    font-weight: 500;
  }
}

.specifications {
  .specifications-item:hover {
    background-color: #e5eeff;
  }

  .specifications-item:hover .del {
    display: block;
  }

  .specifications-item {
    position: relative;
    display: flex;
    align-items: center;
    padding: 20px 15px;
    transition: all 0.1s;
    background-color: #fafafa;
    margin-bottom: 10px;
    border-radius: 4px;

    .del {
      display: none;
      position: absolute;
      right: 15px;
      top: 15px;
      z-index: 1;
      font-size: 22px;
      color: #2d8cf0;
      cursor: pointer;
    }

    .specifications-item-box {
      position: relative;

      .lineBox {
        position: absolute;
        left: 13px;
        top: 24px;
        width: 30px;
        height: 45px;
        border-radius: 6px;
        border-left: 1px solid #dcdfe6;
        border-bottom: 1px solid #dcdfe6;
      }

      .specifications-item-name {
        .ivu-icon {
          color: #2d8cf0;
          font-size: 16px;
        }
      }

      .mb18 {
        margin-bottom: 18px !important;
      }

      .specifications-item-name-input {
        width: 200px;
      }
    }
  }
}

.ml30 {
  margin-left: 30px;
}

.mr10 {
  margin-right: 10px !important;
}

.spec {
  display: block;
  margin: 5px 0;
  position: relative;

  .img-popover {
    cursor: pointer;
    width: 76px;
    height: 76px;
    padding: 6px;
    margin-top: 12px;
    background-color: #fff;
    position: relative;
    border: 1px solid #dcdfe6;
    border-radius: 4px;
    display: flex;
    align-items: center;
    justify-content: center;

    &:hover .img-del {
      display: block;
    }

    .img-del {
      display: none;
      position: absolute;
      right: 3px;
      top: 3px;
      font-size: 16px;
      color: #2d8cf0;
      cursor: pointer;
      z-index: 9;
    }

    .popper {
      width: 100%;
      height: 100%;
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .img {
      width: 100%;
      height: 100%;
      object-fit: cover;
      border-radius: 4px;
    }

    .popper-arrow, .popper-arrow:after {
      position: absolute;
      display: block;
      width: 0;
      height: 0;
      border-color: transparent;
      border-style: solid;
    }

    .popper-arrow {
      top: -13px;
      border-top-width: 0;
      border-bottom-color: #dcdfe6;
      border-width: 6px;
      filter: drop-shadow(0 2px 12px rgba(0, 0, 0, 0.03));

      &::after {
        top: -5px;
        margin-left: -6px;
        border-top-width: 0;
        border-bottom-color: #fff;
        content: ' ';
        border-width: 6px;
      }
    }
  }

  .del {
    position: absolute;
    display: none;
    right: -3px;
    top: -3px;
    z-index: 9;
  }
}

.spec:hover {
  .del {
    display: block;
    z-index: 999;
    cursor: pointer;
  }
}

/deep/.ivu-input-prefix, .ivu-input-suffix {
  transform: translateY(7px);
}

.del2 {
  position: absolute;
  right: -4px;
  top: -4px;
  font-size: 14px;
  display: none;
}

.spec:hover {
  .del2 {
    display: block;
    z-index: 999;
    cursor: pointer;
  }
}

.text-blue {
  color: #2d8cf0;
}

.pl-14 {
  padding-left: 14px;
}

.flex-y-center {
  display: flex;
  align-items: center;
}

/deep/.el-table th {
  background: #f3f8fe !important;
  color: #515A6E !important;
}
.save-btn {
  border-color: transparent;
  color: #2d8cf0;

  &:focus {
    box-shadow: none;
  }
}
</style>