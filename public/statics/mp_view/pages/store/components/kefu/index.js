(global["webpackJsonp"]=global["webpackJsonp"]||[]).push([["pages/store/components/kefu/index"],{5223:function(e,t,n){"use strict";(function(e){var u=n("47a9");Object.defineProperty(t,"__esModule",{value:!0}),t.default=void 0;var o=u(n("cef6")),c={props:{customerList:{type:Array,default:[]},customerType:{type:Number,default:1}},mixins:[o.default],data:function(){return{show:!1}},mounted:function(){},methods:{closeDiscount:function(){this.$emit("closeKefu")},callPhone:function(t){1==this.customerType?t.customer_phone&&e.makePhoneCall({phoneNumber:t.customer_phone}):e.navigateTo({url:"/pages/store/service/index?id="+t.id})}}};t.default=c}).call(this,n("df3c")["default"])},"597f":function(e,t,n){},"6ca0":function(e,t,n){"use strict";n.d(t,"b",(function(){return u})),n.d(t,"c",(function(){return o})),n.d(t,"a",(function(){}));var u=function(){var e=this.$createElement;this._self._c},o=[]},"8b20":function(e,t,n){"use strict";n.r(t);var u=n("6ca0"),o=n("d05c");for(var c in o)["default"].indexOf(c)<0&&function(e){n.d(t,e,(function(){return o[e]}))}(c);n("d7df");var i=n("828b"),r=Object(i["a"])(o["default"],u["b"],u["c"],!1,null,"023f47fc",null,!1,u["a"],void 0);t["default"]=r.exports},d05c:function(e,t,n){"use strict";n.r(t);var u=n("5223"),o=n.n(u);for(var c in u)["default"].indexOf(c)<0&&function(e){n.d(t,e,(function(){return u[e]}))}(c);t["default"]=o.a},d7df:function(e,t,n){"use strict";var u=n("597f"),o=n.n(u);o.a}}]);
;(global["webpackJsonp"] = global["webpackJsonp"] || []).push([
    'pages/store/components/kefu/index-create-component',
    {
        'pages/store/components/kefu/index-create-component':(function(module, exports, __webpack_require__){
            __webpack_require__('df3c')['createComponent'](__webpack_require__("8b20"))
        })
    },
    [['pages/store/components/kefu/index-create-component']]
]);
