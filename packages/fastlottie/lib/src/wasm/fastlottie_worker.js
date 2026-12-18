(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.to(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.h(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.mr(b)
return new s(c,this)}:function(){if(s===null)s=A.mr(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.mr(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
mv(a,b,c,d){return{i:a,p:b,e:c,x:d}},
kW(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.mt==null){A.t4()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.b(A.np("Return interceptor for "+A.K(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.jL
if(o==null)o=$.jL=A.kV(n)
p=q[o]}if(p!=null)return p
p=A.ta(a)
if(p!=null)return p
if(typeof a=="function")return B.at
s=Object.getPrototypeOf(a)
if(s==null)return B.a5
if(s===Object.prototype)return B.a5
if(typeof q=="function"){o=$.jL
if(o==null)o=$.jL=A.kV(n)
Object.defineProperty(q,o,{value:B.Q,enumerable:false,writable:true,configurable:true})
return B.Q}return B.Q},
lH(a,b){if(a<0||a>4294967295)throw A.b(A.al(a,0,4294967295,"length",null))
return J.pn(new Array(a),b)},
lI(a,b){if(a<0)throw A.b(A.a2("Length must be a non-negative integer: "+a,null))
return A.h(new Array(a),b.i("v<0>"))},
pn(a,b){var s=A.h(a,b.i("v<0>"))
s.$flags=1
return s},
po(a,b){var s=t.bP
return J.oZ(s.a(a),s.a(b))},
mZ(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
pp(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.mZ(r))break;++b}return b},
pq(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.mZ(q))break}return b},
aS(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.dZ.prototype
return J.fq.prototype}if(typeof a=="string")return J.cz.prototype
if(a==null)return J.d3.prototype
if(typeof a=="boolean")return J.dY.prototype
if(Array.isArray(a))return J.v.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bE.prototype
if(typeof a=="symbol")return J.d6.prototype
if(typeof a=="bigint")return J.d5.prototype
return a}if(a instanceof A.f)return a
return J.kW(a)},
B(a){if(typeof a=="string")return J.cz.prototype
if(a==null)return a
if(Array.isArray(a))return J.v.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bE.prototype
if(typeof a=="symbol")return J.d6.prototype
if(typeof a=="bigint")return J.d5.prototype
return a}if(a instanceof A.f)return a
return J.kW(a)},
aF(a){if(a==null)return a
if(Array.isArray(a))return J.v.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bE.prototype
if(typeof a=="symbol")return J.d6.prototype
if(typeof a=="bigint")return J.d5.prototype
return a}if(a instanceof A.f)return a
return J.kW(a)},
t1(a){if(typeof a=="number")return J.d4.prototype
if(typeof a=="string")return J.cz.prototype
if(a==null)return a
if(!(a instanceof A.f))return J.dc.prototype
return a},
fa(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.bE.prototype
if(typeof a=="symbol")return J.d6.prototype
if(typeof a=="bigint")return J.d5.prototype
return a}if(a instanceof A.f)return a
return J.kW(a)},
p(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.aS(a).M(a,b)},
a1(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.t9(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.B(a).h(a,b)},
oU(a,b,c){return J.aF(a).k(a,b,c)},
mJ(a,b){return J.aF(a).j(a,b)},
oV(a,b){return J.aF(a).aX(a,b)},
oW(a,b,c){return J.fa(a).h8(a,b,c)},
oX(a,b,c){return J.fa(a).h9(a,b,c)},
mK(a){return J.fa(a).ha(a)},
mL(a,b,c){return J.fa(a).cu(a,b,c)},
oY(a,b,c){return J.fa(a).hb(a,b,c)},
fb(a,b){return J.aF(a).cv(a,b)},
oZ(a,b){return J.t1(a).au(a,b)},
p_(a,b){return J.B(a).aj(a,b)},
hv(a,b){return J.aF(a).ab(a,b)},
dI(a,b,c,d){return J.aF(a).aw(a,b,c,d)},
p0(a){return J.fa(a).gbd(a)},
lx(a){return J.aF(a).ga_(a)},
a7(a){return J.aS(a).ga0(a)},
cu(a){return J.B(a).gS(a)},
p1(a){return J.B(a).gac(a)},
bo(a){return J.aF(a).gG(a)},
mM(a){return J.aF(a).ga5(a)},
ah(a){return J.B(a).gm(a)},
p2(a){return J.aS(a).gad(a)},
hw(a){return J.aF(a).gal(a)},
p3(a,b,c){return J.aF(a).by(a,b,c)},
p4(a,b){return J.aF(a).be(a,b)},
p5(a,b){return J.B(a).sm(a,b)},
ly(a,b,c,d,e){return J.aF(a).T(a,b,c,d,e)},
lz(a,b){return J.aF(a).aM(a,b)},
bp(a){return J.aS(a).E(a)},
fo:function fo(){},
dY:function dY(){},
d3:function d3(){},
e_:function e_(){},
c4:function c4(){},
fB:function fB(){},
dc:function dc(){},
bE:function bE(){},
d5:function d5(){},
d6:function d6(){},
v:function v(a){this.$ti=a},
fp:function fp(){},
hJ:function hJ(a){this.$ti=a},
cv:function cv(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
d4:function d4(){},
dZ:function dZ(){},
fq:function fq(){},
cz:function cz(){}},A={lJ:function lJ(){},
fe(a,b,c){if(t.Y.b(a))return new A.eE(a,b.i("@<0>").P(c).i("eE<1,2>"))
return new A.cw(a,b.i("@<0>").P(c).i("cw<1,2>"))},
n0(a){return new A.br("Field '"+a+"' has been assigned during initialization.")},
pu(a){return new A.br("Field '"+a+"' has not been initialized.")},
u(a){return new A.br("Local '"+a+"' has not been initialized.")},
pt(a){return new A.br("Field '"+a+"' has already been initialized.")},
fu(a){return new A.br("Local '"+a+"' has already been initialized.")},
ao(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
er(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
mq(a,b,c){return a},
mu(a){var s,r
for(s=$.b1.length,r=0;r<s;++r)if(a===$.b1[r])return!0
return!1},
im(a,b,c,d){A.aO(b,"start")
if(c!=null){A.aO(c,"end")
if(b>c)A.k(A.al(b,0,c,"start",null))}return new A.cF(a,b,c,d.i("cF<0>"))},
pA(a,b,c,d){if(t.Y.b(a))return new A.dO(a,b,c.i("@<0>").P(d).i("dO<1,2>"))
return new A.cC(a,b,c.i("@<0>").P(d).i("cC<1,2>"))},
ng(a,b,c){var s="count"
if(t.Y.b(a)){A.hx(b,s,t.S)
A.aO(b,s)
return new A.d1(a,b,c.i("d1<0>"))}A.hx(b,s,t.S)
A.aO(b,s)
return new A.bN(a,b,c.i("bN<0>"))},
ai(){return new A.bO("No element")},
dX(){return new A.bO("Too many elements")},
mY(){return new A.bO("Too few elements")},
iE:function iE(a){this.a=0
this.b=a},
ce:function ce(){},
dK:function dK(a,b){this.a=a
this.$ti=b},
cw:function cw(a,b){this.a=a
this.$ti=b},
eE:function eE(a,b){this.a=a
this.$ti=b},
eC:function eC(){},
bA:function bA(a,b){this.a=a
this.$ti=b},
bB:function bB(a,b){this.a=a
this.$ti=b},
hB:function hB(a,b){this.a=a
this.b=b},
hA:function hA(a){this.a=a},
hC:function hC(a,b){this.a=a
this.b=b},
br:function br(a){this.a=a},
l6:function l6(){},
ig:function ig(){},
w:function w(){},
ae:function ae(){},
cF:function cF(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
bF:function bF(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
cC:function cC(a,b,c){this.a=a
this.b=b
this.$ti=c},
dO:function dO(a,b,c){this.a=a
this.b=b
this.$ti=c},
e3:function e3(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
X:function X(a,b,c){this.a=a
this.b=b
this.$ti=c},
ev:function ev(a,b,c){this.a=a
this.b=b
this.$ti=c},
ew:function ew(a,b,c){this.a=a
this.b=b
this.$ti=c},
bN:function bN(a,b,c){this.a=a
this.b=b
this.$ti=c},
d1:function d1(a,b,c){this.a=a
this.b=b
this.$ti=c},
eo:function eo(a,b,c){this.a=a
this.b=b
this.$ti=c},
dP:function dP(a){this.$ti=a},
dQ:function dQ(a){this.$ti=a},
ex:function ex(a,b){this.a=a
this.$ti=b},
ey:function ey(a,b){this.a=a
this.$ti=b},
a3:function a3(){},
f7:function f7(){},
fj(){throw A.b(A.bT("Cannot modify unmodifiable Map"))},
pf(){throw A.b(A.bT("Cannot modify constant Set"))},
os(a){var s=A.or(a)
if(s!=null)return s
return"minified:"+a},
t9(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.dX.b(a)},
K(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.bp(a)
return s},
ei(a){var s,r=$.n6
if(r==null)r=$.n6=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
pJ(a){var s,r=$.n7
if(r==null)r=$.n7=new WeakMap()
s=r.get(a)
if(s==null){if(typeof a!="object"&&typeof a!="function")return 0
s=Math.random()*0x3fffffff|0
r.set(a,s)}return s},
n8(a,b){var s,r,q,p,o,n=null,m=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(m==null)return n
if(3>=m.length)return A.a(m,3)
s=m[3]
if(b==null){if(s!=null)return parseInt(a,10)
if(m[2]!=null)return parseInt(a,16)
return n}if(b<2||b>36)throw A.b(A.al(b,2,36,"radix",n))
if(b===10&&s!=null)return parseInt(a,10)
if(b<10||s==null){r=b<=10?47+b:86+b
q=m[1]
for(p=q.length,o=0;o<p;++o)if((q.charCodeAt(o)|32)>r)return n}return parseInt(a,b)},
fD(a){var s,r
if(!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(a))return null
s=parseFloat(a)
if(isNaN(s)){r=B.u.l4(a)
if(r==="NaN"||r==="+NaN"||r==="-NaN")return s
return null}return s},
fC(a){var s,r,q,p
if(a instanceof A.f)return A.aL(A.aT(a),null)
s=J.aS(a)
if(s===B.ar||s===B.au||t.cx.b(a)){r=B.T(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.aL(A.aT(a),null)},
n9(a){var s,r,q
if(a==null||typeof a=="number"||A.bm(a))return J.bp(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.c2)return a.E(0)
if(a instanceof A.N)return a.fU(!0)
s=$.oS()
for(r=0;r<1;++r){q=s[r].l7(a)
if(q!=null)return q}return"Instance of '"+A.fC(a)+"'"},
pG(){return Date.now()},
pI(){var s,r
if($.i3!==0)return
$.i3=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.i3=1e6
$.lV=new A.i2(r)},
pK(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
ej(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.c.O(s,10)|55296)>>>0,s&1023|56320)}throw A.b(A.al(a,0,1114111,null,null))},
pH(a){var s=a.$thrownJsError
if(s==null)return null
return A.cX(s)},
pL(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.ac(a,s)
a.$thrownJsError=s
s.stack=""}},
O(a){throw A.b(A.hp(a))},
a(a,b){if(a==null)J.ah(a)
throw A.b(A.hq(a,b))},
hq(a,b){var s,r="index"
if(!A.o(b))return new A.ba(!0,b,r,null)
s=A.j(J.ah(a))
if(b<0||b>=s)return A.hH(b,s,a,r)
return A.lW(b,r)},
rW(a,b,c){if(a<0||a>c)return A.al(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.al(b,a,c,"end",null)
return new A.ba(!0,b,"end",null)},
hp(a){return new A.ba(!0,a,null,null)},
kR(a){return a},
b(a){return A.ac(a,new Error())},
ac(a,b){var s
if(a==null)a=new A.bQ()
b.dartException=a
s=A.tq
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
tq(){return J.bp(this.dartException)},
k(a,b){throw A.ac(a,b==null?new Error():b)},
d(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.k(A.qU(a,b,c),s)},
qU(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.eu("'"+s+"': Cannot "+o+" "+l+k+n)},
aa(a){throw A.b(A.aM(a))},
bR(a){var s,r,q,p,o,n
a=A.ti(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.h([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.is(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
it(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
no(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
lK(a,b){var s=b==null,r=s?null:b.method
return new A.fs(a,r,s?null:b.receiver)},
aD(a){var s
if(a==null)return new A.i_(a)
if(a instanceof A.dR){s=a.a
return A.cq(a,s==null?A.c_(s):s)}if(typeof a!=="object")return a
if("dartException" in a)return A.cq(a,a.dartException)
return A.rI(a)},
cq(a,b){if(t.fz.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
rI(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.c.O(r,16)&8191)===10)switch(q){case 438:return A.cq(a,A.lK(A.K(s)+" (Error "+q+")",null))
case 445:case 5007:A.K(s)
return A.cq(a,new A.ef())}}if(a instanceof TypeError){p=$.oB()
o=$.oC()
n=$.oD()
m=$.oE()
l=$.oH()
k=$.oI()
j=$.oG()
$.oF()
i=$.oK()
h=$.oJ()
g=p.aR(s)
if(g!=null)return A.cq(a,A.lK(A.E(s),g))
else{g=o.aR(s)
if(g!=null){g.method="call"
return A.cq(a,A.lK(A.E(s),g))}else if(n.aR(s)!=null||m.aR(s)!=null||l.aR(s)!=null||k.aR(s)!=null||j.aR(s)!=null||m.aR(s)!=null||i.aR(s)!=null||h.aR(s)!=null){A.E(s)
return A.cq(a,new A.ef())}}return A.cq(a,new A.fO(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.ep()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.cq(a,new A.ba(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.ep()
return a},
cX(a){var s
if(a instanceof A.dR)return a.b
if(a==null)return new A.eY(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.eY(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
l7(a){if(a==null)return J.a7(a)
if(typeof a=="object")return A.ei(a)
return J.a7(a)},
t_(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.k(0,a[s],a[r])}return b},
t0(a,b){var s,r=a.length
for(s=0;s<r;++s)b.j(0,a[s])
return b},
r9(a,b,c,d,e,f){t.k.a(a)
switch(A.j(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.b(new A.j2("Unsupported number of arguments for wrapped closure"))},
dF(a,b){var s=a.$identity
if(!!s)return s
s=A.rT(a,b)
a.$identity=s
return s},
rT(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.r9)},
pe(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.fJ().constructor.prototype):Object.create(new A.d0(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.mT(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.pa(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.mT(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
pa(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.b("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.p8)}throw A.b("Error in functionType of tearoff")},
pb(a,b,c,d){var s=A.mS
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
mT(a,b,c,d){if(c)return A.pd(a,b,d)
return A.pb(b.length,d,a,b)},
pc(a,b,c,d){var s=A.mS,r=A.p9
switch(b?-1:a){case 0:throw A.b(new A.fI("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
pd(a,b,c){var s,r
if($.mQ==null)$.mQ=A.mP("interceptor")
if($.mR==null)$.mR=A.mP("receiver")
s=b.length
r=A.pc(s,c,a,b)
return r},
mr(a){return A.pe(a)},
p8(a,b){return A.f6(v.typeUniverse,A.aT(a.a),b)},
mS(a){return a.a},
p9(a){return a.b},
mP(a){var s,r,q,p=new A.d0("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.b(A.a2("Field name "+a+" not found.",null))},
kV(a){return v.getIsolateTag(a)},
y(){throw A.b(new A.he(null))},
ul(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
ta(a){var s,r,q,p,o,n=A.E($.ol.$1(a)),m=$.kT[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.l1[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.hg($.od.$2(a,n))
if(q!=null){m=$.kT[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.l1[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.l5(s)
$.kT[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.l1[n]=s
return s}if(p==="-"){o=A.l5(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.oo(a,s)
if(p==="*")throw A.b(A.np(n))
if(v.leafTags[n]===true){o=A.l5(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.oo(a,s)},
oo(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.mv(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
l5(a){return J.mv(a,!1,null,!!a.$iaV)},
tc(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.l5(s)
else return J.mv(s,c,null,null)},
t4(){if(!0===$.mt)return
$.mt=!0
A.t5()},
t5(){var s,r,q,p,o,n,m,l
$.kT=Object.create(null)
$.l1=Object.create(null)
A.t3()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.oq.$1(o)
if(n!=null){m=A.tc(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
t3(){var s,r,q,p,o,n,m=B.ae()
m=A.dE(B.af,A.dE(B.ag,A.dE(B.U,A.dE(B.U,A.dE(B.ah,A.dE(B.ai,A.dE(B.aj(B.T),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.ol=new A.kY(p)
$.od=new A.kZ(o)
$.oq=new A.l_(n)},
dE(a,b){return a(b)||b},
qu(a,b){var s,r
for(s=0;s<a.length;++s){r=a[s]
if(!(s<b.length))return A.a(b,s)
if(!J.p(r,b[s]))return!1}return!0},
rU(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
n_(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.b(A.r("Illegal RegExp pattern ("+String(o)+")",a,null))},
ti(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
eL:function eL(a){this.a=a},
eM:function eM(a){this.a=a},
eN:function eN(a){this.a=a},
eO:function eO(a){this.a=a},
D:function D(a,b){this.a=a
this.b=b},
ch:function ch(a){this.a=a},
dk:function dk(a,b){this.a=a
this.b=b},
eP:function eP(a,b){this.a=a
this.b=b},
b5:function b5(a,b,c){this.a=a
this.b=b
this.c=c},
eQ:function eQ(a,b,c){this.a=a
this.b=b
this.c=c},
dl:function dl(a,b,c){this.a=a
this.b=b
this.c=c},
eR:function eR(a,b,c){this.a=a
this.b=b
this.c=c},
ci:function ci(a,b,c){this.a=a
this.b=b
this.c=c},
dm:function dm(a,b,c){this.a=a
this.b=b
this.c=c},
bX:function bX(a){this.a=a},
dn:function dn(a){this.a=a},
eS:function eS(a){this.a=a},
eT:function eT(a){this.a=a},
dp:function dp(a){this.a=a},
dq:function dq(a){this.a=a},
dr:function dr(a){this.a=a},
eU:function eU(a){this.a=a},
bY:function bY(a){this.a=a},
cj:function cj(a){this.a=a},
eV:function eV(a){this.a=a},
ck:function ck(a){this.a=a},
cl:function cl(a){this.a=a},
dL:function dL(){},
cx:function cx(a,b,c){this.a=a
this.b=b
this.$ti=c},
eF:function eF(a,b){this.a=a
this.$ti=b},
cM:function cM(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
dM:function dM(){},
S:function S(a,b,c){this.a=a
this.b=b
this.$ti=c},
i2:function i2(a){this.a=a},
en:function en(){},
is:function is(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
ef:function ef(){},
fs:function fs(a,b,c){this.a=a
this.b=b
this.c=c},
fO:function fO(a){this.a=a},
i_:function i_(a){this.a=a},
dR:function dR(a,b){this.a=a
this.b=b},
eY:function eY(a){this.a=a
this.b=null},
c2:function c2(){},
ff:function ff(){},
fg:function fg(){},
fM:function fM(){},
fJ:function fJ(){},
d0:function d0(a,b){this.a=a
this.b=b},
fI:function fI(a){this.a=a},
he:function he(a){this.a=a},
bb:function bb(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
hK:function hK(a){this.a=a},
hO:function hO(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
aj:function aj(a,b){this.a=a
this.$ti=b},
e2:function e2(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
cA:function cA(a,b){this.a=a
this.$ti=b},
ad:function ad(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
aW:function aW(a,b){this.a=a
this.$ti=b},
e1:function e1(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
a_:function a_(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
kY:function kY(a){this.a=a},
kZ:function kZ(a){this.a=a},
l_:function l_(a){this.a=a},
N:function N(){},
cg:function cg(){},
dj:function dj(){},
bk:function bk(){},
af:function af(){},
fr:function fr(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
eG:function eG(a){this.b=a},
fQ:function fQ(a,b,c){this.a=a
this.b=b
this.c=c},
dd:function dd(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
to(a){throw A.ac(A.n0(a),new Error())},
I(){throw A.ac(A.pu(""),new Error())},
tp(){throw A.ac(A.pt(""),new Error())},
aH(){throw A.ac(A.n0(""),new Error())},
bu(){var s=new A.iF()
return s.b=s},
iF:function iF(){this.b=null},
cn(a,b,c){},
aq(a){return a},
pB(a,b,c){A.cn(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
lQ(a){return new Float32Array(a)},
e6(a){return new Float32Array(A.aq(a))},
hW(a,b,c){A.cn(a,b,c)
if(c==null)c=B.c.R(a.byteLength-b,4)
return new Float32Array(a,b,c)},
lR(a){return new Float64Array(a)},
lS(a){return new Int32Array(a)},
e9(a,b,c){A.cn(a,b,c)
if(c==null)c=B.c.R(a.byteLength-b,4)
return new Int32Array(a,b,c)},
fz(a){return new Uint32Array(a)},
lT(a,b,c){A.cn(a,b,c)
if(c==null)c=B.c.R(a.byteLength-b,4)
return new Uint32Array(a,b,c)},
hY(a){return new Uint8Array(a)},
lU(a,b,c){A.cn(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
c0(a,b,c){if(a>>>0!==a||a>=c)throw A.b(A.hq(b,a))},
nP(a,b,c){var s
if(!(a>>>0!==a))if(b==null)s=a>c
else s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.b(A.rW(a,b,c))
if(b==null)return c
return b},
c6:function c6(){},
d8:function d8(){},
eb:function eb(){},
ki:function ki(a){this.a=a},
e4:function e4(){},
ay:function ay(){},
c7:function c7(){},
aY:function aY(){},
da:function da(){},
e7:function e7(){},
fy:function fy(){},
e8:function e8(){},
ea:function ea(){},
ec:function ec(){},
ed:function ed(){},
ee:function ee(){},
bK:function bK(){},
eH:function eH(){},
eI:function eI(){},
eJ:function eJ(){},
eK:function eK(){},
lX(a,b){var s=b.c
return s==null?b.c=A.f4(a,"aI",[b.x]):s},
nf(a){var s=a.w
if(s===6||s===7)return A.nf(a.x)
return s===11||s===12},
pU(a){return a.as},
aG(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
b8(a){return A.kh(v.typeUniverse,a,!1)},
cV(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.cV(a1,s,a3,a4)
if(r===s)return a2
return A.nE(a1,r,!0)
case 7:s=a2.x
r=A.cV(a1,s,a3,a4)
if(r===s)return a2
return A.nD(a1,r,!0)
case 8:q=a2.y
p=A.dx(a1,q,a3,a4)
if(p===q)return a2
return A.f4(a1,a2.x,p)
case 9:o=a2.x
n=A.cV(a1,o,a3,a4)
m=a2.y
l=A.dx(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.mb(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.dx(a1,j,a3,a4)
if(i===j)return a2
return A.nF(a1,k,i)
case 11:h=a2.x
g=A.cV(a1,h,a3,a4)
f=a2.y
e=A.rE(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.nC(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.dx(a1,d,a3,a4)
o=a2.x
n=A.cV(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.mc(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.b(A.fd("Attempted to substitute unexpected RTI kind "+a0))}},
dx(a,b,c,d){var s,r,q,p,o=b.length,n=A.km(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.cV(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
rF(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.km(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.cV(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
rE(a,b,c,d){var s,r=b.a,q=A.dx(a,r,c,d),p=b.b,o=A.dx(a,p,c,d),n=b.c,m=A.rF(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.h0()
s.a=q
s.b=o
s.c=m
return s},
h(a,b){a[v.arrayRti]=b
return a},
of(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.t2(s)
return a.$S()}return null},
t7(a,b){var s
if(A.nf(b))if(a instanceof A.c2){s=A.of(a)
if(s!=null)return s}return A.aT(a)},
aT(a){if(a instanceof A.f)return A.m(a)
if(Array.isArray(a))return A.Z(a)
return A.me(J.aS(a))},
Z(a){var s=a[v.arrayRti],r=t.dG
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
m(a){var s=a.$ti
return s!=null?s:A.me(a)},
me(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.r6(a,s)},
r6(a,b){var s=a instanceof A.c2?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.qE(v.typeUniverse,s.name)
b.$ccache=r
return r},
t2(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.kh(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
kX(a){return A.cW(A.m(a))},
mo(a){var s
if(a instanceof A.N)return A.rY(a.$r,a.bG())
s=a instanceof A.c2?A.of(a):null
if(s!=null)return s
if(t.aJ.b(a))return J.p2(a).a
if(Array.isArray(a))return A.Z(a)
return A.aT(a)},
cW(a){var s=a.r
return s==null?a.r=new A.kg(a):s},
rY(a,b){var s,r,q=b,p=q.length
if(p===0)return t.aK
if(0>=p)return A.a(q,0)
s=A.f6(v.typeUniverse,A.mo(q[0]),"@<0>")
for(r=1;r<p;++r){if(!(r<q.length))return A.a(q,r)
s=A.nH(v.typeUniverse,s,A.mo(q[r]))}return A.f6(v.typeUniverse,s,a)},
bn(a){return A.cW(A.kh(v.typeUniverse,a,!1))},
r5(a){var s=this
s.b=A.rC(s)
return s.b(a)},
rC(a){var s,r,q,p,o
if(a===t.K)return A.rf
if(A.cY(a))return A.rj
s=a.w
if(s===6)return A.r2
if(s===1)return A.o0
if(s===7)return A.ra
r=A.rB(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.cY)){a.f="$i"+q
if(q==="x")return A.rd
if(a===t.m)return A.rc
return A.ri}}else if(s===10){p=A.rU(a.x,a.y)
o=p==null?A.o0:p
return o==null?A.c_(o):o}return A.r0},
rB(a){if(a.w===8){if(a===t.S)return A.o
if(a===t.i||a===t.q)return A.re
if(a===t.N)return A.rh
if(a===t.y)return A.bm}return null},
r4(a){var s=this,r=A.r_
if(A.cY(s))r=A.qN
else if(s===t.K)r=A.c_
else if(A.dG(s)){r=A.r1
if(s===t.aV)r=A.qL
else if(s===t.bl)r=A.hg
else if(s===t.fU)r=A.qJ
else if(s===t.jh)r=A.nO
else if(s===t.jX)r=A.qK
else if(s===t.mU)r=A.qM}else if(s===t.S)r=A.j
else if(s===t.N)r=A.E
else if(s===t.y)r=A.aB
else if(s===t.q)r=A.du
else if(s===t.i)r=A.Q
else if(s===t.m)r=A.H
s.a=r
return s.a(a)},
r0(a){var s=this
if(a==null)return A.dG(s)
return A.om(v.typeUniverse,A.t7(a,s),s)},
r2(a){if(a==null)return!0
return this.x.b(a)},
ri(a){var s,r=this
if(a==null)return A.dG(r)
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.aS(a)[s]},
rd(a){var s,r=this
if(a==null)return A.dG(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.aS(a)[s]},
rc(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.f)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
o_(a){if(typeof a=="object"){if(a instanceof A.f)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
r_(a){var s=this
if(a==null){if(A.dG(s))return a}else if(s.b(a))return a
throw A.ac(A.nT(a,s),new Error())},
r1(a){var s=this
if(a==null||s.b(a))return a
throw A.ac(A.nT(a,s),new Error())},
nT(a,b){return new A.dt("TypeError: "+A.nr(a,A.aL(b,null)))},
rP(a,b,c,d){if(A.om(v.typeUniverse,a,b))return a
throw A.ac(A.qw("The type argument '"+A.aL(a,null)+"' is not a subtype of the type variable bound '"+A.aL(b,null)+"' of type variable '"+c+"' in '"+d+"'."),new Error())},
nr(a,b){return A.hD(a)+": type '"+A.aL(A.mo(a),null)+"' is not a subtype of type '"+b+"'"},
qw(a){return new A.dt("TypeError: "+a)},
b6(a,b){return new A.dt("TypeError: "+A.nr(a,b))},
ra(a){var s=this
return s.x.b(a)||A.lX(v.typeUniverse,s).b(a)},
rf(a){return a!=null},
c_(a){if(a!=null)return a
throw A.ac(A.b6(a,"Object"),new Error())},
rj(a){return!0},
qN(a){return a},
o0(a){return!1},
bm(a){return!0===a||!1===a},
aB(a){if(!0===a)return!0
if(!1===a)return!1
throw A.ac(A.b6(a,"bool"),new Error())},
qJ(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.ac(A.b6(a,"bool?"),new Error())},
Q(a){if(typeof a=="number")return a
throw A.ac(A.b6(a,"double"),new Error())},
qK(a){if(typeof a=="number")return a
if(a==null)return a
throw A.ac(A.b6(a,"double?"),new Error())},
o(a){return typeof a=="number"&&Math.floor(a)===a},
j(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.ac(A.b6(a,"int"),new Error())},
qL(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.ac(A.b6(a,"int?"),new Error())},
re(a){return typeof a=="number"},
du(a){if(typeof a=="number")return a
throw A.ac(A.b6(a,"num"),new Error())},
nO(a){if(typeof a=="number")return a
if(a==null)return a
throw A.ac(A.b6(a,"num?"),new Error())},
rh(a){return typeof a=="string"},
E(a){if(typeof a=="string")return a
throw A.ac(A.b6(a,"String"),new Error())},
hg(a){if(typeof a=="string")return a
if(a==null)return a
throw A.ac(A.b6(a,"String?"),new Error())},
H(a){if(A.o_(a))return a
throw A.ac(A.b6(a,"JSObject"),new Error())},
qM(a){if(a==null)return a
if(A.o_(a))return a
throw A.ac(A.b6(a,"JSObject?"),new Error())},
oa(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.aL(a[q],b)
return s},
rv(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.oa(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.aL(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
nX(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.h([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.a.j(a4,"T"+(r+q))
for(p=t.iD,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return A.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.aL(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.aL(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.aL(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.aL(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.aL(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
aL(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.aL(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.aL(a.x,b)+">"
if(l===8){p=A.rH(a.x)
o=a.y
return o.length>0?p+("<"+A.oa(o,b)+">"):p}if(l===10)return A.rv(a,b)
if(l===11)return A.nX(a,b,null)
if(l===12)return A.nX(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
rH(a){var s=A.or(a)
if(s!=null)return s
return"minified:"+a},
qF(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
qE(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.kh(a,b,!1)
else if(typeof m=="number"){s=m
r=A.f5(a,5,"#")
q=A.km(s)
for(p=0;p<s;++p)q[p]=r
o=A.f4(a,b,q)
n[b]=o
return o}else return m},
qD(a,b){return A.nJ(a.tR,b)},
qC(a,b){return A.nJ(a.eT,b)},
kh(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.nG(a,null,b,!1)
r.set(b,s)
return s},
f6(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.nG(a,b,c,!0)
q.set(c,r)
return r},
nH(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.mb(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
nG(a,b,c,d){return A.qr(A.ql(a,b,c,d))},
cm(a,b){b.a=A.r4
b.b=A.r5
return b},
f5(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.bd(null,null)
s.w=b
s.as=c
r=A.cm(a,s)
a.eC.set(c,r)
return r},
nE(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.qA(a,b,r,c)
a.eC.set(r,s)
return s},
qA(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.cY(b))if(!(b===t.b||b===t.T))if(s!==6)r=s===7&&A.dG(b.x)
if(r)return b
else if(s===1)return t.b}q=new A.bd(null,null)
q.w=6
q.x=b
q.as=c
return A.cm(a,q)},
nD(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.qy(a,b,r,c)
a.eC.set(r,s)
return s},
qy(a,b,c,d){var s,r
if(d){s=b.w
if(A.cY(b)||b===t.K)return b
else if(s===1)return A.f4(a,"aI",[b])
else if(b===t.b||b===t.T)return t.gK}r=new A.bd(null,null)
r.w=7
r.x=b
r.as=c
return A.cm(a,r)},
qB(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.bd(null,null)
s.w=13
s.x=b
s.as=q
r=A.cm(a,s)
a.eC.set(q,r)
return r},
f3(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
qx(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
f4(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.f3(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.bd(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.cm(a,r)
a.eC.set(p,q)
return q},
mb(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.f3(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.bd(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.cm(a,o)
a.eC.set(q,n)
return n},
nF(a,b,c){var s,r,q="+"+(b+"("+A.f3(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.bd(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.cm(a,s)
a.eC.set(q,r)
return r},
nC(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.f3(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.f3(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.qx(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.bd(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.cm(a,p)
a.eC.set(r,o)
return o},
mc(a,b,c,d){var s,r=b.as+("<"+A.f3(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.qz(a,b,c,r,d)
a.eC.set(r,s)
return s},
qz(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.km(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.cV(a,b,r,0)
m=A.dx(a,c,r,0)
return A.mc(a,n,m,c!==m)}}l=new A.bd(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.cm(a,l)},
ql(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
qr(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.qn(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.nw(a,r,l,k,!1)
else if(q===46)r=A.nw(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.cN(a.u,a.e,k.pop()))
break
case 94:k.push(A.qB(a.u,k.pop()))
break
case 35:k.push(A.f5(a.u,5,"#"))
break
case 64:k.push(A.f5(a.u,2,"@"))
break
case 126:k.push(A.f5(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.qp(a,k)
break
case 38:A.qo(a,k)
break
case 63:p=a.u
k.push(A.nE(p,A.cN(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.nD(p,A.cN(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.qm(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.nx(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.qs(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.cN(a.u,a.e,m)},
qn(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
nw(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.qF(s,o.x)[p]
if(n==null)A.k('No "'+p+'" in "'+A.pU(o)+'"')
d.push(A.f6(s,o,n))}else d.push(p)
return m},
qp(a,b){var s,r=a.u,q=A.nv(a,b),p=b.pop()
if(typeof p=="string")b.push(A.f4(r,p,q))
else{s=A.cN(r,a.e,p)
switch(s.w){case 11:b.push(A.mc(r,s,q,a.n))
break
default:b.push(A.mb(r,s,q))
break}}},
qm(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.nv(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.cN(p,a.e,o)
q=new A.h0()
q.a=s
q.b=n
q.c=m
b.push(A.nC(p,r,q))
return
case-4:b.push(A.nF(p,b.pop(),s))
return
default:throw A.b(A.fd("Unexpected state under `()`: "+A.K(o)))}},
qo(a,b){var s=b.pop()
if(0===s){b.push(A.f5(a.u,1,"0&"))
return}if(1===s){b.push(A.f5(a.u,4,"1&"))
return}throw A.b(A.fd("Unexpected extended operation "+A.K(s)))},
nv(a,b){var s=b.splice(a.p)
A.nx(a.u,a.e,s)
a.p=b.pop()
return s},
cN(a,b,c){if(typeof c=="string")return A.f4(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.qq(a,b,c)}else return c},
nx(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.cN(a,b,c[s])},
qs(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.cN(a,b,c[s])},
qq(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.b(A.fd("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.b(A.fd("Bad index "+c+" for "+b.E(0)))},
om(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.ar(a,b,null,c,null)
r.set(c,s)}return s},
ar(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.cY(d))return!0
s=b.w
if(s===4)return!0
if(A.cY(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.ar(a,c[b.x],c,d,e))return!0
q=d.w
p=t.b
if(b===p||b===t.T){if(q===7)return A.ar(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.ar(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.ar(a,b.x,c,d,e))return!1
return A.ar(a,A.lX(a,b),c,d,e)}if(s===6)return A.ar(a,p,c,d,e)&&A.ar(a,b.x,c,d,e)
if(q===7){if(A.ar(a,b,c,d.x,e))return!0
return A.ar(a,b,c,A.lX(a,d),e)}if(q===6)return A.ar(a,b,c,p,e)||A.ar(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.k)return!0
o=s===10
if(o&&d===t.lZ)return!0
if(q===12){if(b===t.dY)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.ar(a,j,c,i,e)||!A.ar(a,i,e,j,c))return!1}return A.nZ(a,b.x,c,d.x,e)}if(q===11){if(b===t.dY)return!0
if(p)return!1
return A.nZ(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.rb(a,b,c,d,e)}if(o&&q===10)return A.rg(a,b,c,d,e)
return!1},
nZ(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.ar(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.ar(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.ar(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.ar(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.ar(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
rb(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.f6(a,b,r[o])
return A.nN(a,p,null,c,d.y,e)}return A.nN(a,b.y,null,c,d.y,e)},
nN(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.ar(a,b[s],d,e[s],f))return!1
return!0},
rg(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.ar(a,r[s],c,q[s],e))return!1
return!0},
dG(a){var s=a.w,r=!0
if(!(a===t.b||a===t.T))if(!A.cY(a))if(s!==6)r=s===7&&A.dG(a.x)
return r},
cY(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.iD},
nJ(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
km(a){return a>0?new Array(a):v.typeUniverse.sEA},
bd:function bd(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
h0:function h0(){this.c=this.b=this.a=null},
kg:function kg(a){this.a=a},
fZ:function fZ(){},
dt:function dt(a){this.a=a},
qc(){var s,r,q
if(self.scheduleImmediate!=null)return A.rJ()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.dF(new A.iz(s),1)).observe(r,{childList:true})
return new A.iy(s,r,q)}else if(self.setImmediate!=null)return A.rK()
return A.rL()},
qd(a){self.scheduleImmediate(A.dF(new A.iA(t.O.a(a)),0))},
qe(a){self.setImmediate(A.dF(new A.iB(t.O.a(a)),0))},
qf(a){t.O.a(a)
A.qv(0,a)},
qv(a,b){var s=new A.kd()
s.i2(a,b)
return s},
ky(a){return new A.fR(new A.Y($.a0,a.i("Y<0>")),a.i("fR<0>"))},
kp(a,b){a.$2(0,null)
b.b=!0
return b.a},
cR(a,b){A.qO(a,b)},
ko(a,b){var s,r=b.$ti
r.i("1/").a(a)
s=b.a
if(r.i("aI<1>").b(a))s.eH(a)
else s.eS(a)},
kn(a,b){var s=A.aD(a),r=A.cX(a),q=A.nY(s,r)
s=new A.b2(s,r)
r=b.b
q=b.a
if(r)q.ca(s)
else q.d3(s)},
qO(a,b){var s,r,q=new A.kq(b),p=new A.kr(b)
if(a instanceof A.Y)a.fS(q,p,t.z)
else{s=t.z
if(a instanceof A.Y)a.ek(q,p,s)
else{r=new A.Y($.a0,t._)
r.a=8
r.c=a
r.fS(q,p,s)}}},
kP(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.a0
return r.dt(r,t.lD.a(new A.kQ(s)),t.H,t.S,t.z)},
nz(a,b,c){return 0},
lE(a,b){var s
b.a(a)
s=new A.Y($.a0,b.i("Y<0>"))
s.d2(a)
return s},
nY(a,b){var s=$.a0
if(s===B.m)return null
s.iJ(s,a,b)
return null},
r7(a,b){if($.a0!==B.m)A.nY(a,b)
if(t.fz.b(a)){b=a.gc6()
if(b==null){A.pL(a,B.E)
b=B.E}}else b=B.E
return new A.b2(a,b)},
m5(a,b,c){var s,r,q,p,o,n={},m=n.a=a
for(s=t._;r=m.a,(r&4)!==0;m=a){a=s.a(m.c)
n.a=a}if(m===b){s=A.pV()
b.d3(new A.b2(new A.ba(!0,m,null,"Cannot complete a future with itself"),s))
return}q=b.a&1
s=m.a=r|q
if((s&24)===0){p=t.F.a(b.c)
b.a=b.a&1|4
b.c=m
m.fw(p)
return}if(!c)if(b.c==null)m=(s&16)===0||q!==0
else m=!1
else m=!0
if(m){p=b.bJ()
b.c9(n.a)
A.cL(b,p)
return}b.a^=2
o=b.b
o.bK(o,new A.jA(n,b))},
cL(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e={},d=e.a=a
for(s=t.v,r=t.F;;){q={}
p=d.a
o=(p&16)===0
n=!o
if(b==null){if(n&&(p&1)===0){m=s.a(d.c)
d=d.b
d.ck(d,m.a,m.b)}return}q.a=b
l=b.a
for(d=b;l!=null;d=l,l=k){d.a=null
A.cL(e.a,d)
q.a=l
k=l.a}j=e.a.c
q.b=n
q.c=j
if(o){p=d.c
p=(p&1)!==0||(p&15)===8}else p=!0
if(p){i=d.b.b
h=$.a0
if(h!==i)$.a0=i
else h=null
d=d.c
if((d&15)===8)new A.jE(q,e,n).$0()
else if(o){if((d&1)!==0)new A.jD(q,j).$0()}else if((d&2)!==0)new A.jC(e,q).$0()
if(h!=null)$.a0=h
d=q.c
if(d instanceof A.Y){p=q.a.$ti
p=p.i("aI<2>").b(d)||!p.y[1].b(d)}else p=!1
if(p){g=q.a.b
if((d.a&24)!==0){f=r.a(g.c)
g.c=null
b=g.cp(f)
g.a=d.a&30|g.a&1
g.c=d.c
e.a=d
continue}else A.m5(d,g,!0)
return}}g=q.a.b
f=r.a(g.c)
g.c=null
b=g.cp(f)
d=q.b
p=q.c
if(!d){g.$ti.c.a(p)
g.a=8
g.c=p}else{s.a(p)
g.a=g.a&1|16
g.c=p}e.a=g
d=g}},
rw(a,b){var s=t.U
if(s.b(a))return b.dt(b,s.a(a),t.z,t.K,t.l)
s=t.w
if(s.b(a))return b.co(b,s.a(a),t.z,t.K)
throw A.b(A.fc(a,"onError",u.c))},
rn(){var s,r
for(s=$.dv;s!=null;s=$.dv){$.f9=null
r=s.b
$.dv=r
if(r==null)$.f8=null
s.a.$0()}},
rD(){$.mf=!0
try{A.rn()}finally{$.f9=null
$.mf=!1
if($.dv!=null)$.mE().$1(A.oe())}},
ob(a){var s=new A.fS(a),r=$.f8
if(r==null){$.dv=$.f8=s
if(!$.mf)$.mE().$1(A.oe())}else $.f8=r.b=s},
rA(a){var s,r,q,p=$.dv
if(p==null){A.ob(a)
$.f9=$.f8
return}s=new A.fS(a)
r=$.f9
if(r==null){s.b=p
$.dv=$.f9=s}else{q=r.b
s.b=q
$.f9=r.b=s
if(q==null)$.f8=s}},
tk(a){var s=$.a0
if(B.m===s){A.mk(B.m,a)
return}A.mk(s,s.cn(s,a,t.H))
return},
tJ(a,b){A.mq(a,"stream",t.K)
return new A.h9(b.i("h9<0>"))},
ml(a){return},
qg(a,b){if(b==null)b=A.rN()
if(t.b9.b(b))return a.dt(a,t.U.a(b),t.z,t.K,t.l)
if(t.i6.b(b))return a.co(a,t.w.a(b),t.z,t.K)
throw A.b(A.a2("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
rq(a,b){var s=$.a0
s.ck(s,a,b)},
rp(){},
rx(a,b){A.rA(new A.kE(a,b))},
mk(a,b){if(B.m!==a)b=a.jW(b,t.H)
A.ob(b)},
iz:function iz(a){this.a=a},
iy:function iy(a,b,c){this.a=a
this.b=b
this.c=c},
iA:function iA(a){this.a=a},
iB:function iB(a){this.a=a},
kd:function kd(){},
ke:function ke(a,b){this.a=a
this.b=b},
fR:function fR(a,b){this.a=a
this.b=!1
this.$ti=b},
kq:function kq(a){this.a=a},
kr:function kr(a){this.a=a},
kQ:function kQ(a){this.a=a},
f1:function f1(a,b){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.$ti=b},
ds:function ds(a,b){this.a=a
this.$ti=b},
b2:function b2(a,b){this.a=a
this.b=b},
fV:function fV(){},
eA:function eA(a,b){this.a=a
this.$ti=b},
bU:function bU(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
Y:function Y(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
jx:function jx(a,b){this.a=a
this.b=b},
jB:function jB(a,b){this.a=a
this.b=b},
jA:function jA(a,b){this.a=a
this.b=b},
jz:function jz(a,b){this.a=a
this.b=b},
jy:function jy(a,b){this.a=a
this.b=b},
jE:function jE(a,b,c){this.a=a
this.b=b
this.c=c},
jF:function jF(a,b){this.a=a
this.b=b},
jG:function jG(a){this.a=a},
jD:function jD(a,b){this.a=a
this.b=b},
jC:function jC(a,b){this.a=a
this.b=b},
fS:function fS(a){this.a=a
this.b=null},
eq:function eq(){},
ij:function ij(a,b){this.a=a
this.b=b},
ik:function ik(a,b){this.a=a
this.b=b},
eZ:function eZ(){},
k5:function k5(a){this.a=a},
k4:function k4(a){this.a=a},
fT:function fT(){},
de:function de(a,b,c,d,e){var _=this
_.a=null
_.b=0
_.c=null
_.d=a
_.e=b
_.f=c
_.r=d
_.$ti=e},
df:function df(a,b){this.a=a
this.$ti=b},
dg:function dg(a,b,c,d,e,f){var _=this
_.w=a
_.a=b
_.c=c
_.d=d
_.e=e
_.r=_.f=null
_.$ti=f},
eB:function eB(){},
iD:function iD(a){this.a=a},
f0:function f0(){},
cf:function cf(){},
cH:function cH(a,b){this.b=a
this.a=null
this.$ti=b},
fW:function fW(){},
bj:function bj(a){var _=this
_.a=0
_.c=_.b=null
_.$ti=a},
jV:function jV(a,b){this.a=a
this.b=b},
h9:function h9(a){this.$ti=a},
iw:function iw(){},
ix:function ix(a,b,c){this.a=a
this.b=b
this.c=c},
kE:function kE(a,b){this.a=a
this.b=b},
pv(a,b){return new A.bb(a.i("@<0>").P(b).i("bb<1,2>"))},
pw(a,b,c){return b.i("@<0>").P(c).i("lM<1,2>").a(A.t_(a,new A.bb(b.i("@<0>").P(c).i("bb<1,2>"))))},
A(a,b){return new A.bb(a.i("@<0>").P(b).i("bb<1,2>"))},
px(a){return new A.bi(a.i("bi<0>"))},
lO(a){return new A.bi(a.i("bi<0>"))},
py(a,b){return b.i("lN<0>").a(A.t0(a,new A.bi(b.i("bi<0>"))))},
m8(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
fv(a,b,c){var s=A.pv(b,c)
s.ai(0,a)
return s},
lP(a){var s,r
if(A.mu(a))return"{...}"
s=new A.bP("")
try{r={}
B.a.j($.b1,a)
s.a+="{"
r.a=!0
a.aQ(0,new A.hS(r,s))
s.a+="}"}finally{if(0>=$.b1.length)return A.a($.b1,-1)
$.b1.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
bi:function bi(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
b4:function b4(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
h4:function h4(a){this.a=a
this.c=this.b=null},
bW:function bW(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
C:function C(){},
J:function J(){},
hQ:function hQ(a){this.a=a},
hR:function hR(a){this.a=a},
hS:function hS(a,b){this.a=a
this.b=b},
bM:function bM(){},
eW:function eW(){},
rr(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.aD(r)
q=A.r(String(s),null,null)
throw A.b(q)}q=A.ks(p)
return q},
ks(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.h2(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.ks(a[s])
return a},
qH(a,b,c){var s,r,q,p,o,n=c-b
if(n<=4096)s=$.oR()
else s=new Uint8Array(n)
for(r=a.length,q=0;q<n;++q){p=b+q
if(!(p<r))return A.a(a,p)
o=a[p]
if((o&255)!==o)o=255
s[q]=o}return s},
qG(a,b,c,d){var s=a?$.oQ():$.oP()
if(s==null)return null
if(0===c&&d===b.length)return A.nI(s,b)
return A.nI(s,b.subarray(c,d))},
nI(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
qI(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
h2:function h2(a,b){this.a=a
this.b=b
this.c=null},
jM:function jM(a){this.a=a},
h3:function h3(a){this.a=a},
kk:function kk(){},
kj:function kj(){},
fh:function fh(){},
fk:function fk(){},
ft:function ft(){},
hL:function hL(a){this.a=a},
iv:function iv(){},
kl:function kl(a){this.b=0
this.c=a},
hf:function hf(a){this.a=a
this.b=16
this.c=0},
pj(a){var s=!0
if(typeof a!="number")s=typeof a=="string"
if(s)A.mU(a)},
mU(a){throw A.b(A.fc(a,"object","Expandos are not allowed on strings, numbers, bools, records or null"))},
t8(a,b){var s=A.n8(a,b)
if(s!=null)return s
throw A.b(A.r(a,null,null))},
og(a){var s=A.fD(a)
if(s!=null)return s
throw A.b(A.r("Invalid double",a,null))},
ph(a,b){a=A.ac(a,new Error())
if(a==null)a=A.c_(a)
a.stack=b.E(0)
throw a},
aX(a,b,c,d){var s,r=c?J.lI(a,d):J.lH(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
fw(a,b,c){var s,r=A.h([],c.i("v<0>"))
for(s=J.bo(a);s.u();)B.a.j(r,c.a(s.gD()))
r.$flags=1
return r},
a4(a,b){var s,r
if(Array.isArray(a))return A.h(a.slice(0),b.i("v<0>"))
s=A.h([],b.i("v<0>"))
for(r=J.bo(a);r.u();)B.a.j(s,r.gD())
return s},
cB(a,b){var s=A.fw(a,!1,b)
s.$flags=3
return s},
cb(a,b,c){var s,r
A.aO(b,"start")
s=c-b
if(s<0)throw A.b(A.al(c,b,null,"end",null))
if(s===0)return""
r=A.pW(a,b,c)
return r},
pW(a,b,c){var s=a.length
if(b>=s)return""
return A.pK(a,b,c==null||c>s?s:c)},
fF(a){return new A.fr(a,A.n_(a,!1,!0,!1,!1,""))},
ni(a,b,c){var s=J.bo(b)
if(!s.u())return a
if(c.length===0){do a+=A.K(s.gD())
while(s.u())}else{a+=A.K(s.gD())
while(s.u())a=a+c+A.K(s.gD())}return a},
pV(){return A.cX(new Error())},
lC(a,b,c){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(q.b===b)return q}throw A.b(A.fc(b,"name","No enum value with that name"))},
hD(a){if(typeof a=="number"||A.bm(a)||a==null)return J.bp(a)
if(typeof a=="string")return JSON.stringify(a)
return A.n9(a)},
pi(a,b){A.mq(a,"error",t.K)
A.mq(b,"stackTrace",t.l)
A.ph(a,b)},
fd(a){return new A.dJ(a)},
a2(a,b){return new A.ba(!1,null,b,a)},
fc(a,b,c){return new A.ba(!0,a,b,c)},
hx(a,b,c){return a},
lW(a,b){return new A.el(null,null,!0,a,b,"Value not in range")},
al(a,b,c,d,e){return new A.el(b,c,!0,a,d,"Invalid value")},
b3(a,b,c){if(0>a||a>c)throw A.b(A.al(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.b(A.al(b,a,c,"end",null))
return b}return c},
aO(a,b){if(a<0)throw A.b(A.al(a,0,null,b,null))
return a},
hH(a,b,c,d){return new A.fn(b,!0,a,d,"Index out of range")},
bT(a){return new A.eu(a)},
np(a){return new A.fN(a)},
av(a){return new A.bO(a)},
aM(a){return new A.fi(a)},
r(a,b,c){return new A.bq(a,b,c)},
pm(a,b,c){var s,r
if(A.mu(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.h([],t.s)
B.a.j($.b1,a)
try{A.rk(a,s)}finally{if(0>=$.b1.length)return A.a($.b1,-1)
$.b1.pop()}r=A.ni(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
lG(a,b,c){var s,r
if(A.mu(a))return b+"..."+c
s=new A.bP(b)
B.a.j($.b1,a)
try{r=s
r.a=A.ni(r.a,a,", ")}finally{if(0>=$.b1.length)return A.a($.b1,-1)
$.b1.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
rk(a,b){var s,r,q,p,o,n,m,l=a.gG(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.u())return
s=A.K(l.gD())
B.a.j(b,s)
k+=s.length+2;++j}if(!l.u()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gD();++j
if(!l.u()){if(j<=4){B.a.j(b,A.K(p))
return}r=A.K(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gD();++j
for(;l.u();p=o,o=n){n=l.gD();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.a.j(b,"...")
return}}q=A.K(p)
r=A.K(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.a.j(b,m)
B.a.j(b,q)
B.a.j(b,r)},
n3(a,b,c,d,e){return new A.bB(a,b.i("@<0>").P(c).P(d).P(e).i("bB<1,2,3,4>"))},
cD(a,b,c,d,e,f){var s
if(B.h===c){s=J.a7(a)
b=J.a7(b)
return A.er(A.ao(A.ao($.dH(),s),b))}if(B.h===d){s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
return A.er(A.ao(A.ao(A.ao($.dH(),s),b),c))}if(B.h===e){s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
d=J.a7(d)
return A.er(A.ao(A.ao(A.ao(A.ao($.dH(),s),b),c),d))}if(B.h===f){s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
d=J.a7(d)
e=J.a7(e)
return A.er(A.ao(A.ao(A.ao(A.ao(A.ao($.dH(),s),b),c),d),e))}s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
d=J.a7(d)
e=J.a7(e)
f=J.a7(f)
f=A.er(A.ao(A.ao(A.ao(A.ao(A.ao(A.ao($.dH(),s),b),c),d),e),f))
return f},
eg(a){var s,r,q=$.dH()
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.aa)(a),++r)q=A.ao(q,J.a7(a[r]))
return A.er(q)},
fY:function fY(){},
V:function V(){},
dJ:function dJ(a){this.a=a},
bQ:function bQ(){},
ba:function ba(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
el:function el(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
fn:function fn(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
eu:function eu(a){this.a=a},
fN:function fN(a){this.a=a},
bO:function bO(a){this.a=a},
fi:function fi(a){this.a=a},
fA:function fA(){},
ep:function ep(){},
j2:function j2(a){this.a=a},
bq:function bq(a,b,c){this.a=a
this.b=b
this.c=c},
l:function l(){},
ak:function ak(a,b,c){this.a=a
this.b=b
this.$ti=c},
az:function az(){},
f:function f(){},
hc:function hc(){},
ii:function ii(){this.b=this.a=0},
bP:function bP(a){this.a=a},
fm:function fm(a,b,c){this.a=a
this.b=b
this.$ti=c},
hZ:function hZ(a){this.a=a},
qP(a,b,c){t.k.a(a)
if(A.j(c)>=1)return a.$1(b)
return a.$0()},
cp(a,b,c,d){return d.a(a[b].apply(a,c))},
hr(a,b){var s=new A.Y($.a0,b.i("Y<0>")),r=new A.eA(s,b.i("eA<0>"))
a.then(A.dF(new A.l8(r,b),1),A.dF(new A.l9(r),1))
return s},
l8:function l8(a,b){this.a=a
this.b=b},
l9:function l9(a){this.a=a},
lB(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.b3(b,c,B.c.a3(a.byteLength,s))
return J.oW(B.o.gbd(a),a.byteOffset+b*s,(c-b)*s)},
iu(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.b3(b,c,B.c.a3(a.byteLength,s))
return J.oY(J.p0(a),a.byteOffset+b*s,(c-b)*s)},
mW(a,b,c){var s=a.BYTES_PER_ELEMENT,r=(A.b3(b,c,B.c.a3(a.byteLength,s))-b)*s
if(B.c.aa(r,4)!==0)throw A.b(A.a2(u.i,null))
return J.oX(B.e.gbd(a),a.byteOffset+b*s,B.c.R(r,4))},
fl:function fl(){},
m9(a,b){var s=b>0&&b<=1024?A.aX(b,null,!1,t.l7):null
return new A.h7(a,b,s,b<=0||b>1024?A.A(t.S,t.nS):null)},
d_(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
mN(a,b){return(B.c.fK(a,b)|B.c.ey(a,32-b))>>>0},
hz(a,b,c,d){var s=A.mN(A.d_((a^c)>>>0,2246822519),13),r=A.mN(A.d_((b^d)>>>0,3266489917),17)
s=A.d_(s+r>>>0,668265263)
return new A.D(s,A.d_((r^s>>>16)>>>0,374761393))},
mO(a,b,c){var s=a^c,r=b+A.d_(c,2654435761)>>>0
s=A.d_((s^s>>>15)>>>0,2246822519)
s=(s^s>>>13)>>>0
r=A.d_((r^r>>>16)>>>0,3266489917)
r=(r^r>>>15)>>>0
return new A.D(s,s===0&&r===0?1:r)},
p6(a,b,c){var s,r,q,p,o,n,m,l
for(s=a.length,r=c.$flags|0,q=0,p=0;p<b;++p){if(!(q<s))return A.a(a,q)
o=a[q]
n=q+1
if(!(n<s))return A.a(a,n)
n=a[n]
m=q+2
if(!(m<s))return A.a(a,m)
m=a[m]
l=q+3
if(!(l<s))return A.a(a,l)
l=a[l]
r&2&&A.d(c)
if(!(p<c.length))return A.a(c,p)
c[p]=(o|n<<8|m<<16|l<<24)>>>0
q+=4}},
p7(a,b,c){var s,r,q,p,o,n,m
for(s=a.length,r=c.$flags|0,q=0,p=0;p<b;++p){if(!(p<s))return A.a(a,p)
o=a[p]
r&2&&A.d(c)
n=c.length
if(!(q<n))return A.a(c,q)
c[q]=o
m=q+1
if(!(m<n))return A.a(c,m)
c[m]=o>>>8
m=q+2
if(!(m<n))return A.a(c,m)
c[m]=o>>>16
m=q+3
if(!(m<n))return A.a(c,m)
c[m]=o>>>24
q+=4}},
cO:function cO(a,b){this.a=a
this.b=b},
jX:function jX(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=0},
ek:function ek(a){this.a=a},
cP:function cP(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.w=_.r=null},
h7:function h7(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.z=_.y=_.x=_.f=_.e=0},
hy:function hy(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=4194304
_.d=134217728
_.e=b
_.w=!0
_.y=c
_.z=d
_.as=_.Q=null
_.CW=_.ch=_.ay=_.ax=_.at=0
_.cy=!1
_.fr=_.dy=_.dx=_.db=0
_.fx=e
_.fy=f
_.go=g
_.id=h
_.k1=i
_.k2=j
_.k3=k
_.k4=l
_.p1=_.ok=0},
hP:function hP(a,b){this.a=a
this.b=b
this.c=0},
at(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
cU(a,b){return(B.c.fK(a,b)|B.c.ey(a,32-b))>>>0},
fH(a,b,c){var s,r,q,p,o,n
if(c<=0)return
if(c<=8){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.d(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=0}return}p=$.oz()
s=b+c
for(o=b;o<s;o=n){n=o+16384
B.k.A(a,o,n<s?n:s,p)}},
fG(a,b,c){var s,r,q,p,o,n
if(c<=0)return
if(c<=16){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.d(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=0}return}p=$.oy()
s=b+c
for(o=b;o<s;o=n){n=o+65536
B.o.A(a,o,n<s?n:s,p)}},
nd(a,b,c,d){var s,r,q,p,o,n,m
if(c<=12){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.d(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=d}return}a.$flags&2&&A.d(a)
r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
a[b]=d
p=b+1
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+2
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+3
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+4
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+5
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+6
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+7
if(!(p<r))return A.a(a,p)
a[p]=d
for(o=8;o<c;){n=c-o
m=o<n?o:n
r=b+o
B.k.T(a,r,r+m,a,b)
o+=m}},
nc(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=d&255,h=d>>>8&255,g=d>>>16&255,f=d>>>24&255,e=c<<2>>>0
if(c<=8){s=b+e
for(r=a.$flags|0,q=b;q<s;){r&2&&A.d(a)
p=a.length
if(!(q>=0&&q<p))return A.a(a,q)
a[q]=i
o=q+1
if(!(o<p))return A.a(a,o)
a[o]=h
o=q+2
if(!(o<p))return A.a(a,o)
a[o]=g
o=q+3
if(!(o<p))return A.a(a,o)
a[o]=f
q+=4}return}for(r=a.$flags|0,n=0;n<16;n+=4){p=b+n
r&2&&A.d(a)
o=a.length
if(!(p>=0&&p<o))return A.a(a,p)
a[p]=i
m=p+1
if(!(m<o))return A.a(a,m)
a[m]=h
m=p+2
if(!(m<o))return A.a(a,m)
a[m]=g
p+=3
if(!(p<o))return A.a(a,p)
a[p]=f}for(l=16;l<e;){k=e-l
j=l<k?l:k
r=b+l
B.o.T(a,r,r+j,a,b)
l+=j}},
pP(a,b,c){var s,r,q,p,o,n=c-3
for(s=a.length;b<n;){if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
q=a[q]
p=b+2
if(!(p<s))return A.a(a,p)
p=a[p]
o=b+3
if(!(o<s))return A.a(a,o)
if((r|q|p|a[o])>>>0!==0)break
b+=4}for(;;){if(b<c){if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]===0}else r=!1
if(!r)break;++b}return b},
pO(a,b,c,d){var s,r,q,p=c-3
for(s=a.length;b<p;){if(!(b>=0&&b<s))return A.a(a,b)
r=!0
if(a[b]===d){q=b+1
if(!(q<s))return A.a(a,q)
if(a[q]===d){q=b+2
if(!(q<s))return A.a(a,q)
if(a[q]===d){r=b+3
if(!(r<s))return A.a(a,r)
r=a[r]!==d}}}if(r)break
b+=4}for(;;){if(b<c){if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]===d}else r=!1
if(!r)break;++b}return b},
cE(a,b,c,d,e,f,g,h,i){var s,r,q,p,o,n,m=3266489917,l=(h&65535|(i&65535)<<16)>>>0,k=A.at(A.cU(((2654435761^(d&65535|(e&65535)<<16))>>>0)+A.at(l,m)>>>0,13),668265263),j=A.at(A.cU(((2246822519^(f&65535|(g&65535)<<16))>>>0)+A.at(l,374761393)>>>0,17),2654435761)
if(a!=null&&h>0&&i>0)for(s=a.length,r=0;r<i;++r){q=b+(g+r)*c+f
p=q+h
for(o=q;o<p;++o){if(!(o>=0&&o<s))return A.a(a,o)
n=a[o]
k=A.at(A.cU(k+A.at(n,m)>>>0,17),668265263)
j=A.at(A.cU((j^A.at(n,374761393))>>>0,13),2246822507)}}return A.nb(k,j)},
nb(a,b){var s=3266489917
a=A.at((a^a>>>15)>>>0,2246822519)
a=A.at((a^a>>>13)>>>0,s)
a=(a^a>>>16)>>>0
b=A.at((b^b>>>16)>>>0,s)
b=A.at((b^b>>>13)>>>0,668265263)
b=(b^b>>>15)>>>0
return new A.D(a,a===0&&b===0?1:b)},
pS(b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4=3266489917,b5=c4*c5,b6=c7<b5?c7:b5
if(c8){s=(c4&65535|(c5&65535)<<16)>>>0
r=A.at(A.cU(((2654435761^(c0&65535|(c1&65535)<<16))>>>0)+A.at(s,b4)>>>0,13),668265263)
q=A.at(A.cU(((2246822519^(c2&65535|(c3&65535)<<16))>>>0)+A.at(s,374761393)>>>0,17),2654435761)}else{r=0
q=0}for(p=b7.length,o=c6.length,n=0,m=-1,l=-1,k=0,j=!1,i=0;i<c5;++i){h=b8+(c3+i)*b9+c2
g=h+c4
if(c8)for(f=h;f<g;++f){if(!(f>=0&&f<p))return A.a(b7,f)
e=b7[f]
r=A.at(A.cU(r+A.at(e,b4)>>>0,17),668265263)
q=A.at(A.cU((q^A.at(e,374761393))>>>0,13),2246822507)}if(!j){d={}
j=!0
c=h>=0&&g<=p
d.a=h
for(;;){b=d.a
if(!(b<g)){j=!1
break}A:{if(!(b>=0&&b<p))return A.a(b7,b)
a=b7[b]
if(a===0){a0=c?A.pP(b7,b+1,g):new A.ic(d,g,b7).$0()
b=d.a
a1=a0-b
if(a1<2)a2=m!==2&&a1>=1
else a2=!0
if(a2){if(m===0){if(!(l>=0&&l<o))return A.a(c6,l)
b=c6[l]
c6.$flags&2&&A.d(c6)
c6[l]=b+a1}else{a3=n+1
if(a3>=b6)break
c6.$flags&2&&A.d(c6)
if(!(n>=0&&n<o))return A.a(c6,n)
c6[n]=a1
l=n
n=a3
m=0}d.a=a0
break A}}else{a2=b+2
a4=!1
if(a2<g){a5=b+1
if(!(a5<p))return A.a(b7,a5)
if(b7[a5]===a){if(!(a2<p))return A.a(b7,a2)
a2=b7[a2]===a}else a2=a4}else a2=a4
if(a2){a0=c?A.pO(b7,b+3,g,a):new A.id(d,g,b7,a).$0()
a1=a0-d.a
if(m===1&&k===a){if(!(l>=0&&l<o))return A.a(c6,l)
b=c6[l]
c6.$flags&2&&A.d(c6)
c6[l]=b+a1}else{if(n+2>=b6)break
a3=n+1
c6.$flags&2&&A.d(c6)
if(!(n>=0&&n<o))return A.a(c6,n)
c6[n]=(a1|1073741824)>>>0
a6=a3+1
if(!(a3>=0&&a3<o))return A.a(c6,a3)
c6[a3]=a
k=a
l=n
n=a6
m=1}d.a=a0
break A}}a2=d.a=b+1
for(;a2<g;a2=a9){if(!(a2>=0&&a2<p))return A.a(b7,a2)
a7=b7[a2]
if(a7===0){a4=a2+1
if(a4<g){if(!(a4<p))return A.a(b7,a4)
a4=b7[a4]===0}else a4=!1
if(a4)break}else{a4=a2+2
a5=!1
if(a4<g){a8=a2+1
if(!(a8<p))return A.a(b7,a8)
if(b7[a8]===a7){if(!(a4<p))return A.a(b7,a4)
a4=b7[a4]===a7}else a4=a5}else a4=a5
if(a4)break}a9=a2+1
d.a=a9}b0=a2-b
if(m===2){a3=n+b0
if(a3>=b6)break
if(!(l>=0&&l<o))return A.a(c6,l)
a2=c6[l]
c6.$flags&2&&A.d(c6)
c6[l]=a2+b0
if(b0<=8)for(b1=0;b1<b0;++b1){a2=n+b1
a4=b+b1
if(!(a4>=0&&a4<p))return A.a(b7,a4)
a4=b7[a4]
if(!(a2>=0&&a2<o))return A.a(c6,a2)
c6[a2]=a4}else B.k.T(c6,n,a3,b7,b)
n=a3}else{a2=n+1
a3=a2+b0
if(a3>=b6)break
c6.$flags&2&&A.d(c6)
if(!(n>=0&&n<o))return A.a(c6,n)
c6[n]=(b0|2147483648)>>>0
if(b0<=8)for(b1=0;b1<b0;++b1){a4=a2+b1
a5=b+b1
if(!(a5>=0&&a5<p))return A.a(b7,a5)
a5=b7[a5]
if(!(a4>=0&&a4<o))return A.a(c6,a4)
c6[a4]=a5}else B.k.T(c6,a2,a3,b7,b)
l=n
n=a3
m=2}}}}}b2=c8?A.nb(r,q):B.a6
b3=j||n>=b5?-1:n
return new A.eR(b2.a,b2.b,b3)},
pQ(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5
if(a7<=0||a7>a6.length||a9<0||b1<0||b2<0||b3<=0||b4<=0||b0<b1+b3||a9+(b2+b4-1)*b0+b1+b3>a8.length)return!1
s=b3*b4
r=a9+b2*b0+b1
if(b1===0&&b0===b3){for(q=a6.length,p=!b5,o=0,n=0;o<a7;){m=o+1
if(!(o>=0&&o<q))return A.a(a6,o)
l=a6[o]
k=l>>>30
j=l&1073741823
if(j<=0||j>s-n)return!1
i=r+n
if(k===0){if(p)A.fH(a8,i,j)
o=m}else if(k===1){if(m>=a7)return!1
o=m+1
if(!(m>=0&&m<q))return A.a(a6,m)
A.nd(a8,i,j,a6[m])}else if(k===2){if(j>a7-m)return!1
if(j<=8)for(h=a8.$flags|0,g=0;g<j;++g){f=i+g
e=m+g
if(!(e>=0&&e<q))return A.a(a6,e)
e=a6[e]
h&2&&A.d(a8)
if(!(f>=0&&f<a8.length))return A.a(a8,f)
a8[f]=e}else B.k.T(a8,i,i+j,a6,m)
o=m+j}else return!1
n+=j}return n===s}d=b0-b3
for(q=a6.length,i=r,o=0,c=0,b=0;o<a7;){m=o+1
if(!(o>=0&&o<q))return A.a(a6,o)
l=a6[o]
k=l>>>30
a=l&1073741823
if(a<=0||a>s-c)return!1
if(k===0){c+=a
if(b5){a0=b+a
if(a0<b3){i+=a
b=a0}else{a1=B.c.a3(a0,b3)
a2=a0-a1*b3
i+=a+a1*d
b=a2}}else while(a>0){a3=b3-b
a4=a<a3?a:a3
A.fH(a8,i,a4)
i+=a4
b+=a4
a-=a4
if(b===b3){i+=d
b=0}}o=m}else if(k===1){if(m>=a7)return!1
o=m+1
if(!(m>=0&&m<q))return A.a(a6,m)
a5=a6[m]
c+=a
while(a>0){a3=b3-b
a4=a<a3?a:a3
A.nd(a8,i,a4,a5)
i+=a4
b+=a4
a-=a4
if(b===b3){i+=d
b=0}}}else if(k===2){if(a>a7-m)return!1
c+=a
for(o=m;a>0;){a3=b3-b
a4=a<a3?a:a3
if(a4<=8)for(p=a8.$flags|0,g=0;g<a4;++g){h=i+g
f=o+g
if(!(f>=0&&f<q))return A.a(a6,f)
f=a6[f]
p&2&&A.d(a8)
if(!(h>=0&&h<a8.length))return A.a(a8,h)
a8[h]=f}else B.k.T(a8,i,i+a4,a6,o)
o+=a4
i+=a4
b+=a4
a-=a4
if(b===b3){i+=d
b=0}}}else return!1}return c===s},
pR(a,b,c,d,e,f,g,h,i,j,k,l){if(b<=0||b>a.length||f<0||h<=0||i<=0||e<f+h)return!1
if(d+(g+i-1)*e+f+h<<2>>>0>c.length)return!1
if(j&&l>0)A.fG(c,d<<2>>>0,l)
return A.pN(a,b,c,d,e,f,g,h,i,j||k)},
pT(a,b,c,d,e,f,g,h,i,a0){var s,r,q,p,o,n,m,l,k,j
if(i&&a0>0)A.fG(b,c<<2>>>0,a0)
for(s=a.length,r=b.$flags|0,q=0,p=0;p<h;++p){o=c+(f+p)*d+e<<2>>>0
for(n=0;n<g;++n,q=m){m=q+1
if(!(q>=0&&q<s))return A.a(a,q)
l=a[q]
r&2&&A.d(b)
k=b.length
if(!(o<k))return A.a(b,o)
b[o]=l
j=o+1
if(!(j<k))return A.a(b,j)
b[j]=l>>>8
j=o+2
if(!(j<k))return A.a(b,j)
b[j]=l>>>16
j=o+3
if(!(j<k))return A.a(b,j)
b[j]=l>>>24
o+=4}}},
pN(a8,a9,b0,b1,b2,b3,b4,b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=b5*b6,a7=b1+b4*b2+b3
if(b3===0&&b2===b5){for(s=a8.length,r=!b7,q=b0.$flags|0,p=0,o=0;p<a9;){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
m=a8[p]
l=m>>>30
k=m&1073741823
if(k<=0||k>a6-o)return!1
j=a7+o<<2>>>0
if(l===0){if(r)A.fG(b0,j,k<<2>>>0)
p=n}else if(l===1){if(n>=a9)return!1
p=n+1
if(!(n>=0&&n<s))return A.a(a8,n)
A.nc(b0,j,k,a8[n])}else if(l===2){if(k>a9-n)return!1
i=n+k
for(h=j,p=n;p<i;p=n){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
g=a8[p]
q&2&&A.d(b0)
f=b0.length
if(!(h<f))return A.a(b0,h)
b0[h]=g
e=h+1
if(!(e<f))return A.a(b0,e)
b0[e]=g>>>8
e=h+2
if(!(e<f))return A.a(b0,e)
b0[e]=g>>>16
e=h+3
if(!(e<f))return A.a(b0,e)
b0[e]=g>>>24
h+=4}}else return!1
o+=k}return o===a6}d=b2-b5<<2>>>0
j=a7<<2>>>0
for(s=a8.length,r=b0.$flags|0,p=0,c=0,b=0;p<a9;){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
m=a8[p]
l=m>>>30
a=m&1073741823
if(a<=0||a>a6-c)return!1
if(l===0){c+=a
if(b7){a0=b+a
q=a<<2>>>0
if(a0<b5){j+=q
b=a0}else{a1=B.c.a3(a0,b5)
a2=a0-a1*b5
j+=q+a1*d
b=a2}}else while(a>0){a3=b5-b
a4=a<a3?a:a3
q=a4<<2>>>0
A.fG(b0,j,q)
j+=q
b+=a4
a-=a4
if(b===b5){j+=d
b=0}}p=n}else if(l===1){if(n>=a9)return!1
p=n+1
if(!(n>=0&&n<s))return A.a(a8,n)
a5=a8[n]
c+=a
while(a>0){a3=b5-b
a4=a<a3?a:a3
A.nc(b0,j,a4,a5)
j+=a4<<2>>>0
b+=a4
a-=a4
if(b===b5){j+=d
b=0}}}else if(l===2){if(a>a9-n)return!1
c+=a
for(p=n;a>0;){a3=b5-b
a4=a<a3?a:a3
i=p+a4
for(;p<i;p=n){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
g=a8[p]
r&2&&A.d(b0)
q=b0.length
if(!(j>=0&&j<q))return A.a(b0,j)
b0[j]=g
f=j+1
if(!(f<q))return A.a(b0,f)
b0[f]=g>>>8
f=j+2
if(!(f<q))return A.a(b0,f)
b0[f]=g>>>16
f=j+3
if(!(f<q))return A.a(b0,f)
b0[f]=g>>>24
j+=4}b+=a4
a-=a4
if(b===b5){j+=d
b=0}}}else return!1}return c===a6},
ic:function ic(a,b,c){this.a=a
this.b=b
this.c=c},
id:function id(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bw(a,b,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c
while(a instanceof A.L)a=a.a
if(a instanceof A.M){s=a.c
if((s.y&8)===0){r=a8.f7(b0)
A.bx(s,b,a0,a1,a2,a3,a4,a5,r)
q=r[0]
p=r[1]
o=r[2]
n=r[3]
m=r[4]
l=r[5]}else{l=a5
m=a4
n=a3
o=a2
p=a1
q=a0}for(k=J.ah(a.gaT())-1,s=b0+1,j=t.t,i=t.o,h=t.j,g=t.u;k>=0;--k){f=a.a
A.bw(J.a1(h.b(f)?g.a(f):A.h([j.a(f)],i),k),b,q,p,o,n,m,l,a6,a7,a8,a9,s)}return}if(a instanceof A.b0){e=A.qW(a.a,a.b,b,A.mg(a0,a1,a2,a3,a6),a8,a9,b0)
if(e!=null&&e.r>0)a7.aC(e,a0,a1,a2,a3,a4,a5)
return}if(a instanceof A.aQ){s=a.a
j=s.length
if(j===0)return
i=a.b
if(i===1){for(k=0;k<s.length;++k)A.bw(s[k],b,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0)
return}if(j===1){if(i===3||i===4)return
if(0>=j)return A.a(s,0)
A.bw(s[0],b,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0)
return}if(a.gan())d=a8.jz(a,b,a9,b0)
else{d=a8.eD(b0)
A.nL(a,b,A.mg(a0,a1,a2,a3,a6),d,a8,a9,b0)}if(d.r>0)a7.aC(d,a0,a1,a2,a3,a4,a5)
return}if(a.gan()){a7.aC(a8.dB(a,b),a0,a1,a2,a3,a4,a5)
return}if(a0===1&&a1===0&&a2===0&&a3===1&&a4===0&&a5===0)A.hi(a,b,a6,a7)
else{c=a8.RG
c.l(0)
A.hi(a,b,A.mg(a0,a1,a2,a3,a6),c)
a7.aC(c,a0,a1,a2,a3,a4,a5)}},
mg(a,b,c,d,e){var s=Math.max(a*a+b*b,c*c+d*d)
return s<=1e-12?e:e/s},
nW(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=a.c,i=j.q(b),h=i.length/6|0
if(h===0)return
s=a.d
r=a.e
if(r.length!==0){q=j.b
p=q.a.a
o=q.e
if(!(o>=0&&o<p.length))return A.a(p,o)
if(b<=p[o]){n=B.a.ga_(r).a
s=n}else if(b>=q.gcS()){n=B.a.ga5(r).a
s=n}else{j=j.r
if(!(j<r.length))return A.a(r,j)
m=r[j]
l=m.a
k=m.b
n=l&&k
s=l}}else n=s
A.ok(i,h,s,n,a.f,c,d,e,!1)},
nL(a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6
b0.l(0)
s=a7.a
r=s.length
if(r===0)return
if(0>=r)return A.a(s,0)
r=b3+1
A.bw(s[0],a8,1,0,0,1,0,0,a9,b0,b1,b2,r)
if(s.length===1){s=a7.b
if(s===3||s===4)b0.l(0)
return}q=b1.i8(b3)
p=b1.i9(b3)
o=b1.xr
if(o==null){n=new Float64Array(256)
m=new Float64Array(256)
l=new Float64Array(256)
k=new Float64Array(256)
j=new Float64Array(256)
i=new Float64Array(256)
h=new Float64Array(256)
g=new Float64Array(256)
f=new Int8Array(256)
e=new Uint8Array(256)
d=t.X
c=A.h([],d)
b=A.h([],d)
a=A.h([],t.iA)
a0=t.n
a1=A.h([],a0)
a2=A.h([],a0)
a3=A.h([],a0)
a4=new Int32Array(0)
a5=new Int32Array(0)
o=b1.xr=new A.i1(n,m,l,k,j,i,h,g,f,e,c,b,a,a1,a2,a3,a4,a5,new Int32Array(0),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],t.df),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],d),A.h([],a0),A.h([],a0),A.h([],a0),A.h([],d))}for(n=a7.b,m=n!==3,l=n===4,k=n!==2,j=n===5,a6=1;a6<s.length;++a6){if(b0.r===0)i=!m||l
else i=!1
if(i)break
q.x=q.w=q.r=q.f=0
q.y=!1
A.bw(s[a6],a8,1,0,0,1,0,0,a9,q,b1,b2,r)
p.x=p.w=p.r=p.f=0
p.y=!1
if(!A.rO(b0,q,n,p,o)){if(!k||j)b0.aC(q,1,0,0,1,0,0)
continue}b0.x=b0.w=b0.r=b0.f=0
b0.y=!1
b0.aC(p,1,0,0,1,0,0)}},
hi(a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(a3 instanceof A.bl){a3.kw(a4,a5,a6)
return}if(a3 instanceof A.am){A.nW(a3,a4,a5,a6,null)
return}if(a3 instanceof A.b_){a6.am(!0)
s=a6.gjT()
a3.f3(a4,s,s,new A.kv(a6,a5),a6.gkh())
return}if(a3 instanceof A.aE){r=a3.d.q(a4)
q=a3.e.q(a4)
s=r.length
if(0>=s)return A.a(r,0)
p=r[0]
if(1>=s)return A.a(r,1)
o=r[1]
s=q.length
if(0>=s)return A.a(q,0)
n=q[0]*0.5
if(1>=s)return A.a(q,1)
m=q[1]*0.5
if(a3.b){l=n*0.5522847498307936
k=m*0.5522847498307936
a6.am(!0)
s=o-m
a6.v(p,s)
j=p+l
i=p+n
h=o-k
g=o+k
f=o+m
e=p-l
d=p-n
if(!a3.c){a6.a4(p,s,j,s,i,h,i,o,a5)
a6.a4(i,o,i,g,j,f,p,f,a5)
a6.a4(p,f,e,f,d,g,d,o,a5)
a6.a4(d,o,d,h,e,s,p,s,a5)}else{a6.a4(p,s,e,s,d,h,d,o,a5)
a6.a4(d,o,d,g,e,f,p,f,a5)
a6.a4(p,f,j,f,i,g,i,o,a5)
a6.a4(i,o,i,h,j,s,p,s,a5)}a6.ak()
return}s=a3.f.q(a4)
if(0>=s.length)return A.a(s,0)
c=B.d.I(s[0],0,Math.min(Math.abs(n),Math.abs(m)))
if(c<=0.0001){a6.am(!0)
s=p+n
j=o-m
a6.v(s,j)
i=o+m
h=p-n
if(!a3.c){a6.v(s,i)
a6.v(h,i)
a6.v(h,j)}else{a6.v(h,j)
a6.v(h,i)
a6.v(s,i)}a6.ak()
return}b=c*0.5522847498307936
a6.am(!0)
s=p+n
j=o-m
i=j+c
a6.v(s,i)
h=o+m
g=s-c
f=p-n
e=i-b
d=h-c
a=g+b
a0=f+c
if(!a3.c){a6.v(s,d)
a1=d+b
a6.a4(s,d,s,a1,a,h,g,h,a5)
a6.v(a0,h)
a2=a0-b
a6.a4(a0,h,a2,h,f,a1,f,d,a5)
a6.v(f,i)
a6.a4(f,i,f,e,a2,j,a0,j,a5)
a6.v(g,j)
a6.a4(g,j,a,j,s,e,s,i,a5)}else{a6.a4(s,i,s,e,a,j,g,j,a5)
a6.v(a0,j)
a1=a0-b
a6.a4(a0,j,a1,j,f,e,f,i,a5)
a6.v(f,d)
i=d+b
a6.a4(f,d,f,i,a1,h,a0,h,a5)
a6.v(g,h)
a6.a4(g,h,a,h,s,i,s,d,a5)}a6.ak()}},
qW(a,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=a.a,b=c.length
if(a0>=b)return null
s=a.b.q(a1)
if(0>=s.length)return A.a(s,0)
r=B.d.I(s[0],0,100)/100
s=a.c.q(a1)
if(0>=s.length)return A.a(s,0)
q=B.d.I(s[0],0,100)/100
p=Math.abs(q-r)
if(p<0.000001)return null
if(!(a0<c.length))return A.a(c,a0)
o=c[a0]
n=a3.ic(a4)
s=a4+1
A.bw(o,a1,1,0,0,1,0,0,a2,n,a3,s,a5)
if(p>=0.999999)return n
m=Math.min(r,q)
l=a.d.q(a1)
if(0>=l.length)return A.a(l,0)
k=B.d.aa(m+l[0]/360,1)
j=k+p
if(!a.e){i=A.o4(o,a1,a2,a3,n,s,a5)
h=0}else{g=a3.iR(a4,a,a1,a2)
if(g==null){g=a3.ia(a4,b+1)
g.$flags&2&&A.d(g)
m=g.length
if(0>=m)return A.a(g,0)
g[0]=0
for(f=0,e=0;e<b;){if(!(e<c.length))return A.a(c,e)
l=c[e]
f+=A.o4(l,a1,a2,a3,e===a0?n:null,s,a5);++e
if(!(e<m))return A.a(g,e)
g[e]=f}a3.je(a4,a,a1,a2)}c=g.length
if(!(b<c))return A.a(g,b)
i=g[b]
if(!(a0<c))return A.a(g,a0)
h=g[a0]}d=a3.ib(a4)
c=a3.cB
A.oi(n,k*i-h,Math.min(j,1)*i-h,d,c)
if(j>1)A.oi(n,-h,(j-1)*i-h,d,c)
return d},
o4(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j,i,h
if(a.gan()){s=d.iT(a)
if(s!=null)return s}r=A.bu()
if(e!=null)r.se5(e)
else{r.se5(d.i7(f))
A.bw(a,b,1,0,0,1,0,0,c,r.a7(),d,f,g)}q=0
p=0
for(;;){o=r.b
if(o===r)A.k(A.u(""))
if(!(p<o.r))break
A:{n=o.c
if(!(p<n.length))return A.a(n,p)
m=n[p]
o=o.d
if(!(p<o.length))return A.a(o,p)
l=o[p]
if(l-m<2)break A
for(k=m+1;k<l;++k){o=r.b
if(o===r)A.k(A.u(""))
n=o.a
j=n.length
if(!(k>=0&&k<j))return A.a(n,k)
i=n[k]
h=k-1
if(!(h>=0&&h<j))return A.a(n,h)
n=i-n[h]
o=o.b
j=o.length
if(!(k<j))return A.a(o,k)
i=o[k]
if(!(h<j))return A.a(o,h)
o=i-o[h]
q+=Math.sqrt(n*n+o*o)}o=r.b
if(o===r)A.k(A.u(""))
n=o.e
if(!(p<n.length))return A.a(n,p)
if(n[p]===1){n=o.a
j=n.length
if(!(m>=0&&m<j))return A.a(n,m)
i=n[m]
h=l-1
if(!(h>=0&&h<j))return A.a(n,h)
n=i-n[h]
o=o.b
j=o.length
if(!(m<j))return A.a(o,m)
i=o[m]
if(!(h<j))return A.a(o,h)
o=i-o[h]
q+=Math.sqrt(n*n+o*o)}}++p}if(a.gan()){o=d.cG
o.J(0,a)
if(o.a>=256)o.J(0,new A.aj(o,o.$ti.i("aj<1>")).ga_(0))
n=d.k1
n.toString
o.k(0,a,new A.ax(n,q,t.hN))}return q},
nM(a,b,c,d,e){var s,r,q,p,o,n=b.a,m=n.length,l=b.c
for(s=0,r=0;r<m;++r){q=(r&1)===0?0.01:0.1
if(!(r<n.length))return A.a(n,r)
p=n[r].q(c)
if(0>=p.length)return A.a(p,0)
o=Math.max(q,p[0])
l.$flags&2&&A.d(l)
if(!(r<l.length))return A.a(l,r)
l[r]=o
s+=o}if(s<=0)return
n=b.b.q(c)
if(0>=n.length)return A.a(n,0)
A.rV(a,l,s,n[0],d,e)},
fx(a,b,c,d,e,f){var s=e==null?new A.f():e
return new A.d7(c,s,f,a,b,a.b)},
pz(a,b,c,d,e){var s,r,q,p=null,o=b.c||b.b.gbA()?new A.h6(A.h([],t.hr),A.A(t.ia,t.nC),A.h([],t.s),new A.a_(t.kP)):p,n=b.b,m=A.eD(b,A.nR(e,n))
m.jY(a,o,p)
if(o!=null){o.a!==$&&A.tp()
o.a=m
o.e.l(0)}n=n.gbA()?o.h7(b,e):m
if(!0)s=B.I
else{s=[]
for(r=new A.aW(p,A.Z(null).i("aW<1,2>")).gG(0);r.u();){q=r.d
s.push(new A.dU(q.a,q.b))}s=A.cB(s,t.fn)}return A.fx(n,s,d,e,o,p)},
n1(a,b,c,d,e){var s,r,q,p,o,n,m=null,l=!b.c,k=!l||b.b.gbA()?m:A.rG(a,b)
if(k!=null){if(e==null)return k
return A.fx(k.gbF(),B.I,d,e,m,m)}l=!l||b.b.gbA()
s=A.ry(a)
l=!l&&!s
r=new Float32Array(256)
q=new Float64Array(64)
p=a.length
o=new A.jS(a,p,l,r,q,A.A(t.S,t.K),new DataView(new ArrayBuffer(8)))
if(p>=3&&a[0]===239&&a[1]===187&&a[2]===191)o.d=3
o.F()
n=o.aP(m)
o.F()
l=o.d
if(l!==p)A.k(A.r("Unexpected trailing character at "+l,m,m))
if(!t.P.b(n))A.k(B.ap)
l=$.mH()
l.$ti.i("1?").a(s)
l.a.set(n,s)
return A.pz(n,b,!1,d,e)},
na(a,b){var s,r=a*16777619,q=b.length
for(s=0;s<q;++s)r=(r*16777619^B.d.ga0(b[s]))&1073741823
return r},
mj(a,b,c,d,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Raster output is too small"
if(d<0||a0<0||d>65535||a0>65535)throw A.b(A.a2("Raster dimensions "+d+"x"+a0+" must be in 0..65535",f))
s=d
r=d*a0
if(s>=d)n=a0>0&&s>B.c.a3(c.gt().length,a0)
else n=!0
if(n)throw A.b(A.a2(e,f))
m=s*a0
if(m>c.gt().length)throw A.b(A.a2(e,f))
a1.ay=0/0
a1.at=a
a1.cx=d
a1.cy=a0
a1.ax=null
a1.CW=s
n=a1.a
l=n.c
k=!1
if(l)if(n.b)if(d>0)if(a0>0)if(d<=4096)if(a0<=4096){j=a.c
j===$&&A.I()
if(j>0){k=a.d
k===$&&A.I()
k=k>0}}if(k)if(!n.as&&l){n.as=!0
n.gbz()
n.ax=null}if(n.b)A.cr(c,m)
else A.cc(c.gt(),m)
l=!0
if(d>0)if(a0>0){k=a.c
k===$&&A.I()
if(!(k<=0)){l=a.d
l===$&&A.I()
l=l<=0}}if(l)return
l=a.c
l===$&&A.I()
q=d/l
l=a.d
l===$&&A.I()
p=a0/l
o=a1.k1
a1.k1=a
a1.iA(r)
try{A.kC(a,b,255,c,0,0,s,0,0,d,a0,q,0,0,p,0,0,f,a1,0,!0,n.b)
if(a1.r)a1.iQ()
i=Math.max(r,a1.bT)
a1.bT=0
h=i<=65536&&!n.z
n.z=!1
if(h){if(++a1.cE>=16){a1.cE=0
a1.l6()}}else a1.cE=0}catch(g){a1.br()
throw g}finally{if(a1.r){a1.r=!1
a1.y=null}a1.k1=o
if(o==null)a1.eV()}},
kC(k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7=null
if(l5>=l7||l6>=l8||l0<=0)return
h9=k8.k1
s=h9==null?k8.k1=A.qh(k8):h9
r=s.w
if(r===0)return
q=m9?l1:k7
if((Math.abs(m0)>=1e-9||Math.abs(m1)>=1e-9)&&s.ay.length!==0){p=m6.aD
o=k8.ax
if(o)m6.aD=m6.dq(k8.x.length)
else m6.aD=null
try{n=k8.x
for(m=n.length-1;m>=0;--m){i0=n
i1=m
if(!(i1>=0&&i1<i0.length))return A.a(i0,i1)
l=i0[i1]
if(!l.ch){i0=l
if(!i0.e)i0=(i0.b!=null||i0.f!=null)&&k9>=i0.c&&k9<i0.d
else i0=!1
i0=!i0}else i0=!0
if(i0)continue
A.mi(l,k9,l0,l1,q,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9)}}finally{if(o)--m6.cM
m6.aD=p}return}k=s.a>0
j=k?m6.dq(s.a):k7
i=m6.aD
h=s.db&&k8.ax
g=h?m6.dq(k8.x.length):k7
f=s.x
e=s.y
d=s.z
c=s.Q
b=s.as
a=s.at
a0=s.ax
a1=s.ay
a2=s.ch
a3=s.CW
a4=s.cy
a5=m6.kn
a6=m6.ko
a7=m6.kp
a8=m6.kq
a9=m6.km
try{b0=s.dx.length>=3?s.ku(k9):-1
b1=s.fr
if(b0<0)i2=0
else{i0=s.dy
i1=b0
if(!(i1>=0&&i1<i0.length))return A.a(i0,i1)
i2=i0[i1]}b2=i2
if(b0<0)i3=2
else{i0=s.dy
i1=b0+1
if(!(i1>=0&&i1<i0.length))return A.a(i0,i1)
i3=i0[i1]}b3=i3
for(b4=b2,i0=m7+1;b4<b3;b4+=2){if(b0<0)i4=0
else{i1=b1
i5=b4
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
i4=i1[i5]}b5=i4
if(b0<0)i6=r
else{i1=b1
i5=b4+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
i6=i1[i5]}b6=i6
b7=k9
b8=l0
b9=l0
c0=l5
c1=l6
c2=l7
c3=l8
c4=b5
A:while(c4<b6){i1=f
i5=c4
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c5=i1[i5]
c6=c4*4
switch(c5){case 0:i1=e
i5=c6
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c7=i1[i5]
i1=b7
i5=d
i7=c7
if(!(i7>=0&&i7<i5.length))return A.a(i5,i7)
if(!(i1<i5[i7])){i1=b7
i5=c
i7=c7
if(!(i7>=0&&i7<i5.length))return A.a(i5,i7)
i7=i1>=i5[i7]
i1=i7}else i1=!0
if(i1){i1=e
i5=c6+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c4=i1[i5]
continue A}i1=e
i5=c6+3
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c8=i1[i5]
if((c8&1)!==0){i1=b
i5=c7
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
i5=i1[i5].q(b7)
if(0>=i5.length)return A.a(i5,0)
c9=A.aR(i5[0])
b9=B.c.I(B.d.C(b8*c9/100),0,255)}else{i1=e
i5=c6+2
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
d0=i1[i5]
b9=d0===255?b8:B.c.I(B.d.C(b8*d0/255),0,255)}if(b9===0){i1=e
i5=c6+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c4=i1[i5]
continue A}++c4
break
case 1:i1=e
i5=c6+2
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
d1=i1[i5]
i5=a5
i1=d1
i7=b9
i5.$flags&2&&A.d(i5)
if(!(i1>=0&&i1<64))return A.a(i5,i1)
i5[i1]=i7
i7=a
i1=e
i5=c6
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
i5=i1[i5]
if(!(i5>=0&&i5<i7.length))return A.a(i7,i5)
i5=i7[i5].q(b7)
if(0>=i5.length)return A.a(i5,0)
d2=A.aR(i5[0])
b9=B.c.I(B.d.W(b9*d2/100),0,255)
if(b9===0){i1=a5
i5=d1
if(!(i5>=0&&i5<64))return A.a(i1,i5)
b9=i1[i5]
i5=e
i1=c6+1
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
c4=i5[i1]
continue A}++c4
break
case 2:i1=a5
i5=e
i7=c6
if(!(i7>=0&&i7<i5.length))return A.a(i5,i7)
i7=i5[i7]
if(!(i7>=0&&i7<64))return A.a(i1,i7)
b9=i1[i7];++c4
break
case 3:i1=e
i5=c6+2
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
d3=i1[i5]
if(d3===255)i8=b9
else{i9=b9*d3+128
i8=B.c.O(i9+B.c.O(i9,8),8)}d4=i8
if(d4!==0){i1=e
i5=c6+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
d5=i1[i5]
d6=null
d7=null
d8=null
d9=null
e0=null
e1=null
if(d5<0){d6=l9
d7=m0
d8=m1
d9=m2
e0=m3
e1=m4}else{i1=j
i1.toString
e2=s.ci(d5,k9,l9,m0,m1,m2,m3,m4,i1,a9)
e3=j.a
i1=e3
i5=e2
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
d6=i1[i5]
i5=e3
i1=e2+1
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
d7=i5[i1]
i1=e3
i5=e2+2
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
d8=i1[i5]
i5=e3
i1=e2+3
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
d9=i5[i1]
i1=e3
i5=e2+4
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
e0=i1[i5]
i5=e3
i1=e2+5
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
e1=i5[i1]}if(m8){i1=e
i5=c6+3
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
j0=(i1[i5]&1)!==0}else j0=!1
e4=j0
i1=a2
i5=e
i7=c6
if(!(i7>=0&&i7<i5.length))return A.a(i5,i7)
i7=i5[i7]
if(!(i7>=0&&i7<i1.length))return A.a(i1,i7)
A.o7(i1[i7],b7,d4,l1,l2,l3,l4,c0,c1,c2,c3,d6,d7,d8,d9,e0,e1,m5,m6,e4,m9,0)}++c4
break
case 5:i1=e
i5=c6
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
e5=i1[i5]
e6=e5*6
i5=a0
i1=e6
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
e7=i5[i1]
i1=a0
i5=e6+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
e8=i1[i5]
if(b7<e7||b7>=e8){i1=e
i5=c6+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c4=i1[i5]
continue A}i1=e
i5=c6+3
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
e9=i1[i5]
f0=(e9&1)!==0
f1=e9>>>1&127
f2=e9>>>8
f3=null
if(f0){i1=a1
i5=e5
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
i5=i1[i5].q(b7)
if(0>=i5.length)return A.a(i5,0)
f4=A.aR(i5[0])
f3=B.c.I(B.d.C(b8*f4/100),0,255)}else f3=f2===255?b8:B.c.I(B.d.C(b8*f2/255),0,255)
if(f3===0){i1=e
i5=c6+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c4=i1[i5]
continue A}i1=a0
i5=e6+4
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
f5=i1[i5]
i5=a0
i1=e6+5
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
f6=i5[i1]
i1=e
i5=c6+2
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
f7=i1[i5]
f8=null
f9=null
g0=null
g1=null
if(f7<0){f8=l9
f9=m2
g0=m3
g1=m4}else{i1=j
i1.toString
g2=s.ci(f7,k9,l9,m0,m1,m2,m3,m4,i1,a9)
g3=j.a
i1=g3
i5=g2
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
f8=i1[i5]
i5=g3
i1=g2+3
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
f9=i5[i1]
i1=g3
i5=g2+4
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
g0=i1[i5]
i5=g3
i1=g2+5
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
g1=i5[i1]}i1=f8
if(typeof i1!=="number")return i1.bg()
if(i1>=0)j1=g0
else{i1=f8
if(typeof i1!=="number")return i1.aS()
i5=g0
if(typeof i5!=="number")return A.O(i5)
j1=i1*f5+i5}g4=j1
i1=f8
if(typeof i1!=="number")return i1.bg()
if(i1>=0){i1=f8
if(typeof i1!=="number")return i1.aS()
i5=g0
if(typeof i5!=="number")return A.O(i5)
j2=i1*f5+i5}else j2=g0
g5=j2
i1=f9
if(typeof i1!=="number")return i1.bg()
if(i1>=0)j3=g1
else{i1=f9
if(typeof i1!=="number")return i1.aS()
i5=g1
if(typeof i5!=="number")return A.O(i5)
j3=i1*f6+i5}g6=j3
i1=f9
if(typeof i1!=="number")return i1.bg()
if(i1>=0){i1=f9
if(typeof i1!=="number")return i1.aS()
i5=g1
if(typeof i5!=="number")return A.O(i5)
j4=i1*f6+i5}else j4=g1
g7=j4
g8=A.a6(g4,c0,c2,0)
g9=A.a5(g5,c0,c2,0)
h0=A.a6(g6,c1,c3,0)
h1=A.a5(g7,c1,c3,0)
if(g8>=g9||h0>=h1){i1=e
i5=c6+1
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
c4=i1[i5]
continue A}i1=a6
i5=f1
i7=b7
i1.$flags&2&&A.d(i1)
if(!(i5<32))return A.a(i1,i5)
i1[i5]=i7
i7=a7
i5=f1
i1=b8
i7.$flags&2&&A.d(i7)
if(!(i5<32))return A.a(i7,i5)
i7[i5]=i1
h2=f1*4
i1=a8
i5=h2
i7=c0
i1.$flags&2&&A.d(i1)
if(!(i5<128))return A.a(i1,i5)
i1[i5]=i7
i7=a8
i5=h2+1
i1=c1
i7.$flags&2&&A.d(i7)
if(!(i5<128))return A.a(i7,i5)
i7[i5]=i1
i1=a8
i5=h2+2
i7=c2
i1.$flags&2&&A.d(i1)
if(!(i5<128))return A.a(i1,i5)
i1[i5]=i7
i7=a8
i5=h2+3
i1=c3
i7.$flags&2&&A.d(i7)
if(!(i5<128))return A.a(i7,i5)
i7[i5]=i1
c0=g8
c1=h0
c2=g9
c3=h1
i1=b7
i5=a0
i7=e6+2
if(!(i7>=0&&i7<i5.length))return A.a(i5,i7)
i7=i5[i7]
i5=a0
j5=e6+3
if(!(j5>=0&&j5<i5.length))return A.a(i5,j5)
b7=(i1-i7)*i5[j5]
b8=f3
b9=f3;++c4
break
case 6:i1=e
i5=c6
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
h3=i1[i5]
i5=a6
i1=h3
if(!(i1>=0&&i1<32))return A.a(i5,i1)
b7=i5[i1]
i1=a7
i5=h3
if(!(i5>=0&&i5<32))return A.a(i1,i5)
b8=i1[i5]
b9=b8
h4=h3*4
i5=a8
i1=h4
if(!(i1>=0&&i1<128))return A.a(i5,i1)
c0=i5[i1]
i1=a8
i5=h4+1
if(!(i5>=0&&i5<128))return A.a(i1,i5)
c1=i1[i5]
i5=a8
i1=h4+2
if(!(i1>=0&&i1<128))return A.a(i5,i1)
c2=i5[i1]
i1=a8
i5=h4+3
if(!(i5>=0&&i5<128))return A.a(i1,i5)
c3=i1[i5];++c4
break
case 4:i1=e
i5=c6
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
h5=i1[i5]
i5=a4
i1=h5
if(!(i1>=0&&i1<i5.length))return A.a(i5,i1)
h6=i5[i1]
if(h6>=0){i1=j
i1.toString
h7=s.ci(h6,k9,l9,m0,m1,m2,m3,m4,i1,a9)
h8=j.a
m6.aD=null
i1=a3
i5=h5
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
i5=i1[i5]
i1=b7
i7=b8
j5=c0
j6=c1
j7=c2
j8=c3
j9=h8
k0=h7
if(!(k0>=0&&k0<j9.length))return A.a(j9,k0)
k0=j9[k0]
j9=h8
k1=h7+1
if(!(k1>=0&&k1<j9.length))return A.a(j9,k1)
k1=j9[k1]
j9=h8
k2=h7+2
if(!(k2>=0&&k2<j9.length))return A.a(j9,k2)
k2=j9[k2]
j9=h8
k3=h7+3
if(!(k3>=0&&k3<j9.length))return A.a(j9,k3)
k3=j9[k3]
j9=h8
k4=h7+4
if(!(k4>=0&&k4<j9.length))return A.a(j9,k4)
k4=j9[k4]
j9=h8
k5=h7+5
if(!(k5>=0&&k5<j9.length))return A.a(j9,k5)
k5=j9[k5]
if(m8){j9=s.c
k6=h6
if(!(k6>=0&&k6<j9.length))return A.a(j9,k6)
k6=(j9[k6]&2)!==0
j9=k6}else j9=!1
A.mi(i5,i1,i7,l1,q,l2,l3,l4,j5,j6,j7,j8,k0,k1,k2,k3,k4,k5,m5,m6,i0,j9,m9)}else{if(g!=null){i1=s.cx
i5=h5
if(!(i5>=0&&i5<i1.length))return A.a(i1,i5)
i5=i1[i5]===k8
i1=i5}else i1=!1
m6.aD=i1?g:k7
i5=a3
i7=h5
if(!(i7>=0&&i7<i5.length))return A.a(i5,i7)
A.mi(i5[i7],b7,b8,l1,q,l2,l3,l4,c0,c1,c2,c3,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9)}++c4
break
default:++c4}}}}finally{if(h)--m6.cM
if(k)--m6.cM
m6.aD=i}},
mi(b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1=null
if(!b2.cT(b3))return
if(d1.r&&b5===d1.y)d1.aO()
if(b2.hm(b3,b4)===0)return
s=b2.ay
r=b2.Q
q=b2.y
p=q===2||q===4
o=b2.ax?255:b4
n=s!=null
m=n&&s.cT(b3)&&s.hm(b3,o)>0
if(n&&!m&&!p)return
if(!m){if(r===0)A.cT(b2,b3,b4,b5,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,0,!0,!1,!1,!1,!0)
else{l=b2.aL(b3)
if(l!=null){k=A.a6(A.dA(l,c4,c6,c8),c0,c2,-1)
j=A.a6(A.dB(l,c5,c7,c9),c1,c3,-1)
i=A.a5(A.dy(l,c4,c6,c8),c0,c2,1)
h=A.a5(A.dz(l,c5,c7,c9),c1,c3,1)
g=i-k
f=h-j
if(g>0&&f>0){if(b2.f==null){q=b2.b
e=q==null?b1:q.gez()}else e=b1
q=!1
if(e!=null){n=e.w
if(n!=null){if(b6!=null){q=$.q
q=q!=null&&!n.ge8()}}else q=!0}if(q){A.cT(b2,b3,b4,b5,b7,b8,b9,k,j,i,h,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,r,!0,!1,!1,!1,!0)
return}q=g*f
d=d1.aY(d2*3+2,q)
if(d4)A.cr(d,q)
else A.cc(d.gt(),q)
A.cT(b2,b3,b4,d,k,j,g,k,j,i,h,c4,c5,c6,c7,c8,c9,d0,d1,d2+1,d3,d4,0,!0,!0,!1,!1,!0)
if(!(b6!=null&&A.on(b6,(j-b8)*b9+k-b7,b9,d,g,f,r)))A.nl(b5.gt(),k-b7,j-b8,b9,d.gt(),0,0,g,g,f,r,255)}}}return}c=q===3||q===4
b=b2.aL(b3)
if(b==null)return
a=A.a6(A.dA(b,c4,c6,c8),c0,c2,-1)
a0=A.a6(A.dB(b,c5,c7,c9),c1,c3,-1)
a1=A.a5(A.dy(b,c4,c6,c8),c0,c2,1)
a2=A.a5(A.dz(b,c5,c7,c9),c1,c3,1)
if(a>=a1||a0>=a2)return
a3=s.aL(b3)
if(a3!=null){a4=A.a6(A.dA(a3,c4,c6,c8),a,a1,-1)
a5=A.a6(A.dB(a3,c5,c7,c9),a0,a2,-1)
a6=A.a5(A.dy(a3,c4,c6,c8),a,a1,1)
a7=A.a5(A.dz(a3,c5,c7,c9),a0,a2,1)}else{a7=c1
a6=c0
a5=a7
a4=a6}a8=a4<a6&&a5<a7
if(!p&&!a8)return
if(p&&!a8&&r===0&&d0==null){A.cT(b2,b3,b4,b5,b7,b8,b9,a,a0,a1,a2,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,0,!0,!1,!1,!1,!0)
return}k=p?a:a4
j=p?a0:a5
i=p?a1:a6
h=p?a2:a7
g=i-k
f=h-j
a9=g*f
q=d2*3
d=d1.aY(q,a9)
if(d4)A.cr(d,a9)
else A.cc(d.gt(),a9)
n=d2+1
A.cT(b2,b3,b4,d,k,j,g,k,j,i,h,c4,c5,c6,c7,c8,c9,b1,d1,n,d3,d4,0,!0,!0,!1,!1,!0)
b0=d1.aY(q+1,a9)
if(d4)A.cr(b0,a9)
else A.cc(b0.gt(),a9)
if(a8)A.cT(s,b3,o,b0,k,j,g,a4,a5,a6,a7,c4,c5,c6,c7,c8,c9,b1,d1,n,d3,d4,0,!0,!0,!c,!1,!0)
if(d0!=null)A.rS(b5.gt(),b7,b8,b9,d.gt(),b0.gt(),g,f,k,j,p,c,r,d0)
else if(r===0&&d4&&A.tf(b5,b7,b8,b9,d,b0,g,f,k,j,p,c))++d1.a.y
else A.rR(b5.gt(),b7,b8,b9,d.gt(),b0.gt(),g,f,k,j,p,c,r)},
dA(a,b,c,d){var s=b>=0?a.a:a.c,r=c>=0?a.b:a.d
return b*s+c*r+d},
dy(a,b,c,d){var s=b>=0?a.c:a.a,r=c>=0?a.d:a.b
return b*s+c*r+d},
dB(a,b,c,d){var s=b>=0?a.a:a.c,r=c>=0?a.b:a.d
return b*s+c*r+d},
dz(a,b,c,d){var s=b>=0?a.c:a.a,r=c>=0?a.d:a.b
return b*s+c*r+d},
hn(a,b,c,d){var s=b>=0?a[0]:a[2],r=c>=0?a[1]:a[3]
return b*s+c*r+d},
ho(a,b,c,d){var s=b>=0?a[0]:a[2],r=c>=0?a[1]:a[3]
return b*s+c*r+d},
hl(a,b,c,d){var s=b>=0?a[2]:a[0],r=c>=0?a[3]:a[1]
return b*s+c*r+d},
hm(a,b,c,d){var s=b>=0?a[2]:a[0],r=c>=0?a[3]:a[1]
return b*s+c*r+d},
a6(a,b,c,d){var s,r
if(isNaN(a)||a<=b-d)return b
if(a>=c-d)return c
s=B.d.b3(a)+d
if(s<b)r=b
else r=s>c?c:s
return r},
a5(a,b,c,d){var s,r
if(isNaN(a)||a<=b-d)return b
if(a>=c-d)return c
s=B.d.bO(a)+d
if(s<b)r=b
else r=s>c?c:s
return r},
bx(a,b,c,d,e,f,g,h,i){var s,r,q,p,o,n,m,l,k,j=a.y
if((j&8)!==0){i.$flags&2&&A.d(i)
i[0]=c
i[1]=d
i[2]=e
i[3]=f
i[4]=g
i[5]=h
return}if((j&2)!==0){a.dd(b)
s=a.Q
r=a.as
i.$flags&2&&A.d(i)
i[0]=c
i[1]=d
i[2]=e
i[3]=f
i[4]=g+c*s+e*r
i[5]=h+d*s+f*r
return}q=a.eg(b)
p=q[0]
o=q[1]
n=q[4]
m=q[5]
l=q[12]
k=q[13]
i.$flags&2&&A.d(i)
i[0]=c*p+e*o
i[1]=d*p+f*o
i[2]=c*n+e*m
i[3]=d*n+f*m
i[4]=c*l+e*k+g
i[5]=d*l+f*k+h},
nS(a,b,c,d,e,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h=a.cx,g=h*6,f=a3.b
if(!(h<f.length))return A.a(f,h)
if(f[h]===a3.c)return g
s=a3.a
r=a.db
if(r==null){q=a2
p=a1
o=a0
n=e
m=d
l=c}else{k=A.nS(r,b,c,d,e,a0,a1,a2,a3,a4)
f=s.length
if(!(k<f))return A.a(s,k)
l=s[k]
j=k+1
if(!(j<f))return A.a(s,j)
m=s[j]
j=k+2
if(!(j<f))return A.a(s,j)
n=s[j]
j=k+3
if(!(j<f))return A.a(s,j)
o=s[j]
j=k+4
if(!(j<f))return A.a(s,j)
p=s[j]
j=k+5
if(!(j<f))return A.a(s,j)
q=s[j]}A.bx(a.a,b,l,m,n,o,p,q,a4)
f=a4[0]
s.$flags&2&&A.d(s)
j=s.length
if(!(g<j))return A.a(s,g)
s[g]=f
f=g+1
i=a4[1]
if(!(f<j))return A.a(s,f)
s[f]=i
i=g+2
f=a4[2]
if(!(i<j))return A.a(s,i)
s[i]=f
f=g+3
i=a4[3]
if(!(f<j))return A.a(s,f)
s[f]=i
i=g+4
f=a4[4]
if(!(i<j))return A.a(s,i)
s[i]=f
f=g+5
i=a4[5]
if(!(f<j))return A.a(s,f)
s[f]=i
i=a3.b
f=a3.c
i.$flags&2&&A.d(i)
if(!(h<i.length))return A.a(i,h)
i[h]=f
return g},
cT(m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1,o2,o3,o4,o5,o6,o7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9=null
if(!m0.cT(m1))return
g=o1?m3:l9
f=o6?255:m0.hy(m1,m2)
e=o3?m0.c3(m1):255
if(f===0||e===0)return
if(!o6)d=o5&&f===255&&e===255
else d=!0
c=d?l9:m0.as
if(c!=null){b=m0.aL(m1)
if(b==null)return
d=m7-65537
a=m9+65537
a0=A.a6(A.dA(b,n1,n3,n5),d,a,-1)
a1=m8-65537
a2=n0+65537
a3=A.a6(A.dB(b,n2,n4,n6),a1,a2,-1)
a4=A.a5(A.dy(b,n1,n3,n5),d,a,1)
a5=A.a5(A.dz(b,n2,n4,n6),a1,a2,1)
a6=Math.max(a0,m7)
a7=Math.max(a3,m8)
a8=Math.min(a4,m9)
a9=Math.min(a5,n0)
if(a6>=a8||a7>=a9)return
d=c.a
a=c.b
b0=n1*d+n3*a
b1=n2*d+n4*a
b2=isFinite(b0)?B.d.I(b0,-65537,65537):0
b3=isFinite(b1)?B.d.I(b1,-65537,65537):0
b4=B.d.W(b2*256)
b5=B.d.W(b3*256)
d=-b4
b6=B.c.bC(B.c.O(d,8),32)
a=-b5
b7=B.c.bC(B.c.O(a,8),32)
b8=d&255
b9=a&255
c0=Math.min(a6,a6+b6)
c1=Math.min(a7,a7+b7)
d=b8===0?0:1
c2=Math.max(a8,a8+b6+d)
d=b9===0?0:1
c3=Math.max(a9,a9+b7+d)
c4=Math.min(a6,Math.max(a0,c0))
c5=Math.min(a7,Math.max(a3,c1))
c6=Math.max(a8,Math.min(a4,c2))
c7=Math.max(a9,Math.min(a5,c3))
if(c6-c4>65535){c4=Math.max(c4,a8-65535)
c6=Math.min(c6,c4+65535)}if(c7-c5>65535){c5=Math.max(c5,a9-65535)
c7=Math.min(c7,c5+65535)}if(c4>=0&&c6>65535)c6=65535
if(c5>=0&&c7>65535)c7=65535
if((c6-c4)*(c7-c5)>16777216){c7=a9
c6=a8
c5=a7
c4=a6}s=c4<0?-c4:0
r=c5<0?-c5:0
q=c4+s
p=c5+r
o=c6+s
n=c7+r
m=o4&&n7==null&&s===0&&r===0&&c4===a6&&c5===a7&&c6===a8&&c7===a9
c8=o-q
c9=n-p
l=m?m3:n8.aY(n9*3+2,c8*c9)
k=m?m4:q
j=m?m5:p
d0=m?m4:c4
d1=m?m5:c5
i=m?m6:c8
if(!m){d=c8*c9
if(n8.a.b)A.cr(l,d)
else A.cc(l.gt(),d)}h=n8.aD
n8.aD=null
try{d=m?n9:n9+1
a=m?o1:n8.a.b
A.cT(m0,m1,255,l,k,j,i,q,p,o,n,n1,n2,n3,n4,n5+s,n6+r,l9,n8,d,o0,a,0,!1,!1,!1,!0,!0)}finally{n8.aD=h}d2=A.aK(f*e)
if(!o5)d3=b4===0&&b5===0
else d3=!0
d=!1
if(!d3)if(n7==null)if(o2===0)if(g!=null)if(i===c8)if(d0===c4)if(d1===c5)d=(!m||d2===255)&&A.th(g,(a7-m5)*m6+a6-m4,m6,l,c8,c9,a6-c4,a7-c5,a8-a6,a9-a7,b6,b7,b8,b9,(255-c.dQ(16)<<16|255-c.dQ(8)<<8|255-c.dQ(0))>>>0,d2)
if(d)return
A.rQ(c.c,d2,o2,l.gt(),d0,d1,i,new A.bX([c4,c5,c6,c7]),m3.gt(),m4,m5,m6,new A.bX([a6,a7,a8,a9]),b6,b7,b8,b9,m,d3,n7)
return}d4=o7?m0.at:l9
if(d4==null)d5=l9
else{d6=d4.a.q(m1)
d=d4.b.q(m1)
if(0>=d.length)return A.a(d,0)
d=A.c1(d[0])
a=d6.length
if(0>=a)return A.a(d6,0)
a1=A.c1(d6[0])
if(1>=a)return A.a(d6,1)
a2=A.c1(d6[1])
if(2>=a)return A.a(d6,2)
d5=(d<<24|a1<<16|a2<<8|A.c1(d6[2]))>>>0}d7=o5&&d5!=null&&d5>>>24===255?l9:d5
if(e!==255||d7!=null){d=d7==null
d2=d?e:A.aK((d7>>>24)*e)
if(d2===0)return
b=m0.aL(m1)
if(b==null)return
a6=A.a6(A.dA(b,n1,n3,n5),m7,m9,-1)
a7=A.a6(A.dB(b,n2,n4,n6),m8,n0,-1)
a8=A.a5(A.dy(b,n1,n3,n5),m7,m9,1)
a9=A.a5(A.dz(b,n2,n4,n6),m8,n0,1)
c8=a8-a6
c9=a9-a7
if(c8<=0||c9<=0)return
a=c8*c9
l=n8.aY(n9*3+2,a)
if(o1)A.cr(l,a)
else A.cc(l.gt(),a)
A.cT(m0,m1,m2,l,a6,a7,c8,a6,a7,a8,a9,n1,n2,n3,n4,n5,n6,n7,n8,n9+1,o0,o1,0,!1,!1,o5,!1,!1)
d8=l.gt()
d9=m3.gt()
e0=(a7-m5)*m6+a6-m4
for(a=d9.length,a1=o2===0,a2=d8.length,e1=d9.$flags|0,e2=0;e2<c9;++e2,e0+=m6)for(e3=e2*c8,e4=0;e4<c8;++e4){e5=e3+e4
if(!(e5>=0&&e5<a2))return A.a(d8,e5)
e6=d8[e5]
if(e6===0)continue
if(d)e7=A.P(e6,d2)
else{e8=(e6>>>24)*d2+128
e7=A.P((d7&16777215|4278190080)>>>0,B.c.O(e8+B.c.O(e8,8),8))}e9=e0+e4
if(a1){if(!(e9>=0&&e9<a))return A.a(d9,e9)
e5=A.z(e7,d9[e9])}else{if(!(e9>=0&&e9<a))return A.a(d9,e9)
e5=A.bt(e7,d9[e9],o2)}e1&2&&A.d(d9)
if(!(e9>=0&&e9<a))return A.a(d9,e9)
d9[e9]=e5}return}if(m0.ge7()){f0=m0.db
f1=n8.fO(n9)
if(f0==null)A.bx(m0.a,m1,n1,n2,n3,n4,n5,n6,f1)
else{f2=n8.aD
if(f2!=null){f3=A.nS(f0,m1,n1,n2,n3,n4,n5,n6,f2,f1)
f4=f2.a
d=f4.length
if(!(f3<d))return A.a(f4,f3)
a=f4[f3]
a1=f3+1
if(!(a1<d))return A.a(f4,a1)
a1=f4[a1]
a2=f3+2
if(!(a2<d))return A.a(f4,a2)
a2=f4[a2]
e1=f3+3
if(!(e1<d))return A.a(f4,e1)
e1=f4[e1]
e3=f3+4
if(!(e3<d))return A.a(f4,e3)
e3=f4[e3]
e5=f3+5
if(!(e5<d))return A.a(f4,e5)
A.bx(m0.a,m1,a,a1,a2,e1,e3,f4[e5],f1)}else{for(e6=f0,f5=1;e6!=null;e6=e6.db)++f5
f6=n8.hp
while(f6.length<f5)B.a.j(f6,l9)
f7=f5-1
for(e6=m0;e6!=null;e6=e6.db,f7=f8){f8=f7-1
B.a.k(f6,f7,e6)}for(f9=n6,g0=n5,g1=n4,g2=n3,g3=n2,g4=n1,e9=0;e9<f5;++e9){if(!(e9<f6.length))return A.a(f6,e9)
A.bx(f6[e9].a,m1,g4,g3,g2,g1,g0,f9,f1)
B.a.k(f6,e9,l9)
g4=f1[0]
g3=f1[1]
g2=f1[2]
g1=f1[3]
g0=f1[4]
f9=f1[5]}}}g4=f1[0]
g3=f1[1]
g2=f1[2]
g1=f1[3]
g0=f1[4]
f9=f1[5]}else{f9=n6
g0=n5
g1=n4
g2=n3
g3=n2
g4=n1}g5=o0&&m0.gbX()
g6=m0.z
d=g6!=null
if(d&&m0.ge6()){g7=g5&&m0.gkA()
g8=g7?n8.fH(m0,g4,g3,g2,g1,g0,f9,m7,m8,m9,n0):l9
if(g8==null){g9=n8.i6(n9)
g9.l(0)
A.ru(g6,m1,g4,g3,g2,g1,g0,f9,m7,m8,m9,n0,g9,n8,n9)
if(g7)n8.du(m0,g4,g3,g2,g1,g0,f9,m7,m8,m9,n0,g9)}else g9=g8
if(g9.b===0)return
if(n7!=null){h0=n8.i3(n9)
A.ie(g9,n7,h0)
if(h0.b===0)return
h1=h0}else h1=g9
h2=Math.max(m7,h1.c)
h3=Math.max(m8,h1.d)
h4=Math.min(m9,h1.e)
h5=Math.min(n0,h1.f)
if(h2>=h4||h3>=h5)return}else{h5=n0
h4=m9
h3=m8
h2=m7
h1=n7}h6=m0.b
h7=m0.f
a=h6==null
h8=!1
if(a)if(h7!=null){a1=!(Math.abs(g3)<1e-9&&Math.abs(g2)<1e-9)
h8=a1}h9=!h8&&h1!=null&&d&&m0.ge6()&&m0.iX(m1)
if(h9){c8=h4-h2
d=c8*(h5-h3)
i0=n8.aY(n9*3+2,d)
if(o1)A.cr(i0,d)
else A.cc(i0.gt(),d)
i1=l9
i2=c8
j=h3
k=h2
i3=0}else{i1=h1
i3=o2
i2=m6
j=m5
k=m4
i0=m3}if(!a)A.o6(h6,m1,f,i0,k,j,i2,h2,h3,h4,h5,g4,g3,g2,g1,g0,f9,i1,n8,n9+1,g5,o1,i3)
if(h7!=null){i4=m0.hf(m1)
d=h7.c
d===$&&A.I()
a=h7.d
a===$&&A.I()
i5=h7.ge9()
if(Math.abs(g3)<1e-9&&Math.abs(g2)<1e-9){i6=i5?h7.aL(i4):h7.ghc()
if(i6!=null){i7=i5?1:0
d=-i7
i8=A.a6(A.dA(i6,g4,g2,g0),h2,h4,d)
i9=A.a5(A.dy(i6,g4,g2,g0),h2,h4,i7)
j0=A.a6(A.dB(i6,g3,g1,f9),h3,h5,d)
j1=A.a5(A.dz(i6,g3,g1,f9),h3,h5,i7)
if(i8<i9&&j0<j1)if(!i5)A.kC(h7,i4,f,i0,k,j,i2,i8,j0,i9,j1,g4,g3,g2,g1,g0,f9,i1,n8,n9+1,g5,o1)
else{j2=i9-i8
j3=j1-j0
j4=h9?n9+1:n9
d=j2*j3
j5=n8.aY(j4*3+2,d)
if(o1)A.cr(j5,d)
else A.cc(j5.gt(),d)
A.kC(h7,i4,255,j5,i8,j0,j2,i8,j0,i9,j1,g4,g3,g2,g1,g0,f9,l9,n8,j4+1,g5,o1)
if(i1!=null){j6=j5.gt()
d9=i0.gt()
j7=i1.b*2
j8=i1.a.gt()
for(d=d9.length,a=i3===0,a1=f!==255,a2=j6.length,e1=j8.length,e3=d9.$flags|0,f7=0;f7<j7;f7+=2){if(!(f7<e1))return A.a(j8,f7)
j9=j8[f7]
e5=f7+1
if(!(e5<e1))return A.a(j8,e5)
k0=j8[e5]
e2=j9>>>16
if(e2<j0||e2>=j1)continue
e4=j9&65535
k1=e4<i8?i8:e4
k2=e4+(k0>>>8)
if(k2>i9)k2=i9
if(k1>=k2)continue
k3=(k0&255)+1
k4=(e2-j0)*j2-i8
k5=(e2-j)*i2-k
for(e5=k3===256,k6=k1;k6<k2;++k6){k7=k4+k6
if(!(k7>=0&&k7<a2))return A.a(j6,k7)
e6=j6[k7]
if(e6===0)continue
k8=e5?e6:A.an(e6,k3)
if(a1)k8=A.P(k8,f)
if(k8===0)continue
e9=k5+k6
if(a){if(!(e9>=0&&e9<d))return A.a(d9,e9)
k7=A.z(k8,d9[e9])}else{if(!(e9>=0&&e9<d))return A.a(d9,e9)
k7=A.bt(k8,d9[e9],i3)}e3&2&&A.d(d9)
if(!(e9>=0&&e9<d))return A.a(d9,e9)
d9[e9]=k7}}}else if(!o1||!A.td(i0,(j0-j)*i2+(i8-k),i2,j5,j2,j3,i3,f))A.nl(i0.gt(),i8-k,j0-j,i2,j5.gt(),0,0,j2,j2,j3,i3,f)}}}else{i6=h7.aL(i4)
if(i6!=null){k9=A.a6(A.dA(i6,g4,g2,g0),h2,h4,-1)
l0=A.a6(A.dB(i6,g3,g1,f9),h3,h5,-1)
l1=A.a5(A.dy(i6,g4,g2,g0),h2,h4,1)
l2=A.a5(A.dz(i6,g3,g1,f9),h3,h5,1)
if(k9<l1&&l0<l2){j2=l1-k9
j4=h9?n9+1:n9
a1=j2*(l2-l0)
j5=n8.aY(j4*3+2,a1)
if(o1)A.cr(j5,a1)
else A.cc(j5.gt(),a1)
l3=i5?255:f
l4=i5?f:255
A.kC(h7,i4,l3,j5,k9,l0,j2,k9,l0,l1,l2,g4,g3,g2,g1,g0,f9,l9,n8,j4+1,g5,o1)
a1=n8.p2
a1.l(0)
a1.am(!0)
a1.v(g0,f9)
a2=g4*d
d=g3*d
a1.v(a2+g0,d+f9)
e1=g2*a
a=g1*a
a1.v(a2+e1+g0,d+a+f9)
a1.v(e1+g0,a+f9)
a1.ak()
n8.a.bB(a1,!1,n8.gd4(),k9,l0,l1,l2)
l5=n8.gd4()
if(i1!=null){A.ie(n8.gd4(),i1,n8.gcm())
l5=n8.gcm()}j7=l5.b*2
j8=l5.a.gt()
j6=j5.gt()
d9=i0.gt()
for(d=j6.length,a=d9.length,a1=i3===0,a2=l4!==255,e1=j8.length,e3=d9.$flags|0,f7=0;f7<j7;f7+=2){if(!(f7<e1))return A.a(j8,f7)
j9=j8[f7]
e5=f7+1
if(!(e5<e1))return A.a(j8,e5)
k0=j8[e5]
e2=j9>>>16
e4=j9&65535
l6=k0>>>8
k3=(k0&255)+1
k4=(e2-l0)*j2+(e4-k9)
k5=(e2-j)*i2+(e4-k)
for(e5=k3===256,l7=0;l7<l6;++l7){k7=k4+l7
if(!(k7>=0&&k7<d))return A.a(j6,k7)
e6=j6[k7]
if(e6!==0){k8=e5?e6:A.an(e6,k3)
if(a2)k8=A.P(k8,l4)
if(k8===0)continue
e9=k5+l7
if(a1){if(!(e9>=0&&e9<a))return A.a(d9,e9)
k7=A.z(k8,d9[e9])}else{if(!(e9>=0&&e9<a))return A.a(d9,e9)
k7=A.bt(k8,d9[e9],i3)}e3&2&&A.d(d9)
if(!(e9>=0&&e9<a))return A.a(d9,e9)
d9[e9]=k7}}}}}}}if(h9){j8=h1.a.gt()
j7=h1.b*2
l8=i0.gt()
d9=m3.gt()
for(d=d9.length,a=o2===0,a1=l8.length,a2=j8.length,e1=d9.$flags|0,f7=0;f7<j7;f7+=2){if(!(f7<a2))return A.a(j8,f7)
j9=j8[f7]
e3=f7+1
if(!(e3<a2))return A.a(j8,e3)
k0=j8[e3]
e2=j9>>>16
e4=j9&65535
l6=k0>>>8
k3=(k0&255)+1
k4=(e2-j)*i2+(e4-k)
k5=(e2-m5)*m6+(e4-m4)
for(e3=k3===256,l7=0;l7<l6;++l7){e5=k4+l7
if(!(e5>=0&&e5<a1))return A.a(l8,e5)
e6=l8[e5]
if(e6===0)continue
k8=e3?e6:A.an(e6,k3)
e9=k5+l7
if(a){if(!(e9>=0&&e9<d))return A.a(d9,e9)
e5=A.z(k8,d9[e9])}else{if(!(e9>=0&&e9<d))return A.a(d9,e9)
e5=A.bt(k8,d9[e9],o2)}e1&2&&A.d(d9)
if(!(e9>=0&&e9<d))return A.a(d9,e9)
d9[e9]=e5}}}},
ru(a,b,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=b1.i5(b2),e=Math.max(Math.sqrt(a0*a0+a1*a1),Math.sqrt(a2*a2+a3*a3)),d=e<=0.000001?0.25:B.d.I(0.25/e,0.005,1.5),c=new A.kB(b1.i4(b2),f,b,d*d,a0,a1,a2,a3,a4,a5,b1,a6,a7,a8,a9,d)
if(a.length===1&&B.a.gal(a).gcw())c.$2(B.a.gal(a),b0)
else{s=b1.aU(0)
r=b1.aU(1)
q=b1.aU(2)
for(p=a.length,o=a8-a6,n=!1,m=0;m<a.length;a.length===p||(0,A.aa)(a),++m){l=a[m]
k=l.b
if(k==="n")continue
switch(k){case"s":k=3
break
case"i":k=4
break
case"f":k=5
break
default:k=2
break}c.$2(l,s)
j=l.c.q(b)
if(0>=j.length)return A.a(j,0)
i=B.c.I(B.d.W(A.nQ(j[0])*2.56),0,256)
if(i!==256)s.hO(i)
j=l.d
if(!j)h=!n&&k===3
else h=!0
if(h){if(q.b===0)for(g=a7;g<a9;++g)q.bN(g,a6,o,256)
if(j){s.bk(r)
A.em(q,r,s,3)}}j=!n
if(j&&k!==3)b0.bk(s)
else if(j)A.em(q,s,b0,k)
else{b0.bk(r)
A.em(r,s,b0,k)}n=!0}}},
qX(a,b,c,d,e){var s,r,q,p
for(s=a.r,r=a.e,q=r.$flags|0,p=0;p<s;++p){q&2&&A.d(r)
if(!(p<r.length))return A.a(r,p)
r[p]=1}A.oh(a,Math.abs(b),2,2,4,c,d,e)},
o6(a,b,c,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=a.c,e=f.y
if((e&32)!==0)s=c
else{r=f.e.q(b)
if(0>=r.length)return A.a(r,0)
s=B.c.I(B.d.W(c*A.aR(r[0])/100),0,255)}if(s===0)return
if((e&8)===0){q=b4.fO(b5)
A.bx(f,b,a7,a8,a9,b0,b1,b2,q)
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=q[4]
k=q[5]}else{k=b2
l=b1
m=b0
n=a9
o=a8
p=a7}j=b6&&(e&1)!==0
i=a.gc4()
for(h=i.length-1,e=b5+1;h>=0;--h){if(!(h<i.length))return A.a(i,h)
g=i[h]
if(g instanceof A.M)A.o6(g,b,s,d,a0,a1,a2,a3,a4,a5,a6,p,o,n,m,l,k,b3,b4,e,j,b7,b8)
else if(g instanceof A.ap)A.o7(g,b,s,d,a0,a1,a2,a3,a4,a5,a6,p,o,n,m,l,k,b3,b4,j,b7,b8)}},
o7(f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9=null,f0=f1.c.q(f2)
if(0>=f0.length)return A.a(f0,0)
s=B.c.I(B.d.W(f3*A.aR(f0[0])/100),0,255)
if(s===0)return
f0=g8==null
r=f0&&f1.w==null&&h2===0
q=!1
if(f0){p=f1.w
if(p!=null){if(!p.ge8())if(h2===0)p=$.q!=null
else p=q
else p=q
q=p}}if(g9.r)o=(r||q)&&h1&&f4===g9.y&&f5===0&&f6===0&&f8>=0&&f9>=0&&g0<=g9.Q&&g1<=g9.as
else o=!1
n=!o&&h0&&f1.gea()
f1.gea()
if(n)m=g9.fH(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1)
else m=e9
if(m==null){p=f1.f
if((p&1)===0){if((p&64)===0)f1.dh()
p=(f1.f&256)!==0}else p=!1
if(p){if(g9.r&&f4===g9.y)g9.aO()
l=g9.bw
if(!f1.c2(f2,l,g9.bV))return
k=A.a6(A.hn(l,g2,g4,g6),f8,g0,-2)
j=A.a6(A.ho(l,g3,g5,g7),f9,g1,-2)
i=A.a5(A.hl(l,g2,g4,g6),f8,g0,2)
h=A.a5(A.hm(l,g3,g5,g7),f9,g1,2)
if(k>=i||j>=h)return
m=g9.gbs()
A.mh(f1.gaT(),0,f1.gaT().length,f2,new A.cj([g2,g3,g4,g5,g6,g7]),new A.bX([k,j,i,h]),(f1.f&2)!==0,m,g9,0)}else{g=o&&!n
if(g9.r&&!g&&f4===g9.y)g9.aO()
if(r&&h1&&!n){f=f1.geB()
if(f!=null){l=g9.bw
if(!f1.c2(f2,l,g9.bV))return
e=A.a6(A.hn(l,g2,g4,g6),f8,g0,-2)
d=A.a6(A.ho(l,g3,g5,g7),f9,g1,-2)
c=A.a5(A.hl(l,g2,g4,g6),f8,g0,2)
b=A.a5(A.hm(l,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
a=g9.dB(f,f2)
if(a.r===0)return
a0=A.dw(f1,f2,s)
p=f1.f&2
if(g?g9.fT(a,g2,g3,g4,g5,g6,g7,p!==0,e,d,c,b,a0):g9.a.kV(a,g2,g3,g4,g5,g6,g7,p!==0,e,d,c,b,f4,f5,f6,f7,a0))return
if(g)g9.aO()}}a1=f1.gkg()
p=!1
if(a1!=null)if(r)if(h1)p=!n
if(p){p=a1.c
a2=p.q(f2)
a3=a2.length/6|0
if(a3>=1&&a3<=128&&f1.c2(f2,g9.bw,g9.bV)){l=g9.bw
e=A.a6(A.hn(l,g2,g4,g6),f8,g0,-2)
d=A.a6(A.ho(l,g3,g5,g7),f9,g1,-2)
c=A.a5(A.hl(l,g2,g4,g6),f8,g0,2)
b=A.a5(A.hm(l,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
a4=a1.d
a5=a1.e
if(a5.length!==0){a6=p.b
a7=a6.a.a
a8=a6.e
if(!(a8>=0&&a8<a7.length))return A.a(a7,a8)
if(f2<=a7[a8])a4=B.a.ga_(a5).a
else if(f2>=a6.gcS())a4=B.a.ga5(a5).a
else{p=p.r
if(!(p<a5.length))return A.a(a5,p)
a9=a5[p]
b0=a9.b
a4=a9.a&&b0}}a0=A.dw(f1,f2,s)
p=f1.f&2
if(g?g9.jD(a2,a3,a4,g2,g3,g4,g5,g6,g7,0.0625,p!==0,e,d,c,b,a0):g9.a.dN(a2,a3,a4,g2,g3,g4,g5,g6,g7,0.0625,p!==0,e,d,c,b,f4,f5,f6,f7,a0))return
if(g)g9.aO()}}if((f1.f&1)!==0&&r&&h1&&!n&&g9.a.d){p=f1.d.q(f2)
if(0>=p.length)return A.a(p,0)
b1=p[0]
if(b1<=0)return
b2=g9.bw
if(!f1.c2(f2,b2,g9.bV))return
e=A.a6(A.hn(b2,g2,g4,g6),f8,g0,-2)
d=A.a6(A.ho(b2,g3,g5,g7),f9,g1,-2)
c=A.a5(A.hl(b2,g2,g4,g6),f8,g0,2)
b=A.a5(A.hm(b2,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
b3=Math.max(Math.sqrt(g2*g2+g3*g3),Math.sqrt(g4*g4+g5*g5))
b4=b3<=0.000001?0.25:B.d.I(0.25/b3,0.005,1.5)
b5=f1.gjV()
if(g&&b5!=null){p=b5.c
a2=p.q(f2)
a3=a2.length/6|0
b6=b5.d
a5=b5.e
if(a5.length!==0){a6=p.b
a7=a6.a.a
a8=a6.e
if(!(a8>=0&&a8<a7.length))return A.a(a7,a8)
if(f2<=a7[a8]){a4=B.a.ga_(a5).a
b6=a4}else if(f2>=a6.gcS()){a4=B.a.ga5(a5).a
b6=a4}else{p=p.r
if(!(p<a5.length))return A.a(a5,p)
b7=a5[p]
b8=b7.a
b0=b7.b
a4=b8&&b0
b6=b8}}else a4=b6
if(b6===a4&&a3>=1&&a3<=128){a0=A.dw(f1,f2,s)
p=f1.f
if(g9.jE(a2,a3,a4,b1*0.5,p>>>2&3,p>>>4&3,f1.r,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,a0))return}}if(g)p=f1.gea()
else p=!1
b9=p?g9.jA(f1,b4):e9
p=b9==null
c0=p?e9:b9.c
c1=g9.p2
if(c0==null){c2=b4*b4
c1.l(0)
for(c3=f1.gaN()-1,a5=t.t,a7=t.j,a8=t.u;c3>=0;--c3){c4=f1.a
if(a7.b(c4)){a8.a(c4)
if(!(c3<c4.length))return A.a(c4,c3)
c4=c4[c3]}else a5.a(c4)
A.bw(c4,f2,1,0,0,1,0,0,c2,c1,g9,0,0)}if(c1.r===0)return
c5=f1.x
if(c5!=null){c6=g9.p3
c6.l(0)
A.nM(c1,c5,f2,c6,g9.cB)
if(c6.r===0)return
c1=c6}if(!p)c0=g9.iN(b9,f1,c1,b1*0.5)}a0=A.dw(f1,f2,s)
if(c0!=null)c7=g9.fT(c0,g2,g3,g4,g5,g6,g7,!1,e,d,c,b,a0)
else{p=f1.f
a5=f1.r
a7=b1*0.5
a8=p>>>2
p=p>>>4
c7=g?g9.jH(c1,a7,a8&3,p&3,a5,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,a0):g9.a.hV(c1,a7,a8&3,p&3,a5,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,f4,f5,f6,f7,a0,g9.R8)}if(c7)return
if(g)g9.aO()}if(!A.rt(f1,f2,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g9))return
e=g9.cI
d=g9.cJ
c=g9.cK
b=g9.cL
p=f1.f
c8=(p&1)===0&&(p&2)!==0
if(q&&g){p=f1.w
p.toString
c9=g2*g5-g3*g4
if(Math.abs(c9)<=1e-12)return
d0=1/c9
d1=A.nU(p,f2,g9)
d2=p.d.q(f2)
d3=p.e.q(f2)
a5=d2.length
if(0>=a5)return A.a(d2,0)
a7=d2[0]
if(1>=a5)return A.a(d2,1)
a5=d2[1]
a8=d3.length
if(0>=a8)return A.a(d3,0)
c4=d3[0]
if(1>=a8)return A.a(d3,1)
g9.jF(g9.p4,c8,e,d,c,b,d1,p.c.a!=null,s,p.w,g5*d0,-g3*d0,-g4*d0,g2*d0,(g4*g7-g5*g6)*d0,(g3*g6-g2*g7)*d0,a7,a5,c4,d3[1])
g9.aO()}if(r&&h1){a0=A.dw(f1,f2,s)
p=g9.p4
if(g)d4=g9.jG(p,c8,e,d,c,b,a0)
else{a5=n?g9.gbs():e9
d4=g9.a.kU(p,c8,a5,e,d,c,b,f4,f5,f6,f7,a0)}if(d4){if(n&&g9.gbs().b>0)g9.du(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1,g9.gbs())
return}if(g)g9.aO()}else if(r&&!h1&&!n){a0=A.dw(f1,f2,s)
p=g9.a
a5=f4.gt()
a7=p.ay
p=a7==null?p.ay=A.mX(p.a):a7
if(p.kT(g9.p4,c8,e,d,c,b,a5,f5,f6,f7,a0))return}g9.a.bB(g9.p4,c8,g9.gbs(),e,d,c,b)
m=g9.gbs()}if(n&&m.b>0)g9.du(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1,m)}if(!f0){A.ie(m,g8,g9.gcm())
m=g9.gcm()}if(m.b===0)return
if(g9.r&&f4===g9.y)g9.aO()
d5=h1?f4:e9
d6=f1.w
if(d6==null){a0=A.dw(f1,f2,s)
if(h2===0)A.nm(f4.gt(),f5,f6,f7,m,a0,d5)
else A.q3(f4.gt(),f5,f6,f7,m,a0,h2,d5)}else{c9=g2*g5-g3*g4
if(Math.abs(c9)<=1e-12)return
d0=1/c9
d7=g5*d0
d8=-g3*d0
d9=-g4*d0
e0=g2*d0
e1=(g4*g7-g5*g6)*d0
e2=(g3*g6-g2*g7)*d0
d1=A.nU(d6,f2,g9)
d2=d6.d.q(f2)
d3=d6.e.q(f2)
if(d6.ge8()){f0=d3.length
if(0>=f0)return A.a(d3,0)
p=d3[0]
a5=d2.length
if(0>=a5)return A.a(d2,0)
e3=p-d2[0]
if(1>=f0)return A.a(d3,1)
f0=d3[1]
if(1>=a5)return A.a(d2,1)
e4=f0-d2[1]
e5=d6.kx(f2,e3,e4)
e6=e5!=null
if(e6)A.rZ(f4.gt(),f5,f6,f7,m,d1.gt(),s,h2,new A.cj([d7,d8,d9,e0,e1,e2]),d2[0],d2[1],Math.max(0.001,Math.sqrt(e3*e3+e4*e4)),e5)
e7=e6}else e7=!1
f0=!1
if(!e7)if(d5!=null){p=$.q
if(p!=null){f0=m.a
p=m.b
a5=d6.w
a7=d2.length
if(0>=a7)return A.a(d2,0)
a8=d2[0]
if(1>=a7)return A.a(d2,1)
a7=d2[1]
c4=d3.length
if(0>=c4)return A.a(d3,0)
e8=d3[0]
if(1>=c4)return A.a(d3,1)
e8=A.tg(d5,f5,f6,f7,f0,p,d1,s,h2,a5,d7,d8,d9,e0,e1,e2,a8,a7,e8,d3[1])
f0=e8}}if(!(f0?!0:e7)){f0=d2.length
p=d3.length
if(d6.w){a5=f4.gt()
a7=d1.gt()
if(0>=f0)return A.a(d2,0)
a8=d2[0]
if(1>=f0)return A.a(d2,1)
f0=d2[1]
if(0>=p)return A.a(d3,0)
c4=d3[0]
if(1>=p)return A.a(d3,1)
A.q5(a5,f5,f6,f7,m,a7,s,d7,d8,d9,e0,e1,e2,a8,f0,c4,d3[1])}else{a5=f4.gt()
a7=d1.gt()
if(0>=f0)return A.a(d2,0)
a8=d2[0]
if(1>=f0)return A.a(d2,1)
f0=d2[1]
if(0>=p)return A.a(d3,0)
c4=d3[0]
if(1>=p)return A.a(d3,1)
A.q4(a5,f5,f6,f7,m,a7,s,d7,d8,d9,e0,e1,e2,a8,f0,c4,d3[1])}}}},
cS(a){var s,r,q
t.t.a(a)
A:{if(a instanceof A.aQ){s=a.c
if(s===$){r=a.b!==1||B.a.aX(a.a,A.tj())
a.c!==$&&A.aH()
a.c=r
s=r}q=s
break A}if(a instanceof A.M){if((a.d&1)===0)a.bq()
q=(a.d&4)!==0
break A}if(a instanceof A.L){q=A.cS(a.a)
break A}q=!1
break A}return q},
mh(a,b,c,d,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e
if(c-b===1&&A.cS(J.a1(a,b))){A.hk(J.a1(a,b),d,a0,a1,a2,a3,a4,a5)
return}s=a0.a
r=s[0]
q=s[1]
p=s[2]
o=s[3]
n=s[4]
m=s[5]
l=a4.p4
l.l(0)
for(s=J.B(a),k=b;k<c;++k){j=s.h(a,k)
if(!A.cS(j))A.bw(j,d,r,q,p,o,n,m,0.0625,l,a4,0,0)}if(l.r===0)a3.l(0)
else{i=a1.a
a4.a.bB(l,a2,a3,i[0],i[1],i[2],i[3])}h=a5*2
for(i=a5+1,g=h+1,k=b,f=null,e=null;k<c;++k){j=s.h(a,k)
if(!A.cS(j))continue
if(a3.b===0)A.hk(j,d,a0,a1,a2,a3,a4,i)
else{if(f==null)f=a4.aU(h)
A.hk(j,d,a0,a1,a2,f,a4,i)
if(e==null)e=a4.aU(g)
e.bk(a3)
A.em(e,f,a3,a2?5:2)}}},
hk(a2,a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1={}
a1.a=a4
A:{s=a2 instanceof A.M
r=s?a2:null
if(s){s=a4.a
q=s[0]
p=s[1]
o=s[2]
n=s[3]
m=s[4]
l=s[5]
s=r.c
if((s.y&8)===0){k=a8.f7(a9)
A.bx(s,a3,q,p,o,n,m,l,k)
s=a1.a=new A.cj([k[0],k[1],k[2],k[3],k[4],k[5]])}else s=a4
A.mh(r.gaT(),0,J.ah(r.gaT()),a3,s,a5,a6,a7,a8,a9+1)
break A}s=a2 instanceof A.L
j=s?a2:null
if(s){A.hk(j.a,a3,a4,a5,a6,a7,a8,a9+1)
break A}s=a2 instanceof A.aQ
i=s?a2:null
if(s){h=i.a
s=i.b
if(s===1){A.mh(h,0,h.length,a3,a4,a5,a6,a7,a8,a9+1)
return}g=h.length
if(g===0){a7.l(0)
return}f=new A.kA(a1,a3,a5,a8,a9)
if(0>=g)return A.a(h,0)
f.$2(h[0],a7)
if(h.length===1){if(s===3||s===4)a7.l(0)
return}e=a9*2
d=a8.aU(e)
c=a8.aU(e+1)
for(g=s!==3,b=s===4,a=1;a<h.length;++a){if(a7.b===0)a0=!g||b
else a0=!1
if(a0)return
f.$2(h[a],c)
d.bk(a7)
A.em(d,c,a7,s)}break A}throw A.b(A.av("Expected a boolean path"))}},
rt(a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4
if((a5.f&1)!==0){s=a5.d.q(a6)
if(0>=s.length)return A.a(s,0)
r=s[0]
if(r<=0)return!1}else r=0
q=b7.bw
if(!a5.c2(a6,q,b7.bV))return!1
p=A.a6(A.hn(q,b1,b3,b5),a7,a9,-2)
o=A.a6(A.ho(q,b2,b4,b6),a8,b0,-2)
n=A.a5(A.hl(q,b1,b3,b5),a7,a9,2)
m=A.a5(A.hm(q,b2,b4,b6),a8,b0,2)
if(p>=n||o>=m)return!1
l=a5.geB()
if(l!=null){k=b7.dB(l,a6)
if(k.r===0)return!1
s=b7.p4
s.l(0)
s.aC(k,b1,b2,b3,b4,b5,b6)
b7.cI=p
b7.cJ=o
b7.cK=n
b7.cL=m
return!0}if((a5.f&1)===0&&a5.x==null&&a5.gaN()===1){j=a5.cY(0)
while(j instanceof A.L)j=j.a
if(j instanceof A.am&&!j.gL()){i=b7.p4
i.l(0)
A.nW(j,a6,0.0625,i,new A.cj([b1,b2,b3,b4,b5,b6]));++b7.a.w
if(i.r===0)return!1
b7.cI=p
b7.cJ=o
b7.cK=n
b7.cL=m
return!0}}h=Math.max(Math.sqrt(b1*b1+b2*b2),Math.sqrt(b3*b3+b4*b4))
g=h<=0.000001?0.25:B.d.I(0.25/h,0.005,1.5)
f=g*g
e=b7.p2
e.l(0)
for(d=a5.gaN()-1,s=t.t,c=t.j,b=t.u;d>=0;--d){a=a5.a
if(c.b(a)){b.a(a)
if(!(d<a.length))return A.a(a,d)
a=a[d]}else s.a(a)
A.bw(a,a6,1,0,0,1,0,0,f,e,b7,0,0)}if(e.r===0)return!1
a0=a5.x
if(a0!=null){a1=b7.p3
a1.l(0)
A.nM(e,a0,a6,a1,b7.cB)
if(a1.r===0)return!1
a2=a1}else a2=e
if((a5.f&1)!==0){a3=b7.R8
a3.l(0)
s=a5.f
A.oh(a2,r*0.5,s>>>2&3,s>>>4&3,a5.r,g,a3,b7.gdC())
if(a3.r===0)return!1
a2=a3}a4=b7.p4
a4.l(0)
a4.aC(a2,b1,b2,b3,b4,b5,b6)
b7.cI=p
b7.cJ=o
b7.cK=n
b7.cL=m
return!0},
dw(a,b,c){var s,r,q=a.b.q(b),p=q.length
if(0>=p)return A.a(q,0)
s=A.c1(q[0])
if(1>=p)return A.a(q,1)
r=A.c1(q[1])
if(2>=p)return A.a(q,2)
return A.nn(c,s,r,A.c1(q[2]))},
nU(a,b,c){var s,r,q,p,o,n,m,l=a.c
if(l.a!=null){s=c.e4
r=s.h(0,a)
if(r!=null)return r.b
if(s.a>=256){if(c.r)c.aO()
c.br()
s.J(0,new A.aj(s,s.$ti.i("aj<1>")).ga_(0)).b.V()}q=A.hX(1024)
p=c.k1
p.toString
s.k(0,a,new A.ax(p,q,t.oU))
A.nV(a,l.q(b),q.gt())
return q}o=l.q(b)
l=a.a
n=c.iS(l,o)
if(n!=null)return n
if(c.bU>=128)c.fD()
q=A.hX(1024)
m=A.na(l,o)
s=c.cH
p=s.h(0,m)
if(p==null){p=A.h([],t.dq)
s.k(0,m,p)
s=p}else s=p
p=c.k1
p.toString
J.mJ(s,new A.cI(p,l,new Float32Array(A.aq(o)),q));++c.bU
A.nV(a,o,q.gt())
return q},
nV(c9,d0,d1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=c9.a,c7=c9.x,c8=c9.y
for(s=d0.length,r=c8.length,q=0;q<c6;++q){p=4*q
o=3*q
n=p+1
if(!(n<s))return A.a(d0,n)
n=A.m2(d0[n])
c7.$flags&2&&A.d(c7)
m=c7.length
if(!(o<m))return A.a(c7,o)
c7[o]=n
n=o+1
l=p+2
if(!(l<s))return A.a(d0,l)
l=A.m2(d0[l])
c7.$flags&2&&A.d(c7)
if(!(n<m))return A.a(c7,n)
c7[n]=l
l=o+2
n=p+3
if(!(n<s))return A.a(d0,n)
n=A.m2(d0[n])
c7.$flags&2&&A.d(c7)
if(!(l<m))return A.a(c7,l)
c7[l]=n
if(!(p<s))return A.a(d0,p)
k=d0[p]
if(k<=0)j=0
else j=k>=1?1:k
if(q>0){n=q-1
if(!(n<r))return A.a(c8,n)
n=j<c8[n]}else n=!1
if(n){n=q-1
if(!(n>=0&&n<r))return A.a(c8,n)
n=c8[n]}else n=j
c8.$flags&2&&A.d(c8)
if(!(q<r))return A.a(c8,q)
c8[q]=n}if(c9.b===0){for(s=d1.$flags|0,i=c6-1,n=c7.length,h=0,g=-1,f=-1,e=0,d=0,c=0,b=0,a=0,a0=0,a1=0,a2=0,a3=0;a3<1024;++a3){a4=a3*0.0009775171065493646
for(;;){if(h<i){m=h+1
if(!(m>=0&&m<r))return A.a(c8,m)
m=c8[m]<=a4}else m=!1
if(!m)break;++h}if(h===0)a5=0
else{if(!(h>=0&&h<r))return A.a(c8,h)
a5=a4<c8[h]?h-1:h}a6=a5+1
a6=a6<c6?a6:i
if(a5!==g||a6!==f){if(!(a5>=0&&a5<r))return A.a(c8,a5)
e=c8[a5]
if(!(a6>=0&&a6<r))return A.a(c8,a6)
a7=c8[a6]-e
d=a7<=1e-12?0:1/a7
a8=a5*3
a9=a6*3
if(!(a8>=0&&a8<n))return A.a(c7,a8)
c=c7[a8]
m=a8+1
if(!(m<n))return A.a(c7,m)
b=c7[m]
m=a8+2
if(!(m<n))return A.a(c7,m)
a=c7[m]
if(!(a9>=0&&a9<n))return A.a(c7,a9)
a0=c7[a9]-c
m=a9+1
if(!(m<n))return A.a(c7,m)
a1=c7[m]-b
m=a9+2
if(!(m<n))return A.a(c7,m)
a2=c7[m]-a
f=a6
g=a5}b0=d===0?0:(a4-e)*d
if(b0<=0)b1=0
else b1=b0>=1?1:b0
b2=c+a0*b1
b3=b+a1*b1
b4=a+a2*b1
if(b2<=0)b5=0
else b5=b2>=1?255:B.d.C(b2*255+0.5)
if(b3<=0)b6=0
else b6=b3>=1?255:B.d.C(b3*255+0.5)
if(b4<=0)b7=0
else b7=b4>=1?255:B.d.C(b4*255+0.5)
s&2&&A.d(d1)
if(!(a3<d1.length))return A.a(d1,a3)
d1[a3]=(b5<<16|b6<<8|b7|4278190080)>>>0}return}b8=c6*4
b9=b8+2
for(i=c6-1,n=c7.length,m=s-1,l=b8+1,h=0,g=-1,f=-1,e=0,d=0,c=0,b=0,a=0,a0=0,a1=0,a2=0,a3=0;a3<1024;++a3){a4=a3*0.0009775171065493646
for(;;){if(h<i){c0=h+1
if(!(c0>=0&&c0<r))return A.a(c8,c0)
c0=c8[c0]<=a4}else c0=!1
if(!c0)break;++h}if(h===0)a5=0
else{if(!(h>=0&&h<r))return A.a(c8,h)
a5=a4<c8[h]?h-1:h}a6=a5+1
a6=a6<c6?a6:i
if(a5!==g||a6!==f){if(!(a5>=0&&a5<r))return A.a(c8,a5)
e=c8[a5]
if(!(a6>=0&&a6<r))return A.a(c8,a6)
a7=c8[a6]-e
d=a7<=1e-12?0:1/a7
a8=a5*3
a9=a6*3
if(!(a8>=0&&a8<n))return A.a(c7,a8)
c=c7[a8]
c0=a8+1
if(!(c0<n))return A.a(c7,c0)
b=c7[c0]
c0=a8+2
if(!(c0<n))return A.a(c7,c0)
a=c7[c0]
if(!(a9>=0&&a9<n))return A.a(c7,a9)
a0=c7[a9]-c
c0=a9+1
if(!(c0<n))return A.a(c7,c0)
a1=c7[c0]-b
c0=a9+2
if(!(c0<n))return A.a(c7,c0)
a2=c7[c0]-a
f=a6
g=a5}b0=d===0?0:(a4-e)*d
if(b0<=0)b1=0
else b1=b0>=1?1:b0
b2=c+a0*b1
b3=b+a1*b1
b4=a+a2*b1
if(!(b8>=0&&b8<s))return A.a(d0,b8)
if(a4<=d0[b8]){if(!(l>=0&&l<s))return A.a(d0,l)
c1=d0[l]}else{for(;;){if(b9<s){if(!(b9>=0))return A.a(d0,b9)
c0=d0[b9]<a4}else c0=!1
if(!c0)break
b9+=2}if(b9>=s){if(!(m>=0))return A.a(d0,m)
c1=d0[m]}else{if(!(b9>=0))return A.a(d0,b9)
c0=d0[b9]
c2=b9-2
if(!(c2>=0))return A.a(d0,c2)
c2=d0[c2]
c3=c0-c2
c4=c3===0?0:(a4-c2)/c3
c0=b9-1
if(!(c0>=0))return A.a(d0,c0)
c0=d0[c0]
c2=b9+1
if(!(c2<s))return A.a(d0,c2)
c1=c0+(d0[c2]-c0)*c4}}if(c1<=0)c5=0
else c5=c1>=1?255:B.d.C(c1*255+0.5)
if(b2<=0)b5=0
else b5=b2>=1?255:B.d.C(b2*255+0.5)
if(b3<=0)b6=0
else b6=b3>=1?255:B.d.C(b3*255+0.5)
if(b4<=0)b7=0
else b7=b4>=1?255:B.d.C(b4*255+0.5)
c0=A.nn(c5,b5,b6,b7)
d1.$flags&2&&A.d(d1)
if(!(a3<d1.length))return A.a(d1,a3)
d1[a3]=c0}},
nR(a,b){var s,r,q,p,o,n,m=a==null?null:a.a
if(m==null)m=B.t
s=b.b
r=s.length
if(r===0)return m
q=A.fv(m,t.N,t.A)
for(p=0;p<r;++p){o=s[p]
n=o.a
if(n.a===B.y&&o.b===B.n)q.k(0,B.a.gal(n.b),A.o8(o))}return q},
o1(a){var s,r,q,p=a.h(0,"ty"),o=a.h(0,"mn")
A:{s=21===p
if(s){r="ADBE Fill"===o
q=o}else{q=null
r=!1}if(r){r=B.ab
break A}if(28===p){if(s)r=q
else{r=o
q=r
s=!0}r="ADBE Set Matte3"===r}else r=!1
if(r){r=B.bU
break A}if(5===p)r="ADBE Layer Control"===(s?q:o)
else r=!1
if(r){r=B.ac
break A}r=null
break A}return r},
ns(a){var s,r,q=A.h([],t.fa),p=t.mr,o=A.h([],p),n=A.h([],t.aQ)
p=A.h([],p)
s=$.ov()
r=$.mA()
return new A.jN(new A.e0(s,r,$.ow(),r,a),q,o,n,p)},
k3(){return new A.h8(A.A(t.S,t.K),new Float32Array(1))},
eD(a,b){return new A.bf(b,a,A.h([],t.E))},
nq(a){var s=A.bu()
s.se5(new A.iW(new A.b4(t.gF),s,new A.iX(s)))
s.a7().$1(a)},
qh(d9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=t.X,b4=A.h([],b3),b5=A.h([],b3),b6=A.h([],b3),b7=t.n,b8=A.h([],b7),b9=A.h([],t.jf),c0=A.h([1,0],b7),c1=new Float64Array(6),c2=A.h([],b3),c3=A.h([],b3),c4=A.h([],b7),c5=A.h([],b7),c6=t.gP,c7=A.h([],c6),c8=A.h([],t.d),c9=A.h([],b7),d0=A.h([],c6),d1=A.h([],t.ml),d2=A.h([],t.E),d3=A.h([],t.dz),d4=A.h([],b3),d5=A.h([],b7),d6=A.h([],b7),d7=A.h([],b3),d8=A.h([],b3)
new A.j8(b5,b8,c1,new A.j7(b4,b5,b6,b8,b9),new A.jd(),new A.j5(b4,b5,b6,b8,b9),c8,new A.jc(c2,c3),d1,new A.je(c3),c2,c4,c5,c7,c3,d5,d6,d7,d8,new A.j6(c0),d0,c9,d2,d3,d4).$8(d9,-1,!0,0,1,0,0,!0)
s=new Float64Array(0)
r=new Int32Array(0)
q=new Int32Array(0)
if(d5.length>=24){b7=d9.f
b7===$&&A.I()
c6=d9.e
c6===$&&A.I()
c6=b7>c6
b7=c6}else b7=!1
if(b7){b7=d9.e
b7===$&&A.I()
c6=d9.f
c6===$&&A.I()
p=A.py([b7,c6],t.i)
for(o=0;o<d5.length;++o){n=d5[o]
if(!(o<d6.length))return A.a(d6,o)
m=d6[o]
if(n>b7&&n<c6)p.j(0,n)
if(m>b7&&m<c6)p.j(0,m)}b7=p.a
if(b7>=3&&b7<=513){l=A.a4(p,p.$ti.c)
B.a.eA(l)
k=l.length-1
b7=k+1
j=new Int32Array(b7)
i=A.h([],b3)
for(h=0;h<k;h=g){b3=i.length
j.$flags&2&&A.d(j)
if(!(h<b7))return A.a(j,h)
j[h]=b3
b3=l.length
if(!(h<b3))return A.a(l,h)
c6=l[h]
g=h+1
if(!(g<b3))return A.a(l,g)
f=(c6+l[g])*0.5
for(o=0;o<d5.length;++o){if(f>=d5[o]){if(!(o<d6.length))return A.a(d6,o)
b3=f<d6[o]}else b3=!1
if(b3){if(!(o<d7.length))return A.a(d7,o)
e=d7[o]
if(!(o<d8.length))return A.a(d8,o)
d=d8[o]
if(i.length>j[h]&&B.a.ga5(i)===e)B.a.k(i,i.length-1,d)
else{B.a.j(i,e)
B.a.j(i,d)}}}}b3=i.length
j.$flags&2&&A.d(j)
if(!(k>=0&&k<b7))return A.a(j,k)
j[k]=b3
s=new Float64Array(A.aq(l))
q=new Int32Array(A.aq(i))
r=j}}b3=b4.length
b7=new Int32Array(A.aq(b4))
c6=new Uint8Array(A.aq(b5))
c=new Uint16Array(A.aq(b6))
b=new Float64Array(A.aq(b8))
a=A.a4(b9,t.iw)
a.$flags=1
a0=new Float64Array(A.aq(c0))
a1=c2.length
a2=new Uint8Array(A.aq(c2))
a3=new Int32Array(A.aq(c3))
a4=new Float64Array(A.aq(c4))
a5=new Float64Array(A.aq(c5))
a6=t.mc
a7=A.a4(c7,a6)
a7.$flags=1
a8=A.a4(c8,t.A)
a8.$flags=1
a9=new Float64Array(A.aq(c9))
a6=A.a4(d0,a6)
a6.$flags=1
b0=A.a4(d1,t.r)
b0.$flags=1
b1=A.a4(d2,t.C)
b1.$flags=1
b2=A.a4(d3,t.c)
b2.$flags=1
return new A.j4(b3,b7,c6,c,b,a,a0,a1,a2,a3,a4,a5,a7,a8,a9,a6,b0,b1,b2,new Int32Array(A.aq(d4)),d2.length!==0,s,r,q)},
o2(a,b,c){var s,r,q,p,o,n,m=b+c*4
for(s=a.length,r=a.$flags|0,q=b;q<m;q+=4){p=q+1
if(!(p>=0&&p<s))return A.a(a,p)
o=a[p]
n=$.lv()
o=B.d.W(B.d.I(o,0,1)*255)
if(!(o>=0&&o<256))return A.a(n,o)
o=n[o]
r&2&&A.d(a)
a[p]=o
o=q+2
if(!(o>=0&&o<s))return A.a(a,o)
p=B.d.W(B.d.I(a[o],0,1)*255)
if(!(p>=0&&p<256))return A.a(n,p)
a[o]=n[p]
p=q+3
if(!(p>=0&&p<s))return A.a(a,p)
o=B.d.W(B.d.I(a[p],0,1)*255)
if(!(o>=0&&o<256))return A.a(n,o)
a[p]=n[o]}},
m6(a,b,c,d,e,f,g){var s=a*4,r=Math.max(0,B.c.R(b.gbD()-s,2)),q=new Float32Array(a*3),p=new Float64Array(a),o=Math.max(0,B.c.R(b.gbD()-s,2))
new Float64Array(o)
o=Math.max(2,a+Math.max(0,B.c.R(b.gbD()-s,2)))
new Float64Array(o)
s=Math.max(2,a+Math.max(0,B.c.R(b.gbD()-s,2)))
new Uint32Array(s)
return new A.bV(a,r,b,c,d,f,g,e,q,p)},
nB(a,b,c,d,e){return new A.bv(a,b,c,d,e,A.A(t.S,t.p3))},
m4(a,b){var s=a.length
return new A.dh(a,b,new Float64Array(s))},
qt(a,b){var s,r,q,p,o,n,m,l,k
for(s=J.B(b),r=a.length,q=0,p=0,o=-1,n=0;p<s.gm(b);){m=q<r
if(m){if(!(q>=0))return A.a(a,q)
l=a[q]==="**"}else l=!1
if(l){k=q+1
n=p
o=q
q=k}else{if(m){if(!(q>=0))return A.a(a,q)
m=a[q]
m=m==="*"||m===s.h(b,p)}else m=!1
if(m){++q;++p}else{if(o>=0){q=o+1;++n}else return!1
p=n}}}for(;;){if(q<r){if(!(q>=0))return A.a(a,q)
s=a[q]==="**"}else s=!1
if(!s)break;++q}return q===r},
o8(a){var s,r,q,p,o,n,m,l,k,j,i=a.b,h=i===B.n,g=i===B.B||i===B.w,f=new A.kD(h,a,g,i===B.r||i===B.w?100:1)
i=a.e
s=i.length
if(s<2)return A.m1(f.$1(0),h)
r=f.$1(0)
q=J.B(r)
p=s*q.gm(r)
o=new Float32Array(p)
n=new Int32Array(s)
for(m=a.f,l=m.length,k=0;k<s;++k){B.e.hP(o,k*q.gm(r),f.$1(k))
if(!(k<l))return A.a(m,k)
j=m[k]?1:0
if(!(k<s))return A.a(n,k)
n[k]=j|8}i=new Float64Array(A.aq(i))
s=q.gm(r)
q=q.gm(r)
m=$.ht()
l=$.mA()
return new A.F(null,A.hN(new A.e0(i,o,n,l,m),!0,i.length,null,0,!1,q,-1,0,p,0,null,s),!1,h)},
o3(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d=a.b
if(d==null){s=a.a
s.toString
r=new Float32Array(A.aq(s))
b.$2(r,0)
return new A.F(r,e,!1,a.f)}s=d.a
q=s.b
p=d.f
o=d.r
r=B.e.d_(q,p,p+o)
for(q=r.length,p=d.d,n=0;n<q;n+=p)b.$2(r,n)
if(q!==o)A.k(A.a2("Invalid sample count",e))
q=s.a
m=s.c
l=s.d
s=s.e
k=d.b
j=d.c
i=d.e
h=d.w
g=d.x
f=d.y
return new A.F(e,A.hN(new A.e0(q,r,m,l,s),(f&1)!==0,k,e,h,(f&4)!==0,p,g,i,o,0,e,j),a.c,a.f)},
r3(a,b,c){var s,r,q,p,o,n,m,l,k,j=c.length
if(j!==b)throw A.b(A.a2("Expected "+b+" gradient colors",null))
s=b*3
r=new Float32Array(s)
for(q=0;q<b;++q){if(!(q<j))return A.a(c,q)
p=A.j(c[q])
for(o=q*3,n=0;n<3;++n){m=o+n
l=B.c.hR(p,16-8*n)
k=$.lv()
l=B.d.W(B.d.I((l&255)/255,0,1)*255)
if(!(l>=0&&l<256))return A.a(k,l)
l=k[l]
if(!(m<s))return A.a(r,m)
r[m]=l}}return A.o3(a,new A.kw(b,r))},
dC(a,b){var s,r,q,p,o
if(a==null)return b
if(b==null)return a
s=a.a
r=b.a
s=s<r?s:r
r=a.b
q=b.b
r=r<q?r:q
q=a.c
p=b.c
q=q>p?q:p
p=a.d
o=b.d
return new A.aZ(s,r,q,p>o?p:o)},
nQ(a){if(isNaN(a)||a<=0)return 0
if(a>=100)return 100
return a},
aR(a){if(isNaN(a)||a<=0)return 0
if(a>=100)return 100
return B.d.W(a)},
c1(a){if(isNaN(a)||a<=0)return 0
if(a>=1)return 255
return B.d.C(a*255+0.5)},
hd(a,b,c,d,e,f,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=!1
if(a.a!=null)if(b.a!=null){if(c.a!=null)if(d.a!=null){s=a1==null?h:a1.a!=null
if(s!==!1){s=a2==null?h:a2.a!=null
if(s!==!1){s=f==null?h:f.a!=null
if(s!==!1){s=a0==null?h:a0.a!=null
s=s!==!1}else s=g}else s=g}else s=g}else s=g
else s=g
g=s}r=A.bZ(d,0)&&A.bZ(a1,0)
q=r&&A.f2(c,100,100)
p=!1
if(q)if(A.f2(a,0,0)){if(f==null&&a0==null)s=A.f2(b,0,0)
else s=A.bZ(f,0)&&A.bZ(a0,0)
p=s}o=g&&e.a!=null
n=A.bZ(e,100)
s=g?1:0
m=q?2:0
l=r?4:0
k=p?8:0
j=o?16:0
i=n?32:0
return new A.aA(a,b,c,d,e,f,a0,a1,a2,s|m|l|k|j|i)},
nA(a,b,c,d,e,f,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=!1
if(a.a!=null)if(b.a!=null){if(c.a!=null)if(d.a!=null){s=a1==null?h:a1.a!=null
if(s!==!1){s=a2==null?h:a2.a!=null
if(s!==!1){s=f==null?h:f.a!=null
if(s!==!1){s=a0==null?h:a0.a!=null
s=s!==!1}else s=g}else s=g}else s=g}else s=g
else s=g
g=s}r=A.bZ(d,0)&&A.bZ(a1,0)
q=r&&A.f2(c,100,100)
p=!1
if(q)if(A.f2(a,0,0)){if(f==null&&a0==null)s=A.f2(b,0,0)
else s=A.bZ(f,0)&&A.bZ(a0,0)
p=s}o=g&&e.a!=null
n=A.bZ(e,100)
s=g?1:0
m=q?2:0
l=r?4:0
k=p?8:0
j=o?16:0
i=n?32:0
return s|m|l|k|j|i},
f2(a,b,c){var s,r=a.a,q=!1
if(r!=null){s=r.length
if(0>=s)return A.a(r,0)
if(r[0]===b){if(1>=s)return A.a(r,1)
r=r[1]===c}else r=q}else r=q
return r},
bZ(a,b){var s
if(a!=null){s=a.a
if(s!=null){if(0>=s.length)return A.a(s,0)
s=s[0]===b}else s=!1}else s=!0
return s},
qk(a,b,c,d,e){return new A.aw(a,b,c,d,e)},
m7(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){return new A.ab(a,b,c,d,e,g,l,m,n,k,j,f,i,h,o)},
jK(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
s=a[0]}else if(s===0)s=B.J
else{s=A.a4(a,t.t)
s.$flags=1
s=s}return s},
jJ(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
s=a[0]}else if(s===0)s=B.a1
else{s=A.a4(a,t.p)
s.$flags=1
s=s}return s},
nu(a,b){return new A.aQ(a,b)},
kz(a,b,c){if(c>0)return new A.D(a,-b)
if(c<0)return new A.D(-a,b)
return B.ba},
co(a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=null
while(a0 instanceof A.L)a0=a0.a
s=a0 instanceof A.bh
r=s?a0:a
if(s){r.l9(a1,a2)
return!0}s=a0 instanceof A.b0
q=s?a0:a
if(s){s=q.a.a
p=q.b
if(!(p<s.length))return A.a(s,p)
return A.co(s[p],a1,a2,a3)}s=a0 instanceof A.M
r=s?a0:a
if(s){o=r.gaT()
for(s=J.B(o),n=!1,m=0,q=0,l=0,k=0,j=0;j<s.gm(o);++j){if(!A.co(s.h(o,j),a1,a3,a2))continue
i=a3[0]
h=a3[1]
g=a3[2]
f=a3[3]
if(!n){k=f
l=g
q=h
m=i
n=!0}else{if(i<m)m=i
if(h<q)q=h
if(g>l)l=g
if(f>k)k=f}}if(!n)return!1
r.c.l3(m,q,l,k,a1,a2)
return!0}s=a0 instanceof A.aQ
e=s?a0:a
if(s){o=e.a
s=o.length
if(s===0)return!1
if(s===1){p=e.b
if(p===3||p===4)return!1
if(0>=s)return A.a(o,0)
return A.co(o[0],a1,a2,a3)}p=e.b
if(p===3){if(0>=s)return A.a(o,0)
return A.co(o[0],a1,a2,a3)}if(p===4){if(0>=s)return A.a(o,0)
if(!A.co(o[0],a1,a3,a2))return!1
m=a3[0]
q=a3[1]
l=a3[2]
k=a3[3]
for(j=1;j<o.length;++j){if(!A.co(o[j],a1,a3,a2))return!1
d=a3[0]
if(d>m)m=d
s=a3[1]
if(s>q)q=s
c=a3[2]
if(c<l)l=c
b=a3[3]
if(b<k)k=b
if(m>=l||q>=k)return!1}a2.$flags&2&&A.d(a2)
if(0>=4)return A.a(a2,0)
a2[0]=m
if(1>=4)return A.a(a2,1)
a2[1]=q
if(2>=4)return A.a(a2,2)
a2[2]=l
if(3>=4)return A.a(a2,3)
a2[3]=k
return!0}for(n=!1,m=0,q=0,l=0,k=0,j=0;j<o.length;++j){if(!A.co(o[j],a1,a3,a2))continue
i=a3[0]
h=a3[1]
g=a3[2]
f=a3[3]
if(!n){k=f
l=g
q=h
m=i
n=!0}else{if(i<m)m=i
if(h<q)q=h
if(g>l)l=g
if(f>k)k=f}}if(!n)return!1
a2.$flags&2&&A.d(a2)
if(0>=4)return A.a(a2,0)
a2[0]=m
if(1>=4)return A.a(a2,1)
a2[1]=q
if(2>=4)return A.a(a2,2)
a2[2]=l
if(3>=4)return A.a(a2,3)
a2[3]=k
return!0}k=a0.av(a1)
if(k==null)return!1
s=k.a
a2.$flags&2&&A.d(a2)
if(0>=4)return A.a(a2,0)
a2[0]=s
s=k.b
if(1>=4)return A.a(a2,1)
a2[1]=s
s=k.c
if(2>=4)return A.a(a2,2)
a2[2]=s
s=k.d
if(3>=4)return A.a(a2,3)
a2[3]=s
return!0},
ma(a,b,c,d,e,f,g,h,i,j,k,l){var s,r=a.length
if(r===1){if(0>=r)return A.a(a,0)
r=a[0]}else if(r===0)r=B.J
else{r=A.a4(a,t.t)
r.$flags=1
r=r}s=e?1:0
return new A.ap(r,b,c,d,j,s|(f?2:0)|(g&3)<<2|(h&3)<<4,i,l,k)},
rG(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=null
if(A.rm(a))return g
q=A.h([1],t.X)
p=new Int32Array(64)
o=new Float32Array(256)
n=new Float64Array(64)
m=new Float64Array(8)
l=new Float64Array(8)
k=new Float64Array(8)
j=new Float64Array(8)
i=t.N
s=new A.k6(a,a.length,b,q,p,o,n,m,l,k,j,new Float64Array(32),A.A(i,t.dd),A.A(t.ai,t.c),A.lO(i))
try{r=s.jZ()
q=A.fx(r,B.I,g,g,g,g)
return q}catch(h){q=A.aD(h)
if(q instanceof A.hb)return g
else if(q instanceof A.bq)return g
else throw h}},
rm(a){var s,r,q,p,o,n=a.length
for(s=n-3,r=0;r<s;++r)if(a[r]===34){q=r+1
p=a[q]
if(p===92)return!0
if(p===120){p=q+1
p=p<n&&a[p]===34}else p=!1
if(p){q+=2
for(;;){p=q<n
if(p){o=a[q]
o=o===32||o===9||o===10||o===13}else o=!1
if(!o)break;++q}if(p&&a[q]===58){++q
for(;;){p=q<n
if(p){o=a[q]
o=o===32||o===9||o===10||o===13}else o=!1
if(!o)break;++q}if(p&&a[q]===34)return!0}}}return!1},
kv:function kv(a,b){this.a=a
this.b=b},
d7:function d7(a,b,c,d,e,f){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.r=null
_.w=e
_.x=f},
i4:function i4(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4){var _=this
_.a=a
_.d=b
_.x=_.w=_.r=!1
_.y=null
_.as=_.Q=_.z=0
_.ax=_.at=null
_.ay=0/0
_.cy=_.cx=_.CW=_.ch=0
_.db=c
_.dx=d
_.fr=_.dy=0
_.fx=e
_.fy=!1
_.go=f
_.id=0
_.k1=null
_.k2=g
_.k3=0
_.p1=_.ok=_.k4=null
_.p2=h
_.p3=i
_.p4=j
_.R8=k
_.RG=l
_.rx=m
_.ry=n
_.to=o
_.x1=p
_.x2=q
_.xr=null
_.y1=r
_.y2=s
_.hp=a0
_.cA=a1
_.bv=a2
_.dY=a3
_.dZ=a4
_.cB=a5
_.cC=null
_.cD=a6
_.e_=a7
_.e0=a8
_.e1=a9
_.e2=b0
_.e3=b1
_.cE=_.bT=0
_.cF=b2
_.cG=b3
_.e4=b4
_.cH=b5
_.bU=0
_.hq=null
_.hr=b6
_.bw=b7
_.bV=b8
_.km=b9
_.kn=c0
_.ko=c1
_.kp=c2
_.kq=c3
_.cL=_.cK=_.cJ=_.cI=0
_.kr=c4
_.ks=_.cM=0
_.aD=null},
i5:function i5(a,b){this.a=a
this.b=b},
i6:function i6(a,b){this.a=a
this.b=b},
i7:function i7(a,b){this.a=a
this.b=b},
i8:function i8(a){this.a=a},
i9:function i9(a){this.a=a},
ia:function ia(a,b){this.a=a
this.b=b},
ib:function ib(a,b){this.a=a
this.b=b},
h5:function h5(a,b){this.a=a
this.b=b
this.c=0},
cQ:function cQ(a,b){var _=this
_.a=a
_.b=b
_.c=null
_.d=256
_.e=!1},
ax:function ax(a,b,c){this.a=a
this.b=b
this.$ti=c},
cG:function cG(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m},
cI:function cI(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kB:function kB(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p},
kA:function kA(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fU:function fU(a,b,c){this.a=a
this.b=b
this.c=c},
iG:function iG(a){this.a=a},
e:function e(a,b){this.a=a
this.b=b},
di:function di(a,b){this.a=a
this.b=b},
fX:function fX(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0},
jN:function jN(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.x=_.w=_.r=_.f=0},
h8:function h8(a,b){this.a=a
this.b=b
this.c=$},
bf:function bf(a,b,c){var _=this
_.a=a
_.b=b
_.w=_.r=_.f=_.e=_.d=_.c=$
_.x=c
_.y=1
_.Q=_.z=!1
_.at=null
_.ax=!1
_.ch=_.ay=$
_.k1=_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null},
iZ:function iZ(){},
j_:function j_(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iK:function iK(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iL:function iL(a,b,c){this.a=a
this.b=b
this.c=c},
iI:function iI(a){this.a=a},
iJ:function iJ(a){this.a=a},
iP:function iP(a,b,c){this.a=a
this.b=b
this.c=c},
iS:function iS(a,b,c){this.a=a
this.b=b
this.c=c},
iT:function iT(a,b,c){this.a=a
this.b=b
this.c=c},
iR:function iR(a){this.a=a},
iU:function iU(a,b){this.a=a
this.b=b},
iQ:function iQ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iV:function iV(a,b,c){this.a=a
this.b=b
this.c=c},
iN:function iN(){},
iO:function iO(){},
iX:function iX(a){this.a=a},
iW:function iW(a,b,c){this.a=a
this.b=b
this.c=c},
iM:function iM(a,b){this.a=a
this.b=b},
iH:function iH(a,b,c){this.a=a
this.b=b
this.c=c},
iY:function iY(){},
j3:function j3(a,b){this.a=a
this.b=b},
k2:function k2(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
j4:function j4(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1
_.dx=a2
_.dy=a3
_.fr=a4
_.fx=0},
j6:function j6(a){this.a=a},
j7:function j7(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
j5:function j5(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jd:function jd(){},
jc:function jc(a,b){this.a=a
this.b=b},
je:function je(a){this.a=a},
j8:function j8(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1
_.dx=a2
_.dy=a3
_.fr=a4
_.fx=a5},
jb:function jb(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i},
j9:function j9(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l},
ja:function ja(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
cK:function cK(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.e=d},
jt:function jt(a){this.a=a},
ju:function ju(a,b){this.a=a
this.b=b},
jm:function jm(a,b){this.a=a
this.b=b},
jn:function jn(a,b){this.a=a
this.b=b},
jo:function jo(a,b){this.a=a
this.b=b},
jp:function jp(a,b){this.a=a
this.b=b},
jq:function jq(a,b){this.a=a
this.b=b},
jr:function jr(a,b){this.a=a
this.b=b},
js:function js(a,b){this.a=a
this.b=b},
jg:function jg(a,b){this.a=a
this.b=b},
ji:function ji(a,b){this.a=a
this.b=b},
jh:function jh(a,b,c){this.a=a
this.b=b
this.c=c},
jv:function jv(a,b){this.a=a
this.b=b},
jf:function jf(a,b){this.a=a
this.b=b},
jk:function jk(a,b){this.a=a
this.b=b},
jj:function jj(a,b){this.a=a
this.b=b},
jl:function jl(a,b){this.a=a
this.b=b},
jw:function jw(a,b){this.a=a
this.b=b
this.c=1},
k1:function k1(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
bV:function bV(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
L:function L(a){this.a=a},
b0:function b0(a,b){this.a=a
this.b=b},
bv:function bv(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=$
_.as=f},
kf:function kf(){},
dh:function dh(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.e=$},
j0:function j0(){},
h6:function h6(a,b,c,d){var _=this
_.a=$
_.b=a
_.c=b
_.d=c
_.e=d},
jW:function jW(a,b){this.a=a
this.b=b},
kD:function kD(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kw:function kw(a,b){this.a=a
this.b=b},
bl:function bl(a,b){var _=this
_.b=a
_.c=b
_.f=_.e=_.d=null
_.w=0/0
_.x=!0
_.y=!1
_.a=null},
k0:function k0(a,b){this.a=a
this.b=b},
jZ:function jZ(a,b,c){this.a=a
this.b=b
this.c=c},
k_:function k_(){},
aA:function aA(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=null
_.as=_.Q=0
_.at=0/0},
aw:function aw(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=$},
h1:function h1(a,b,c){this.a=a
this.b=b
this.c=c},
h_:function h_(a,b){this.a=a
this.b=b},
ab:function ab(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=null
_.CW=_.ch=!1
_.cx=0
_.db=null
_.k2=_.k1=_.id=_.go=_.fx=_.fr=_.dy=_.dx=$
_.k3=null
_.k4=0/0},
jQ:function jQ(){},
jO:function jO(){},
jP:function jP(){},
jR:function jR(){},
jI:function jI(){var _=this
_.e=_.d=null
_.r=_.f=0/0},
M:function M(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0
_.r=_.f=_.e=null},
aQ:function aQ(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=$
_.w=null
_.x=0/0},
jU:function jU(){},
jT:function jT(){},
jH:function jH(){this.c=null
this.d=0/0},
bh:function bh(){},
iC:function iC(){var _=this
_.a=0/0
_.e=_.d=_.c=_.b=0},
am:function am(a,b,c,d){var _=this
_.b=null
_.c=a
_.d=b
_.e=c
_.f=d
_.a=null},
aE:function aE(a,b,c,d,e){var _=this
_.b=a
_.c=b
_.d=c
_.e=d
_.f=e
_.a=null},
b_:function b_(a,b,c,d,e,f,g,h,i){var _=this
_.b=a
_.c=b
_.d=c
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=null},
ap:function ap(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.Q=_.z=null},
hb:function hb(){},
ha:function ha(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
k6:function k6(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=0
_.f=d
_.r=e
_.w=f
_.x=g
_.y=h
_.z=i
_.Q=j
_.as=k
_.at=l
_.ax=m
_.ay=n
_.ch=o
_.CW=null
_.cx=0},
ka:function ka(a){this.a=a},
kb:function kb(a){this.a=a},
kc:function kc(a,b){this.a=a
this.b=b},
k9:function k9(a){this.a=a},
k8:function k8(a){this.a=a},
k7:function k7(a,b){this.a=a
this.b=b},
qQ(a,b,c){var s,r,q=b+1,p=q+1,o=p<c
if(o){if(!(q<a.length))return A.a(a,q)
s=a[q]===92}else s=!1
if(s)return!0
s=a.length
if(!(q<s))return A.a(a,q)
r=!1
if(a[q]===120)if(o){if(!(p<s))return A.a(a,p)
p=a[p]===34}else p=r
else p=r
if(p){q+=2
for(;;){p=q<c
if(p){if(!(q<s))return A.a(a,q)
o=a[q]
o=o===32||o===9||o===10||o===13}else o=!1
if(!o)break;++q}if(p){if(!(q<s))return A.a(a,q)
p=a[q]===58}else p=!1
if(p){++q
for(;;){p=q<c
if(p){if(!(q<s))return A.a(a,q)
o=a[q]
o=o===32||o===9||o===10||o===13}else o=!1
if(!o)break;++q}if(p){if(!(q<s))return A.a(a,q)
p=a[q]===34}else p=!1
if(p)return!0}}return!1},
rz(a,b,c,d){var s,r
for(s=a.length,r=b;r<c;++r){if(!(r<s))return A.a(a,r)
if(a[r]===34&&A.qQ(a,r,d))return!0}return!1},
ry(a){var s=a.length,r=s-4
if(r<=0)return!1
return A.rz(a,0,r,s)},
qj(a,b,c){var s,r,q
if(c===1){if(!(b>=0&&b<a.length))return A.a(a,b)
switch(a[b]){case 97:s="a"
break
case 115:s="s"
break
case 105:s="i"
break
case 110:s="n"
break
case 102:s="f"
break
case 100:s="d"
break
default:s=null
break}return s}if(c===2){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
switch((r<<8|a[q])>>>0){case 26220:s="fl"
break
case 29556:s="st"
break
case 26470:s="gf"
break
case 26483:s="gs"
break
case 29544:s="sh"
break
case 29283:s="rc"
break
case 25964:s="el"
break
case 29554:s="sr"
break
case 26482:s="gr"
break
case 29810:s="tr"
break
case 29805:s="tm"
break
case 29296:s="rp"
break
case 28013:s="mm"
break
case 29284:s="rd"
break
default:s=null
break}return s}return null},
qi(a,b,c){var s,r,q,p,o=null
if(c===1){if(!(b>=0&&b<a.length))return A.a(a,b)
switch(a[b]){case 118:s="v"
break
case 105:s="i"
break
case 111:s="o"
break
case 99:s="c"
break
case 116:s="t"
break
case 115:s="s"
break
case 101:s="e"
break
case 97:s="a"
break
case 107:s="k"
break
case 120:s="x"
break
case 121:s="y"
break
case 112:s="p"
break
case 114:s="r"
break
case 119:s="w"
break
case 104:s="h"
break
case 100:s="d"
break
case 103:s="g"
break
case 108:s="l"
break
case 110:s="n"
break
case 109:s="m"
break
default:s=o
break}return s}if(c===2){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
switch((r<<8|a[q])>>>0){case 29817:s="ty"
break
case 28269:s="nm"
break
case 28014:s="mn"
break
case 27e3:s="ix"
break
case 27507:s="ks"
break
case 26996:s="it"
break
case 29807:s="to"
break
case 29801:s="ti"
break
case 26724:s="hd"
break
case 25197:s="bm"
break
case 29812:s="tt"
break
case 29796:s="td"
break
case 29808:s="tp"
break
case 26992:s="ip"
break
case 28528:s="op"
break
case 26226:s="fr"
break
case 29556:s="st"
break
case 29554:s="sr"
break
case 29805:s="tm"
break
case 25958:s="ef"
break
case 29561:s="sy"
break
case 28788:s="pt"
break
case 27747:s="lc"
break
case 27754:s="lj"
break
case 28012:s="ml"
break
case 28013:s="mm"
break
case 26994:s="ir"
break
case 26995:s="is"
break
case 28530:s="or"
break
case 28531:s="os"
break
case 29559:s="sw"
break
case 29544:s="sh"
break
case 29539:s="sc"
break
case 24943:s="ao"
break
case 25452:s="cl"
break
case 27758:s="ln"
break
case 28272:s="np"
break
case 25966:s="en"
break
case 26980:s="id"
break
case 29547:s="sk"
break
case 29537:s="sa"
break
case 25448:s="ch"
break
case 28271:s="no"
break
default:s=o
break}return s}if(c===3){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
q=a[q]
p=b+2
if(!(p<s))return A.a(a,p)
switch((r<<16|q<<8|a[p])>>>0){case 6579300:s="ddd"
break
case 6909540:s="ind"
break
case 6515064:s="cix"
break
case 6909558:s="inv"
break
case 7171122:s="ml2"
break
case 7628659:s="tgs"
break
default:s=o
break}return s}s=c===6
r=!1
if(s){q=a.length
if(!(b>=0&&b<q))return A.a(a,b)
if(a[b]===108){p=b+1
if(!(p<q))return A.a(a,p)
if(a[p]===97){r=b+5
if(!(r<q))return A.a(a,r)
r=a[r]===115}}}if(r){r=b+2
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
p=!1
if(a[r]===121){r=b+3
if(!(r>=0&&r<q))return A.a(a,r)
if(a[r]===101){r=b+4
if(!(r>=0&&r<q))return A.a(a,r)
r=a[r]===114}else r=p}else r=p
if(r)return"layers"}r=!1
if(s){q=a.length
if(!(b>=0&&b<q))return A.a(a,b)
if(a[b]===115){p=b+1
if(!(p<q))return A.a(a,p)
if(a[p]===104){r=b+5
if(!(r<q))return A.a(a,r)
r=a[r]===115}}}if(r){r=b+2
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
p=!1
if(a[r]===97){r=b+3
if(!(r>=0&&r<q))return A.a(a,r)
if(a[r]===112){r=b+4
if(!(r>=0&&r<q))return A.a(a,r)
r=a[r]===101}else r=p}else r=p
if(r)return"shapes"}r=!1
if(s){q=a.length
if(!(b>=0&&b<q))return A.a(a,b)
if(a[b]===97){p=b+1
if(!(p<q))return A.a(a,p)
if(a[p]===115){r=b+5
if(!(r<q))return A.a(a,r)
r=a[r]===115}}}if(r){r=b+2
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
p=!1
if(a[r]===115){r=b+3
if(!(r>=0&&r<q))return A.a(a,r)
if(a[r]===101){r=b+4
if(!(r>=0&&r<q))return A.a(a,r)
r=a[r]===116}else r=p}else r=p
if(r)return"assets"}r=!1
if(s){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
if(a[b]===112){q=b+1
if(!(q<s))return A.a(a,q)
if(a[q]===97){r=b+5
if(!(r<s))return A.a(a,r)
r=a[r]===116
s=r}else s=r}else s=r}else s=r
if(s){s=b+2
r=a.length
if(!(s>=0&&s<r))return A.a(a,s)
q=!1
if(a[s]===114){s=b+3
if(!(s>=0&&s<r))return A.a(a,s)
if(a[s]===101){s=b+4
if(!(s>=0&&s<r))return A.a(a,s)
s=a[s]===110}else s=q}else s=q
if(s)return"parent"}s=!1
if(c===5){r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
if(a[b]===114){q=b+1
if(!(q<r))return A.a(a,q)
if(a[q]===101){s=b+4
if(!(s<r))return A.a(a,s)
s=a[s]===100}}}if(s){s=b+2
r=a.length
if(!(s>=0&&s<r))return A.a(a,s)
if(a[s]===102){s=b+3
if(!(s>=0&&s<r))return A.a(a,s)
s=a[s]===73}else s=!1
if(s)return"refId"}s=!1
if(c===4){r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
if(a[b]===109){q=b+1
if(!(q<r))return A.a(a,q)
if(a[q]===111){q=b+2
if(!(q<r))return A.a(a,q)
if(a[q]===100){s=b+3
if(!(s<r))return A.a(a,s)
s=a[s]===101}}}}if(s)return"mode"
return o},
aJ:function aJ(a,b,c){this.a=a
this.b=b
this.c=c},
ca:function ca(a,b,c){this.a=a
this.b=b
this.c=c},
bc:function bc(a,b){this.a=a
this.b=b},
c8:function c8(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
c9:function c9(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
jS:function jS(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=0
_.f=d
_.r=e
_.w=null
_.x=0
_.y=null
_.Q=_.z=0
_.as=f
_.at=g},
fP:function fP(a,b,c){this.a=a
this.b=b
this.c=c},
dS:function dS(a,b){this.a=a
this.b=b},
dU:function dU(a,b){this.a=a
this.b=b},
c3:function c3(a,b,c,d){var _=this
_.b=a
_.c=b
_.d=c
_.e=d},
hh(a,b){var s,r,q,p
if(a===b)return!0
s=a.length
r=b.length
if(s!==r)return!1
for(q=0;q<s;++q){p=a[q]
if(!(q<r))return A.a(b,q)
if(!J.p(p,b[q]))return!1}return!0},
n2(a,b,c,d,e,f){var s=A.cB(c,t.q),r=e.length===0?B.Y:A.cB(e,t.i)
s=new A.bI(a,b,d,s,r,J.cu(f)?B.Z:A.cB(f,t.y))
s.hZ(a,b,c,d,e,f)
return s},
mV(a){var s=a.length===0?B.a_:A.cB(a,t.g6)
return s.length===0?B.F:new A.dT(null,s)},
pk(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=null,a2=A.h([],t.B)
for(s=t.j,r=J.fb(a3,s),q=r.$ti,r=new A.bF(r,r.gm(0),q.i("bF<C.E>")),p=t.y,o=t.bB,n=t.q,m=t.ad,l=t.nK,k=t.N,q=q.i("C.E");r.u();){j=r.d
if(j==null)j=q.a(j)
i=J.B(j)
h=J.fb(s.a(i.h(j,1)),k)
switch(A.lC(B.ay,A.E(i.h(j,0)),l)){case B.y:if(h.gm(0)===0)A.k(A.ai())
if(h.gm(0)>1)A.k(A.dX())
g=h.h(0,0)
if(g.length===0)A.k(A.a2("Empty slot ID",a1))
f=A.fw([g],!1,k)
f.$flags=3
g=new A.bH(B.y,f,a1)
break
case B.O:g=B.aG
break
case B.M:if(h.gm(0)===0)A.k(A.a2("Empty key path",a1))
f=A.fw(h,!1,k)
f.$flags=3
g=new A.bH(B.M,f,a1)
break
case B.N:g=A.j(i.h(j,2))
if(g<0||g>16777215)A.k(A.al(g,0,16777215,"rgb",a1))
g=new A.bH(B.N,B.a0,g)
break
default:g=a1}e=A.lC(B.aA,A.E(i.h(j,3)),o)
d=J.fb(s.a(i.h(j,5)),n)
c=A.lC(B.aC,A.E(i.h(j,4)),m)
b=J.fb(s.a(i.h(j,6)),n)
a=b.$ti
a0=a.i("X<C.E,i>")
b=A.a4(new A.X(b,a.i("i(C.E)").a(new A.hE()),a0),a0.i("ae.E"))
B.a.j(a2,A.n2(g,e,d,c,b,J.fb(s.a(i.h(j,7)),p)))}return A.mV(a2)},
au:function au(a,b){this.a=a
this.b=b},
c5:function c5(a,b){this.a=a
this.b=b},
bG:function bG(a,b){this.a=a
this.b=b},
bH:function bH(a,b,c){this.a=a
this.b=b
this.c=c},
bI:function bI(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
dT:function dT(a,b){this.a=a
this.b=b},
hF:function hF(){},
hE:function hE(){},
pg(a){return new A.dN(a)},
hN(a,b,c,d,e,f,g,h,i,j,k,l,m){var s,r,q,p
if(l==null?A.lL(a.b,k,j):l)s=d==null?A.pr(a.e.a):d
else s=!1
r=b?1:0
q=s?2:0
p=h<0||m<2?null:A.aX(c,null,!1,t.oi)
return new A.hM(a,c,m,g,i,k,j,e,h,r|q|0,p)},
lL(a,b,c){var s,r,q,p,o,n,m,l,k,j=b+c,i=j-3
for(s=a.length,r=b;r<i;){if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=r+1
if(!(p<s))return A.a(a,p)
o=a[p]
p=r+2
if(!(p<s))return A.a(a,p)
n=a[p]
p=r+3
if(!(p<s))return A.a(a,p)
m=a[p]
if(!isFinite(q)||Math.abs(q)>1e18||!isFinite(o)||Math.abs(o)>1e18||!isFinite(n)||Math.abs(n)>1e18||!isFinite(m)||Math.abs(m)>1e18)return!1
r+=4}for(;r<j;r=l){l=r+1
if(!(r>=0&&r<s))return A.a(a,r)
k=a[r]
if(!isFinite(k)||Math.abs(k)>1e18)return!1}return!0},
pr(a){var s,r,q=a.length
for(s=1;s<q;s+=2){r=a[s]
if(!isFinite(r)||Math.abs(r)>1e15)return!1}return!0},
ps(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=a.length
if(!(b>=0&&b<c))return A.a(a,b)
s=a[b]
r=b+1
if(!(r<c))return A.a(a,r)
q=a[r]
r=b+2
if(!(r<c))return A.a(a,r)
p=a[r]
r=b+3
if(!(r<c))return A.a(a,r)
o=a[r]
if(s===q&&p===o)return a0
n=3*s
c=3*p
m=c-6*s
l=1-c+n
for(c=3*l,r=2*m,k=a0,j=0,i=1,h=0;h<16;++h){g=(l*k+m)*k*k+n*k-a0
if(Math.abs(g)<1e-7)break
if(g>0)i=k
else j=k
f=c*k*k+r*k+n
e=Math.abs(f)>1e-7?k-g/f:-1
k=e>j&&e<i?e:(j+i)*0.5}d=1-k
c=3*d
return c*d*k*q+c*k*k*o+k*k*k},
et(a){if(a>34028234663852886e22)return 34028234663852886e22
if(a<-34028234663852886e22)return-34028234663852886e22
return isNaN(a)?0:a},
db(a,b,c){var s
if(a===b)return a
s=a+(b-a)*c
if(s>34028234663852886e22)return 34028234663852886e22
if(s<-34028234663852886e22)return-34028234663852886e22
return isNaN(s)?a:s},
qa(a){var s,r,q,p=a.length
if(p===1){if(0>=p)return A.a(a,0)
s=a[0]
if(s===0)return $.U()
if(s===100)return $.aU()
if(s===1)return $.cZ()}else if(p===2){if(0>=p)return A.a(a,0)
r=a[0]
if(1>=p)return A.a(a,1)
q=a[1]
if(r===0&&q===0)return $.b9()
if(r===100&&q===100)return $.cs()}return A.m1(a,!1)},
m1(a,b){return new A.F(new Float32Array(A.aq(a)),null,!1,b)},
es(a,b){return new A.F(a,null,!1,b)},
q7(){var s,r,q,p=new Float32Array(256)
for(s=0;s<256;++s){r=s/255
q=r<=0.04045?r/12.92:Math.pow((r+0.055)/1.055,2.4)
if(!(s<256))return A.a(p,s)
p[s]=q}return p},
q6(){var s,r,q,p=new Float32Array(4097)
for(s=0;s<=4096;++s){r=s/4096
q=r<=0.0031308?r*12.92:Math.pow(r,0.4166666666666667)*1.055-0.055
if(!(s<4097))return A.a(p,s)
p[s]=q}return p},
m2(a){var s,r,q,p
if(a<=0)return 0
if(a>=1)return 1
if(a<=0.0031308)return a*12.92
s=a*4096
r=B.d.b3(s)
if(r>=4096)return 1
q=$.mD()
if(!(r>=0))return A.a(q,r)
p=q[r]
return p+(q[r+1]-p)*(s-r)},
q9(a,b,c,d,e,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=e-3
for(s=a.length,r=b.$flags|0,q=d,p=c,o=0;o<f;){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
m=p+1
if(!(m<s))return A.a(a,m)
l=a[m]
m=p+2
if(!(m<s))return A.a(a,m)
k=a[m]
m=p+3
if(!(m<s))return A.a(a,m)
j=a[m]
if(!(q>=0&&q<s))return A.a(a,q)
m=a[q]
r&2&&A.d(b)
i=b.length
if(!(o<i))return A.a(b,o)
b[o]=n+(m-n)*a0
m=o+1
h=q+1
if(!(h<s))return A.a(a,h)
h=a[h]
if(!(m<i))return A.a(b,m)
b[m]=l+(h-l)*a0
h=o+2
m=q+2
if(!(m<s))return A.a(a,m)
m=a[m]
if(!(h<i))return A.a(b,h)
b[h]=k+(m-k)*a0
m=o+3
h=q+3
if(!(h<s))return A.a(a,h)
h=a[h]
if(!(m<i))return A.a(b,m)
b[m]=j+(h-j)*a0
o+=4
p+=4
q+=4}for(;o<e;++o,++p,++q){if(!(p>=0&&p<s))return A.a(a,p)
g=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
m=a[q]
r&2&&A.d(b)
if(!(o<b.length))return A.a(b,o)
b[o]=g+(m-g)*a0}},
q8(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=e-3
for(s=a.length,r=b.$flags|0,q=d,p=c,o=0;o<j;){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
n=A.db(n,a[q],f)
r&2&&A.d(b)
m=b.length
if(!(o<m))return A.a(b,o)
b[o]=n
n=o+1
l=p+1
if(!(l<s))return A.a(a,l)
l=a[l]
k=q+1
if(!(k<s))return A.a(a,k)
k=A.db(l,a[k],f)
if(!(n<m))return A.a(b,n)
b[n]=k
k=o+2
n=p+2
if(!(n<s))return A.a(a,n)
n=a[n]
l=q+2
if(!(l<s))return A.a(a,l)
l=A.db(n,a[l],f)
if(!(k<m))return A.a(b,k)
b[k]=l
l=o+3
k=p+3
if(!(k<s))return A.a(a,k)
k=a[k]
n=q+3
if(!(n<s))return A.a(a,n)
n=A.db(k,a[n],f)
if(!(l<m))return A.a(b,l)
b[l]=n
o+=4
p+=4
q+=4}for(;o<e;++o,++p,++q){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
n=A.db(n,a[q],f)
r&2&&A.d(b)
if(!(o<b.length))return A.a(b,o)
b[o]=n}},
dN:function dN(a){var _=this
_.a=a
_.b=-1
_.d=_.c=0},
e0:function e0(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null},
hM:function hM(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
F:function F(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=null
_.f=d
_.r=0
_.w=0/0},
eX:function eX(a,b){this.a=a
this.b=b},
kU(a){var s,r,q,p,o,n,m=[],l=[]
for(s=a.length,r=t.D,q=t.a,p=0;p<a.length;a.length===s||(0,A.aa)(a),++p){o=a[p]
A:{if(r.b(o)){m.push(q.a(o.buffer))
n=o
break A}if(A.o(o)){n=o
break A}if(typeof o=="number"){n=o
break A}if(typeof o=="string"){n=o
break A}if(A.bm(o)){n=o
break A}if(o==null){n=null
break A}n=A.k(A.a2("Unsupported raster worker field",null))}l.push(n)}return new A.D(l,m)},
rX(f5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4=null
A:{s=t.iK.b(f5)
r=f4
q=f4
p=!1
o=f4
n=!1
m=f4
l=!1
k=f4
j=!1
i=f4
h=!1
g=f4
f=!1
e=f4
d=!1
c=f4
b=!1
a=f4
a0=!1
a1=f4
a2=!1
a3=f4
a4=f4
a5=f4
a6=f4
a7=f4
a8=f4
a9=f4
b0=f4
b1=f4
b2=f4
b3=f4
b4=!1
if(s){b5=f5.a
b6=b5[0]
b7=0===b6
if(b7){r=b5[9]
p=A.o(r)
if(p){A.j(r)
q=b5[2]
n=typeof q=="string"
if(n){A.E(q)
o=b5[7]
b8=t.D
if(b8.b(o)){b8.a(o)
b9=b5[11]
l=A.bm(b9)
if(l){A.aB(b9)
m=b5[1]
j=A.o(m)
if(j){A.j(m)
k=b5[12]
h=A.o(k)
if(h){A.j(k)
i=b5[8]
f=A.o(i)
if(f){A.j(i)
g=b5[6]
d=A.o(g)
if(d){A.j(g)
e=b5[5]
b=A.o(e)
if(b){A.j(e)
c=b5[10]
a0=A.o(c)
if(a0){A.j(c)
a=b5[3]
a2=A.o(a)
if(a2){A.j(a)
a1=b5[4]
b4=A.o(a1)
b3=a}b2=c}b1=e}b0=g}a9=i}a8=k}a7=m}a6=b9}a5=o}a4=q}a3=r}}}else{b6=f4
b7=!1}if(b4){b4=[0,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,A.j(a2?a1:f5.a[4])]
break A}c0=f4
c1=!1
a3=f4
a4=f4
c2=f4
c3=f4
a5=f4
a6=f4
c4=f4
a7=f4
a8=f4
c5=f4
c6=f4
a9=f4
b0=f4
b1=f4
b2=f4
b3=f4
c7=f4
c8=f4
c9=f4
d0=f4
d1=f4
d2=f4
b4=!1
if(t.es.b(f5)){d3=!0
d4=!0
d5=!0
if(s)b5=b6
else{b6=f5.a[0]
b5=b6
s=!0}if(4===b5){if(b7)b5=r
else{r=f5.a[14]
b5=r
b7=d3}if(A.o(b5)){if(b7)b5=r
else{r=f5.a[14]
b5=r
b7=d3}A.j(b5)
if(p)b8=q
else{q=f5.a[7]
b8=q
p=d4}if(typeof b8=="string"){if(p)b8=q
else{q=f5.a[7]
b8=q
p=d4}A.E(b8)
d6=f5.a
d7=d6[18]
if(A.o(d7)){A.j(d7)
d8=d6[16]
if(A.o(d8)){A.j(d8)
if(n)d9=o
else{o=d6[12]
d9=o
n=!0}e0=t.D
if(e0.b(d9)){a5=e0.a(n?o:d6[12])
e1=d6[22]
if(A.o(e1)){A.j(e1)
e2=d6[1]
if(A.o(e2)){A.j(e2)
if(l)d9=m
else{m=d6[6]
d9=m
l=!0}if(A.o(d9)){a7=A.j(l?m:d6[6])
if(j)d9=k
else{k=d6[23]
d9=k
j=d5}if(A.o(d9)){if(j)d9=k
else{k=d6[23]
d9=k
j=d5}A.j(d9)
e3=d6[19]
if(A.o(e3)){A.j(e3)
e4=d6[17]
if(A.o(e4)){A.j(e4)
if(h)e0=i
else{i=d6[13]
e0=i
h=!0}if(A.o(e0)){a9=A.j(h?i:d6[13])
if(f)e0=g
else{g=d6[11]
e0=g
f=!0}if(A.o(e0)){b0=A.j(f?g:d6[11])
if(d)e0=e
else{e=d6[10]
e0=e
d=!0}if(A.o(e0)){b1=A.j(d?e:d6[10])
if(b)e0=c
else{c=d6[20]
e0=c
b=!0}if(A.o(e0)){b2=A.j(b?c:d6[20])
if(a0)e0=a
else{a=d6[8]
e0=a
a0=!0}if(A.o(e0)){b3=A.j(a0?a:d6[8])
if(a2)e0=a1
else{a1=d6[9]
e0=a1
a2=!0}if(A.o(e0)){c7=A.j(a2?a1:d6[9])
e5=d6[4]
if(A.o(e5)){A.j(e5)
e6=d6[5]
if(A.o(e6)){A.j(e6)
e7=d6[3]
if(A.o(e7)){A.j(e7)
e8=d6[2]
if(A.o(e8)){A.j(e8)
e9=d6[21]
c1=A.o(e9)
if(c1){A.j(e9)
c0=d6[15]
b4=t.nh.b(c0)
d2=e9}d1=e8}d0=e7}c9=e6}c8=e5}}}}}}}c6=e4}c5=e3}a8=d9}}c4=e2}a6=e1}}c3=d8}c2=d7}a4=b8}a3=b5}}}if(b4){b4=c1?c0:f5.a[15]
b4=[4,a3,a4,c2,c3,a5,a6,c4,a7,a8,c5,c6,a9,b0,b1,b2,b3,c7,c8,c9,d0,d1,d2,t.nh.a(b4)]
break A}f0=f4
f1=!1
a3=f4
b4=!1
if(t.k2.b(f5)){d3=!0
if(s)b5=b6
else{b6=f5.a
b5=b6
s=!0}if(1===b5){if(b7)b5=r
else{r=f5.c
b5=r
b7=d3}f1=A.o(b5)
if(f1){if(b7)b5=r
else{r=f5.c
b5=r
b7=d3}A.j(b5)
f0=f5.b
b4=typeof f0=="string"
a3=b5}}}if(b4){b4=[1,a3,A.E(f1?f0:f5.b)]
break A}f2=f4
f3=!1
a3=f4
b4=!1
if(t.c6.b(f5)){if(s)b5=b6
else{b6=f5.a
b5=b6
s=!0}if(3===b5){if(b7)b5=r
else{r=f5.c
b5=r
b7=!0}f3=A.o(b5)
if(f3){a3=A.j(b7?r:f5.c)
f2=f5.b
b4=typeof f2=="string"}}}if(b4){b4=[3,a3,A.E(f3?f2:f5.b)]
break A}a4=f4
b4=!1
if(t.b1.b(f5))if(2===(s?b6:f5.a)){if(p)b5=q
else{q=f5.b
b5=q
p=!0}if(typeof b5=="string"){a4=A.E(p?q:f5.b)
if(j)b4=k
else{k=f5.c
b4=k
j=!0}b4=A.o(b4)}}if(b4){b4=[2,a4,A.j(j?k:f5.c)]
break A}b4=A.k(A.a2("Unsupported raster worker reply",f4))}return A.kU(b4)},
ez:function ez(a){this.a=a},
mw(a,b,c){var s
if(c<=0||b<=1)return 0
s=b-1
return B.c.I(B.d.b3(Math.min(a*c,s)),0,s)},
oc(a,b,c,d,e,f){var s=Math.max(0,c-1),r=Math.max(0,d-1),q=Math.min(a,e+2),p=Math.min(b,f+2),o=a<=64?8:32,n=b<=64?8:32,m=Math.min(a,B.c.a3(q-s+o-1,o)*o),l=Math.min(b,B.c.a3(p-r+n-1,n)*n)
return new A.eT([l,m,Math.min(s,a-m),Math.min(r,b-l)])},
tm(c7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4={},a5=t.S,a6=t.fK,a7=A.h([],a6),a8=A.eh(32,512),a9=A.eh(32,512),b0=A.eh(32,512),b1=A.eh(32,512),b2=A.eh(32,512),b3=t.hL,b4=A.h([],b3),b5=A.h([],b3),b6=A.h([],b3),b7=A.h([],b3),b8=A.h([],b3),b9=A.h([],b3),c0=t.fa,c1=A.h([],c0),c2=A.h([],t.n1),c3=A.h([],c0),c4=A.h([],t.fe),c5=t.n,c6=A.h([],c5)
c5=A.h([],c5)
s=new Float64Array(256)
r=A.h([],a6)
q=A.h([],b3)
b3=A.h([],b3)
p=A.h([],a6)
a6=A.h([],a6)
o=A.h([],t.dI)
c0=A.h([],c0)
n=new Float64Array(4)
m=new Float64Array(4)
l=new Float64Array(6)
k=new Int32Array(64)
j=new Float64Array(32)
i=new Int32Array(32)
h=new Int32Array(128)
g=A.h([],t.gs)
f=$.q!=null
e=new A.i4(new A.ih(256,f,!1,!1),null,new A.a_(t.ng),A.A(a5,t.fd),4194304,a7,new A.a_(t.bR),a8,a9,b0,b1,b2,b4,b5,b6,b7,b8,b9,c1,c2,c3,c4,c6,c5,new A.bD(s),r,q,b3,p,a6,o,new A.a_(t.hf),new A.a_(t.dl),new A.a_(t.eG),A.A(a5,t.pi),c0,n,m,l,k,j,i,h,g)
a6=t.N
d=A.A(a6,a6)
a7=new Uint8Array(36)
a8=new Uint8Array(16)
a9=new Uint8Array(65536)
b0=new Uint32Array(0)
b1=new Uint8Array(0)
b2=new Uint32Array(0)
b3=new Uint8Array(0)
c=new A.hy(null,5,A.A(a6,t.aP),A.lO(a6),A.A(a6,t.bQ),a7,a8,a9,b0,b1,b2,b3)
a7=new Int32Array(16384)
b=new A.hP(a7,new Uint8Array(131072))
a=A.A(a6,t.i3)
a4.a=a4.b=null
a0=A.A(a6,t.hs)
a1=A.A(a6,a5)
a2=new A.ii()
$.mC()
a5=$.lV.$0()
a2.a=a5
a2.b=null
a3=A.hX(65536)
a4.c=new Uint32Array(0)
a4.d=a4.e=a4.f=0
a4.r=new Uint8Array(0)
a4.w=new Uint32Array(0)
a4.x=null
a5=new A.le(a2)
a6=new A.ld(a4,a3)
a7=new A.lg(a3)
a8=new A.lh(a4,a3)
a9=new A.lt(a,a1,a0)
b0=new A.lk(a,a0,c,a1,e)
b1=new A.ls(d,c7)
b2=c7.a
new A.df(b2,A.m(b2).i("df<1>")).kI(new A.la(a4,c,a,a0,a1,e,a3,c7,new A.lj(a,e,a0,a1,d),d,a9,a6,a7,a8,b0,b1,a2,a5,b,new A.lm(c7,c,new A.lc(),new A.lf(),a8,b0,a6,a3,a9,a,b1,b,a2,e,a5,a7),new A.lr(a4,new Int32Array(7),new A.li(a4,e),c7,a3,new A.ll(a4,a,a0,a1,e),c,a6,a,b1,a9,a2,e,a8)))},
le:function le(a){this.a=a},
ld:function ld(a,b){this.a=a
this.b=b},
lg:function lg(a){this.a=a},
lc:function lc(){},
lf:function lf(){},
lh:function lh(a,b){this.a=a
this.b=b},
li:function li(a,b){this.a=a
this.b=b},
ll:function ll(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lt:function lt(a,b,c){this.a=a
this.b=b
this.c=c},
lu:function lu(a,b){this.a=a
this.b=b},
lk:function lk(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lj:function lj(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ls:function ls(a,b){this.a=a
this.b=b},
lr:function lr(a,b,c,d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n},
lm:function lm(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p},
lq:function lq(a){this.a=a},
lo:function lo(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
ln:function ln(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
lp:function lp(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
la:function la(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1},
lb:function lb(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
aZ:function aZ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ok(b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9
if(b1===0)return
b6.am(b2)
s=b3?b1:b1-1
if(!b4){r=b0.length
if(b7!=null){q=b7.a
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=q[4]
k=q[5]
if(0>=r)return A.a(b0,0)
j=b0[0]
if(1>=r)return A.a(b0,1)
i=b0[1]
b6.v(p*j+n*i+l,o*j+m*i+k)
for(h=1;h<=s;++h,i=a0,j=a){g=(h-1)*6
f=(h===b1?0:h)*6
q=g+4
if(!(q>=0&&q<r))return A.a(b0,q)
e=b0[q]
q=g+5
if(!(q>=0&&q<r))return A.a(b0,q)
d=b0[q]
q=f+2
if(!(q<r))return A.a(b0,q)
c=b0[q]
q=f+3
if(!(q<r))return A.a(b0,q)
b=b0[q]
if(!(f<r))return A.a(b0,f)
a=b0[f]
q=f+1
if(!(q<r))return A.a(b0,q)
a0=b0[q]
q=Math.abs(e)<=0.0001&&Math.abs(d)<=0.0001&&Math.abs(c)<=0.0001&&Math.abs(b)<=0.0001
a1=p*a+n*a0
a2=o*a+m*a0
if(q)b6.v(a1+l,a2+k)
else{if(!(g>=0&&g<r))return A.a(b0,g)
a3=b0[g]+e
q=g+1
if(!(q<r))return A.a(b0,q)
a4=b0[q]+d
a5=a+c
a6=a0+b
b6.a4(p*j+n*i+l,o*j+m*i+k,p*a3+n*a4+l,o*a3+m*a4+k,p*a5+n*a6+l,o*a5+m*a6+k,a1+l,a2+k,b5)}}}else{if(0>=r)return A.a(b0,0)
j=b0[0]
if(1>=r)return A.a(b0,1)
i=b0[1]
b6.v(j,i)
for(h=1;h<=s;++h,i=a0,j=a){g=(h-1)*6
f=(h===b1?0:h)*6
q=g+4
if(!(q>=0&&q<r))return A.a(b0,q)
e=b0[q]
q=g+5
if(!(q>=0&&q<r))return A.a(b0,q)
d=b0[q]
q=f+2
if(!(q<r))return A.a(b0,q)
c=b0[q]
q=f+3
if(!(q<r))return A.a(b0,q)
b=b0[q]
if(!(f<r))return A.a(b0,f)
a=b0[f]
q=f+1
if(!(q<r))return A.a(b0,q)
a0=b0[q]
if(Math.abs(e)<=0.0001&&Math.abs(d)<=0.0001&&Math.abs(c)<=0.0001&&Math.abs(b)<=0.0001)b6.v(a,a0)
else{if(!(g>=0&&g<r))return A.a(b0,g)
q=b0[g]
a1=g+1
if(!(a1<r))return A.a(b0,a1)
b6.a4(j,i,q+e,b0[a1]+d,a+c,a0+b,a,a0,b5)}}}}else if(b7!=null){r=b7.a
p=r[0]
o=r[1]
n=r[2]
m=r[3]
l=r[4]
k=r[5]
r=(b3?0:b1-1)*6
q=b0.length
if(!(r>=0&&r<q))return A.a(b0,r)
j=b0[r];++r
if(!(r<q))return A.a(b0,r)
i=b0[r]
b6.v(p*j+n*i+l,o*j+m*i+k)
for(h=1;h<=s;++h,i=a0,j=a){a7=b1-h
if(b3){a8=B.c.aa(a7+1,b1)
a9=B.c.aa(a7,b1)
a7=a8}else a9=a7-1
g=a7*6
f=a9*6
r=g+2
if(!(r>=0&&r<q))return A.a(b0,r)
e=b0[r]
r=g+3
if(!(r>=0&&r<q))return A.a(b0,r)
d=b0[r]
r=f+4
if(!(r>=0&&r<q))return A.a(b0,r)
c=b0[r]
r=f+5
if(!(r>=0&&r<q))return A.a(b0,r)
b=b0[r]
if(!(f>=0&&f<q))return A.a(b0,f)
a=b0[f]
r=f+1
if(!(r<q))return A.a(b0,r)
a0=b0[r]
r=Math.abs(e)<=0.0001&&Math.abs(d)<=0.0001&&Math.abs(c)<=0.0001&&Math.abs(b)<=0.0001
a1=p*a+n*a0
a2=o*a+m*a0
if(r)b6.v(a1+l,a2+k)
else{if(!(g>=0&&g<q))return A.a(b0,g)
a3=b0[g]+e
r=g+1
if(!(r<q))return A.a(b0,r)
a4=b0[r]+d
a5=a+c
a6=a0+b
b6.a4(p*j+n*i+l,o*j+m*i+k,p*a3+n*a4+l,o*a3+m*a4+k,p*a5+n*a6+l,o*a5+m*a6+k,a1+l,a2+k,b5)}}}else{r=(b3?0:b1-1)*6
q=b0.length
if(!(r>=0&&r<q))return A.a(b0,r)
j=b0[r];++r
if(!(r<q))return A.a(b0,r)
i=b0[r]
b6.v(j,i)
for(h=1;h<=s;++h,i=a0,j=a){a7=b1-h
if(b3){a8=B.c.aa(a7+1,b1)
a9=B.c.aa(a7,b1)
a7=a8}else a9=a7-1
g=a7*6
f=a9*6
r=g+2
if(!(r>=0&&r<q))return A.a(b0,r)
e=b0[r]
r=g+3
if(!(r>=0&&r<q))return A.a(b0,r)
d=b0[r]
r=f+4
if(!(r>=0&&r<q))return A.a(b0,r)
c=b0[r]
r=f+5
if(!(r>=0&&r<q))return A.a(b0,r)
b=b0[r]
if(!(f>=0&&f<q))return A.a(b0,f)
a=b0[f]
r=f+1
if(!(r<q))return A.a(b0,r)
a0=b0[r]
if(Math.abs(e)<=0.0001&&Math.abs(d)<=0.0001&&Math.abs(c)<=0.0001&&Math.abs(b)<=0.0001)b6.v(a,a0)
else{if(!(g>=0&&g<q))return A.a(b0,g)
r=b0[g]
a1=g+1
if(!(a1<q))return A.a(b0,a1)
b6.a4(j,i,r+e,b0[a1]+d,a+c,a0+b,a,a0,b5)}}}b6.ak()},
oi(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
for(s=0,r=0;r<a3.r;++r){q=a3.c
if(!(r<q.length))return A.a(q,r)
p=q[r]
q=a3.d
if(!(r<q.length))return A.a(q,r)
o=q[r]
n=o-p
if(n<2)continue
q=a3.e
if(!(r<q.length))return A.a(q,r)
m=q[r]===1
l=m?n:n-1
k=a7.b0(l+1)
k.$flags&2&&A.d(k)
q=k.length
if(0>=q)return A.a(k,0)
k[0]=0
for(j=0;j<l;j=h){i=p+j
h=j+1
g=p+B.c.aa(h,n)
if(!(j<q))return A.a(k,j)
f=k[j]
e=a3.a
d=e.length
if(!(g>=0&&g<d))return A.a(e,g)
c=e[g]
if(!(i>=0&&i<d))return A.a(e,i)
e=c-e[i]
c=a3.b
d=c.length
if(!(g<d))return A.a(c,g)
b=c[g]
if(!(i<d))return A.a(c,i)
c=b-c[i]
c=Math.sqrt(e*e+c*c)
k.$flags&2&&A.d(k)
if(!(h<q))return A.a(k,h)
k[h]=f+c}if(!(l<q))return A.a(k,l)
a=k[l]
a0=Math.max(0,a4-s)
a1=Math.min(a,a5-s)
if(a1>a0+1e-7)if(m&&a0<=1e-7&&a1>=a-1e-7){a6.am(!0)
for(a2=p;a2<o;++a2){q=a3.a
if(!(a2>=0&&a2<q.length))return A.a(q,a2)
q=q[a2]
f=a3.b
if(!(a2<f.length))return A.a(f,a2)
a6.v(q,f[a2])}a6.ak()}else A.ku(a3,p,n,m,k,l,a0,a1,a6,!1,!1)
s+=a
if(s>=a5)break}},
ku(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a5-1
for(s=a4.length,r=0;r<a;){q=B.c.O(r+a,1)
p=q+1
if(!(p<s))return A.a(a4,p)
if(a4[p]<=a6)r=p
else a=q}if(!a9)a8.am(!1)
o=a1+r
p=r+1
n=a1+B.c.aa(p,a2)
if(!(p>=0&&p<s))return A.a(a4,p)
p=a4[p]
if(!(r>=0&&r<s))return A.a(a4,r)
m=a4[r]
l=p-m
k=l<=1e-12?0:B.d.I((a6-m)/l,0,1)
p=a0.a
m=p.length
if(!(o>=0&&o<m))return A.a(p,o)
j=p[o]
if(!(n>=0&&n<m))return A.a(p,n)
p=p[n]
m=a0.b
i=m.length
if(!(o<i))return A.a(m,o)
h=m[o]
if(!(n<i))return A.a(m,n)
a8.v(j+(p-j)*k,h+(m[n]-h)*k)
for(g=r;g<a5;g=f){f=g+1
if(!(f<s))return A.a(a4,f)
e=a4[f]
d=a1+g
c=a1+B.c.aa(f,a2)
if(a7<=e+1e-9){if(!(g<s))return A.a(a4,g)
p=a4[g]
b=e-p
s=b<=1e-12?0:B.d.I((a7-p)/b,0,1)
p=a0.a
m=p.length
if(!(d>=0&&d<m))return A.a(p,d)
j=p[d]
if(!(c>=0&&c<m))return A.a(p,c)
p=p[c]
m=a0.b
i=m.length
if(!(d<i))return A.a(m,d)
h=m[d]
if(!(c<i))return A.a(m,c)
a8.v(j+(p-j)*s,h+(m[c]-h)*s)
break}p=a0.a
if(!(c>=0&&c<p.length))return A.a(p,c)
p=p[c]
m=a0.b
if(!(c<m.length))return A.a(m,c)
a8.v(p,m[c])}if(!b0)a8.ak()},
rV(b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=b2.length
if(b0===0||!isFinite(b3)||b3<=0||!isFinite(b4))return
s=B.d.aa(b4,b3)
r=b0-1
q=s
p=0
for(;;){if(!(p<b0))return A.a(b2,p)
o=b2[p]
if(!(q>=o&&p<r))break;++p
q-=o}for(n=0;n<b1.r;++n){r=b1.c
if(!(n<r.length))return A.a(r,n)
m=r[n]
r=b1.d
if(!(n<r.length))return A.a(r,n)
l=r[n]
k=l-m
if(k<2)continue
r=b1.e
if(!(n<r.length))return A.a(r,n)
j=r[n]===1
i=j?k:k-1
h=b6.b0(i+1)
h.$flags&2&&A.d(h)
r=h.length
if(0>=r)return A.a(h,0)
h[0]=0
for(g=0;g<i;g=e){f=m+g
e=g+1
d=m+B.c.aa(e,k)
if(!(g<r))return A.a(h,g)
o=h[g]
c=b1.a
b=c.length
if(!(d>=0&&d<b))return A.a(c,d)
a=c[d]
if(!(f>=0&&f<b))return A.a(c,f)
c=a-c[f]
a=b1.b
b=a.length
if(!(d<b))return A.a(a,d)
a0=a[d]
if(!(f<b))return A.a(a,f)
a=a0-a[f]
a=Math.sqrt(c*c+a*a)
if(!(e<r))return A.a(h,e)
h[e]=o+a}if(!(i<r))return A.a(h,i)
a1=h[i]
if(a1<=1e-7)continue
if(a1+b3<=a1)continue
a2=b2[p]-q
if(a2<0)a2=0
for(r=a1-1e-7,a3=p,a4=0,a5=0,a6=0;a4<r;){a7=Math.min(a1,a4+a2)
if((a3&1)===0)if(a7>a4+1e-7)if(j&&a4===0){if(a7===a1){b5.am(!0)
for(a8=m;a8<l;++a8){r=b1.a
if(!(a8>=0&&a8<r.length))return A.a(r,a8)
r=r[a8]
o=b1.b
if(!(a8<o.length))return A.a(o,a8)
b5.v(r,o[a8])}b5.ak()
break}a5=a7}else{a9=a5>0&&a7===a1
A.ku(b1,m,k,j,h,i,a4,a7,b5,!1,a9)
if(a9){A.ku(b1,m,k,!0,h,i,0,a5,b5,!0,!1)
a5=0}}if(a7<=a4){++a6
if(a6>=b0)break}else{a4=a7
a6=0}a3=(a3+1)%b0
a2=b2[a3]
if(!isFinite(a2)||a2<0)a2=0}if(a5>0)A.ku(b1,m,k,!0,h,i,0,a5,b5,!1,!1)}},
by(a,b,c,d,e,f,g,h,i,j){var s,r,q=f+h,p=g+i,o=q*q+p*p
if(o>1e-12&&j<5){s=1/Math.sqrt(o)
q*=s
p*=s
if(b*(1-(f*q+g*p))>c){r=j+1
A.by(a,b,c,d,e,f,g,q,p,r)
a.v(d+b*q,e+b*p)
A.by(a,b,c,d,e,q,p,h,i,r)
return}}if(j===0)a.v(d+b*h,e+b*i)},
mn(a,b,c,d,e,f,g,h,i){A.by(a,b,c,d,e,f,g,h,i,0)
a.v(d+b*h,e+b*i)},
kO(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a8?-1:1,d=b.length
if(!(a4>=0&&a4<d))return A.a(b,a4)
s=b[a4]*e
r=c.length
if(!(a4<r))return A.a(c,a4)
q=c[a4]*e
if(!(a5>=0&&a5<d))return A.a(b,a5)
p=b[a5]*e
if(!(a5<r))return A.a(c,a5)
o=c[a5]*e
n=-q
m=-o
l=s*p+q*o
k=s*o-q*p
j=a6+a0*n
i=a7+a0*s
h=a6+a0*m
g=a7+a0*p
if(Math.abs(k)<0.0001&&l>0){a.v((j+h)*0.5,(i+g)*0.5)
return}if(k>=0)d=!(k<0.0001&&l<-0.999)
else d=!1
if(d){a.v(j,i)
a.v(a6,a7)
a.v(h,g)
return}if(a3===1){d=1+l
d=d>0.000001&&2<=a1*d}else d=!1
if(d){f=a0/(1+l)
a.v(a6+(n+m)*f,a7+(s+p)*f)}else if(a3===2){a.v(j,i)
if(l<-0.999){A.mn(a,a0,a2,a6,a7,n,s,s,q)
A.mn(a,a0,a2,a6,a7,s,q,m,p)}else A.mn(a,a0,a2,a6,a7,n,s,m,p)}else{a.v(j,i)
a.v(h,g)}},
oh(e6,e7,e8,e9,f0,f1,f2,f3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5
if(e7<=0)return
if(f3.a)s=f3.ho(e6,e7,e8,e9,f0,f1,f2)
else s=!1
if(s)return
r=f0*f0
q=f1>0?f1*0.5:0.12
for(s=e8===2,p=e8===3,o=f3.d,n=f3.e,m=f3.b,l=f3.c,k=e7*0,j=e7*-1,i=0;i<e6.r;++i){h=e6.c
if(!(i<h.length))return A.a(h,i)
g=h[i]
h=e6.d
if(!(i<h.length))return A.a(h,i)
f=h[i]
e=f-g
if(e<=0)continue
h=e6.e
if(!(i<h.length))return A.a(h,i)
d=h[i]===1
c=m.b0(e)
b=l.b0(e)
for(h=e6.a,a=h.length,a0=e6.b,a1=a0.length,a2=c.length,a3=b.length,a4=c.$flags|0,a5=b.$flags|0,a6=g,a7=0;a6<f;++a6){if(!(a6>=0&&a6<a))return A.a(h,a6)
a8=h[a6]
if(!(a6<a1))return A.a(a0,a6)
a9=a0[a6]
if(a7!==0){b0=a7-1
if(!(b0>=0&&b0<a2))return A.a(c,b0)
b1=c[b0]
if(!(b0<a3))return A.a(b,b0)
b0=Math.abs(a8-b1)+Math.abs(a9-b[b0])>=0.000001}else b0=!0
if(b0){a4&2&&A.d(c)
if(!(a7<a2))return A.a(c,a7)
c[a7]=a8
b2=a7+1
a5&2&&A.d(b)
if(!(a7<a3))return A.a(b,a7)
b[a7]=a9
a7=b2}}h=!1
if(d)if(a7>1){if(0>=a2)return A.a(c,0)
h=c[0]
a=a7-1
if(!(a<a2))return A.a(c,a)
a0=c[a]
if(0>=a3)return A.a(b,0)
a1=b[0]
if(!(a<a3))return A.a(b,a)
a=Math.abs(h-a0)+Math.abs(a1-b[a])<0.000001
h=a}if(h)--a7
if(a7===0)continue
if(a7===1){if(0>=a2)return A.a(c,0)
b3=c[0]
if(0>=a3)return A.a(b,0)
b4=b[0]
if(s){f2.am(!0)
h=b3+e7
f2.v(h,b4)
A.by(f2,e7,q,b3,b4,1,0,0,-1,0)
a=b3+k
f2.v(a,b4+j)
A.by(f2,e7,q,b3,b4,0,-1,-1,0,0)
a0=b4+k
f2.v(b3+j,a0)
A.by(f2,e7,q,b3,b4,-1,0,0,1,0)
f2.v(a,b4+e7)
A.by(f2,e7,q,b3,b4,0,1,1,0,0)
f2.v(h,a0)
f2.ak()}else if(p){f2.am(!0)
h=b3-e7
a=b4-e7
f2.v(h,a)
a0=b4+e7
f2.v(h,a0)
h=b3+e7
f2.v(h,a0)
f2.v(h,a)
f2.ak()}continue}b5=d?a7:a7-1
b6=o.b0(b5)
b7=n.b0(b5)
for(h=b6.$flags|0,a=b7.$flags|0,b8=0;b8<b5;b8=b9){b9=b8+1
c0=b9===a7?0:b9
if(!(c0<a2))return A.a(c,c0)
a0=c[c0]
if(!(b8<a2))return A.a(c,b8)
c1=a0-c[b8]
if(!(c0<a3))return A.a(b,c0)
a0=b[c0]
if(!(b8<a3))return A.a(b,b8)
c2=a0-b[b8]
c3=Math.sqrt(c1*c1+c2*c2)
if(c3>1e-9){h&2&&A.d(b6)
if(!(b8<b6.length))return A.a(b6,b8)
b6[b8]=c1/c3
a&2&&A.d(b7)
if(!(b8<b7.length))return A.a(b7,b8)
b7[b8]=c2/c3}else{h&2&&A.d(b6)
if(!(b8<b6.length))return A.a(b6,b8)
b6[b8]=0
a&2&&A.d(b7)
if(!(b8<b7.length))return A.a(b7,b8)
b7[b8]=0}}if(d){f2.am(!0)
for(c4=b5-1,c5=0;c5<a7;++c5){c6=c5===0?c4:c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kO(f2,b6,b7,e7,r,q,e9,c6,c5,h,b[c5],!1)}f2.ak()
f2.am(!0)
for(c5=a7-1;c5>=0;--c5){c7=c5===0?c4:c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kO(f2,b6,b7,e7,r,q,e9,c5,c7,h,b[c5],!0)}f2.ak()}else{f2.am(!0)
if(0>=a2)return A.a(c,0)
h=c[0]
a=b7.length
if(0>=a)return A.a(b7,0)
a0=b7[0]
c8=h+e7*-a0
if(0>=a3)return A.a(b,0)
h=b[0]
a1=b6.length
if(0>=a1)return A.a(b6,0)
a4=e7*b6[0]
c9=h+a4
if(p)f2.v(c8-a4,c9-e7*a0)
else f2.v(c8,c9)
for(h=a7-1,c5=1;c5<h;++c5){if(!(c5<a2))return A.a(c,c5)
a0=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kO(f2,b6,b7,e7,r,q,e9,c5-1,c5,a0,b[c5],!1)}d0=b5-1
if(!(h>=0&&h<a2))return A.a(c,h)
d1=c[h]
if(!(h<a3))return A.a(b,h)
d2=b[h]
if(!(d0>=0&&d0<a1))return A.a(b6,d0)
d3=b6[d0]
if(!(d0<a))return A.a(b7,d0)
d4=b7[d0]
h=-d4
a=e7*h
d5=d1+a
a0=e7*d3
d6=d2+a0
d7=d1-a
d8=d2-a0
if(p){h=e7*d4
f2.v(d5+a0,d6+h)
f2.v(d7+a0,d8+h)}else if(s){f2.v(d5,d6)
A.by(f2,e7,q,d1,d2,h,d3,d3,d4,0)
h=e7*d4
f2.v(d1+a0,d2+h)
a0=-d3
A.by(f2,e7,q,d1,d2,d3,d4,d4,a0,0)
f2.v(d1+h,d2+e7*a0)}else{f2.v(d5,d6)
f2.v(d7,d8)}for(c5=a7-2;c5>=1;c5=d9){d9=c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kO(f2,b6,b7,e7,r,q,e9,c5,d9,h,b[c5],!0)}e0=c[0]
e1=b[0]
e2=b6[0]
e3=b7[0]
h=-e3
a=e7*h
e4=e0-a
a0=e7*e2
e5=e1-a0
if(p)f2.v(e4-a0,e5-e7*e3)
else if(s){f2.v(e4,e5)
a1=-e2
A.by(f2,e7,q,e0,e1,e3,a1,a1,h,0)
f2.v(e0+e7*a1,e1+a)
A.by(f2,e7,q,e0,e1,a1,h,h,e2,0)
f2.v(e0+a,e1+a0)}else f2.v(e4,e5)
f2.ak()}}},
il:function il(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null},
n5(a,b){var s,r=B.c.bj(1,B.c.gjX(2*b-1)),q=a.length
if(q>=r)s=q>8192&&q>4*r
else s=!0
if(s)return new Int32Array(r)
B.f.aw(a,0,q,0)
return a},
rO(a,b,c,d,e){var s,r,q,p,o
if(a===d||b===d)throw A.b(A.a2("Polygon result must be distinct from the inputs",null))
d.l(0)
if(c===1){d.aC(a,1,0,0,1,0,0)
d.aC(b,1,0,0,1,0,0)
return!0}s=A.o5(a)
r=s==null
if(!r&&!isFinite(s.a[0]))return!1
q=A.o5(b)
p=q==null
if(!p&&!isFinite(q.a[0]))return!1
if(r){if(c===3||c===4||p)return!0
return A.mm(a,b,c,d,e,!1,!1)}if(p){if(c===4)return!0
return A.mm(a,b,c,d,e,!1,!1)}r=s.a
p=r[2]
o=q.a
if((p<o[0]-0.000006||o[2]<r[0]-0.000006||r[3]<o[1]-0.000006||o[3]<r[1]-0.000006)&&c===4)return!0
return A.mm(a,b,c,d,e,!1,!1)},
o5(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
for(s=a1.r,r=a1.a,q=r.length,p=a1.b,o=p.length,n=a1.c,m=n.length,l=a1.d,k=l.length,j=1/0,i=1/0,h=-1/0,g=-1/0,f=0,e=0;e<s;++e){if(!(e<m))return A.a(n,e)
d=n[e]
if(!(e<k))return A.a(l,e)
c=l[e]
if(c-d<3)continue;++f
for(b=d;b<c;++b){if(!(b>=0&&b<q))return A.a(r,b)
a=r[b]
if(!(b<o))return A.a(p,b)
a0=p[b]
if(!isFinite(a)||!isFinite(a0)||Math.abs(a)>1e7||Math.abs(a0)>1e7)return B.bi
if(a<j)j=a
if(a0<i)i=a0
if(a>h)h=a
if(a0>g)g=a0}}if(f===0||!isFinite(j))return null
return new A.bX([j,i,h,g])},
mm(p0,p1,p2,p3,p4,p5,p6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1,o2,o3,o4,o5,o6,o7,o8,o9={}
o9.a=o9.b=0
s=p4.z
B.a.l(s)
r=new A.kG(o9,p4)
if(!r.$2(p0,1)||!r.$2(p1,0))return!1
if(o9.b===0)return!0
B.a.b5(s,new A.kH(p4))
q=p4.Q
B.a.l(q)
for(p=p4.as,o=0,n=0;n<o9.b;++n){if(!(n<s.length))return A.a(s,n)
m=s[n]
l=p4.a
if(!(m<l.length))return A.a(l,m)
k=l[m]
l=p4.b
if(!(m<l.length))return A.a(l,m)
j=l[m]
l=p4.c
if(!(m<l.length))return A.a(l,m)
i=l[m]
l=p4.d
if(!(m<l.length))return A.a(l,m)
h=l[m]
l=p4.e
if(!(m<l.length))return A.a(l,m)
g=l[m]
l=p4.f
if(!(m<l.length))return A.a(l,m)
f=l[m]
e=i-k
d=h-j
c=e*e+d*d
b=1/Math.sqrt(c)
a=B.d.I(0.0000025*b,1e-12,0.49)
for(a0=0.000006*b,l=g-0.000006,a1=k-0.000006,a2=1/c,a3=1-a,a4=1+a0,a5=-a0,a6=0,a7=0;a8=q.length,a7<a8;++a7){a9=q[a7]
b0=p4.c
if(a9>>>0!==a9||a9>=b0.length)return A.a(b0,a9)
b1=b0[a9]
if(b1<a1)continue
b2=a6+1
if(!(a6<a8))return A.a(q,a6)
q[a6]=a9
a8=p4.f
if(a9>>>0!==a9||a9>=a8.length)return A.a(a8,a9)
b3=a8[a9]
a8=p4.e
if(a9>>>0!==a9||a9>=a8.length)return A.a(a8,a9)
b4=a8[a9]
if(b3<l||f<b4-0.000006){a6=b2
continue}a8=p4.a
if(a9>>>0!==a9||a9>=a8.length)return A.a(a8,a9)
b5=a8[a9]
a8=p4.b
if(a9>>>0!==a9||a9>=a8.length)return A.a(a8,a9)
b6=a8[a9]
a8=p4.d
if(a9>>>0!==a9||a9>=a8.length)return A.a(a8,a9)
b7=a8[a9]
b8=b1-b5
b9=b7-b6
c0=b8*b8+b9*b9
c1=1/Math.sqrt(c0)
c2=B.d.I(0.0000025*c1,1e-12,0.49)
c3=e*b9-d*b8
a8=Math.abs(c3*b*c1)
if(a8<=0.000001){b0=b5-k
c4=b6-j
c5=Math.abs(b0*d-c4*e)*b
c6=b1-k
c7=b7-j
c8=Math.abs(c6*d-c7*e)*b
c9=k-b5
d0=j-b6
d1=Math.abs(c9*b9-d0*b8)*c1
d2=i-b5
d3=h-b6
d4=Math.abs(d2*b9-d3*b8)*c1
d5=c5<=0.000006
if(d5||c8<=0.000006||d1<=0.000006||d4<=0.000006){d6=1/c0
if(d5){d7=(b0*e+c4*d)*a2
if(d7>a&&d7<a3){++o
if(o>32768)return!1
if(!(m<p.length))return A.a(p,m)
B.a.j(p[m],d7)}}if(c8<=0.000006){d7=(c6*e+c7*d)*a2
if(d7>a&&d7<a3){++o
if(o>32768)return!1
if(!(m<p.length))return A.a(p,m)
B.a.j(p[m],d7)}}if(d1<=0.000006){d8=(c9*b8+d0*b9)*d6
if(d8>c2&&d8<1-c2){++o
if(o>32768)return!1
if(a9>>>0!==a9||a9>=p.length)return A.a(p,a9)
B.a.j(p[a9],d8)}}if(d4<=0.000006){d8=(d2*b8+d3*b9)*d6
if(d8>c2&&d8<1-c2){++o
if(o>32768)return!1
if(a9>>>0!==a9||a9>=p.length)return A.a(p,a9)
B.a.j(p[a9],d8)}}}if(!(c5<=0.0000025&&c8<=0.0000025))d9=d1<=0.0000025&&d4<=0.0000025
else d9=!0
if(d9||a8<=1e-13){a6=b2
continue}}e0=b5-k
e1=b6-j
e2=1/c3
d7=(e0*b9-e1*b8)*e2
d8=(e0*d-e1*e)*e2
e3=0.000006*c1
if(d7>=a5&&d7<=a4&&d8>=-e3&&d8<=1+e3){e4=B.d.I(d7,0,1)
e5=B.d.I(d8,0,1)
a8=k+e4*e-(b5+e5*b8)
b0=j+e4*d-(b6+e5*b9)
if(a8*a8+b0*b0<=14400000000000002e-26){if(e4>a&&e4<a3){++o
if(o>32768)return!1
if(!(m<p.length))return A.a(p,m)
B.a.j(p[m],e4)}if(e5>c2&&e5<1-c2){++o
if(o>32768)return!1
if(a9>>>0!==a9||a9>=p.length)return A.a(p,a9)
B.a.j(p[a9],e5)}}}a6=b2}B.a.sm(q,a6)
B.a.j(q,m)}e6=p4.at
B.a.l(e6)
e7=p4.ax
B.a.l(e7)
e8=p4.ay
B.a.l(e8)
s=o9.b
p4.ch=A.n5(p4.ch,2*s+o)
p4.cx=A.n5(p4.cx,s+o)
s=p4.CW
l=p4.ch
a1=l.length
a3=a1/2|0
if(s.length!==a3)s=p4.CW=new Int32Array(a3)
e9=new A.kN(a1-1,l,s,e6,e7,e8)
f0=p4.cy
B.a.l(f0)
f1=p4.db
B.a.l(f1)
f2=p4.dx
B.a.l(f2)
f3=p4.dy
B.a.l(f3)
f4=p4.cx
for(m=0;m<o9.b;++m){s=p4.a
if(!(m<s.length))return A.a(s,m)
f5=s[m]
s=p4.b
if(!(m<s.length))return A.a(s,m)
f6=s[m]
s=p4.c
if(!(m<s.length))return A.a(s,m)
f7=s[m]
s=p4.d
if(!(m<s.length))return A.a(s,m)
f8=s[m]
s=p4.x
if(!(m<s.length))return A.a(s,m)
f9=s[m]
s=p4.r
if(!(m<s.length))return A.a(s,m)
g0=s[m]
s=p4.w
if(!(m<s.length))return A.a(s,m)
g1=s[m]
s=f9===1
g2=s?g0:g1
g3=s?g1:g0
a3=p4.y
if(!(m<a3.length))return A.a(a3,m)
g4=a3[m]!==0
if(!(m<p.length))return A.a(p,m)
g5=p[m]
g6=e9.$3(f5,f6,g2)
if(g5.length!==0){B.a.eA(g5)
for(a3=f7-f5,a4=f8-f6,g7=0,g8=0;g8<g5.length;++g8){d7=g5[g8]
if(d7-g7<=1e-9||1-d7<=1e-9)continue
g9=s?d7:1-d7
h0=e9.$3(f5+a3*d7,f6+a4*d7,g0+g9)
if(h0!==g6){a5=g4?f9:0
if(!A.nK(g6,h0,a5,g4?0:f9,e6,e7,f0,f1,f2,f3,f4))return!1
g7=d7
g6=h0}}}h1=e9.$3(f7,f8,g3)
if(h1!==g6){s=g4?f9:0
if(!A.nK(g6,h1,s,g4?0:f9,e6,e7,f0,f1,f2,f3,f4))return!1}}h2=f0.length
if(h2===0)return!0
h3=p4.fr
B.a.l(h3)
h4=p4.fx
B.a.l(h4)
h5=p4.fy
B.a.l(h5)
h6=p4.go
B.a.l(h6)
for(h7=0;h7<h2;++h7){if(!(h7<f2.length))return A.a(f2,h7)
if(f2[h7]===0){if(!(h7<f3.length))return A.a(f3,h7)
s=f3[h7]===0}else s=!1
if(s)continue
if(!(h7<f0.length))return A.a(f0,h7)
d8=f0[h7]
if(!(h7<f1.length))return A.a(f1,h7)
h8=f1[h7]
s=e6.length
if(!(h8>=0&&h8<s))return A.a(e6,h8)
p=e6[h8]
if(!(d8>=0&&d8<s))return A.a(e6,d8)
h9=p-e6[d8]
p=e7.length
if(!(h8<p))return A.a(e7,h8)
s=e7[h8]
if(!(d8<p))return A.a(e7,d8)
if(h9>=Math.abs(s-e7[d8]))B.a.j(h5,h7)
else B.a.j(h6,h7)
if(h9>0)B.a.j(h3,h7)
s=e7.length
if(!(d8<s))return A.a(e7,d8)
p=e7[d8]
if(!(h8<s))return A.a(e7,h8)
if(p!==e7[h8])B.a.j(h4,h7)}if(h5.length===0&&h6.length===0)return!0
B.a.b5(h3,new A.kI(e6,f0))
B.a.b5(h5,new A.kJ(e6,f0,f1))
B.a.b5(h4,new A.kK(e7,f0,f1))
B.a.b5(h6,new A.kL(e7,f0,f1))
i0=p4.k2
B.a.l(i0)
i1=p4.k3
B.a.l(i1)
i2=p4.k4
B.a.l(i2)
i3=new A.kF(i0,i1,i2)
i4=p4.id
B.a.l(i4)
i5=h3.length
for(i6=0,n=0;n<h5.length;++n){h7=h5[n]
if(!(h7<f0.length))return A.a(f0,h7)
d8=f0[h7]
if(!(h7<f1.length))return A.a(f1,h7)
h8=f1[h7]
s=e6.length
if(!(d8>=0&&d8<s))return A.a(e6,d8)
i7=e6[d8]
if(!(h8>=0&&h8<s))return A.a(e6,h8)
e0=e6[h8]
s=e7.length
if(!(d8<s))return A.a(e7,d8)
i8=e7[d8]
if(!(h8<s))return A.a(e7,h8)
i9=0.5*(i7+e0)
j0=0.5*(i8+e7[h8])
while(i6<i5){if(!(i6>=0&&i6<h3.length))return A.a(h3,i6)
j1=h3[i6]
if(!(j1<f0.length))return A.a(f0,j1)
s=f0[j1]
if(!(s>=0&&s<e6.length))return A.a(e6,s)
if(e6[s]>i9)break
B.a.j(i4,j1);++i6}for(j2=0,j3=0,a6=0,a7=0;a7<i4.length;++a7){j4=i4[a7]
s=B.a.h(f0,j4)
if(!(s>=0&&s<e6.length))return A.a(e6,s)
j5=e6[s]
s=B.a.h(f1,j4)
if(!(s>=0&&s<e6.length))return A.a(e6,s)
j6=e6[s]
if(j6<=i9)continue
b2=a6+1
if(!(a6<i4.length))return A.a(i4,a6)
i4[a6]=j4
if(j4===h7){a6=b2
continue}s=B.a.h(f0,j4)
if(!(s>=0&&s<e7.length))return A.a(e7,s)
j7=e7[s]
s=B.a.h(f1,j4)
if(!(s>=0&&s<e7.length))return A.a(e7,s)
if((i9-j5)*(e7[s]-j7)<(j0-j7)*(j6-j5)){j2+=B.a.h(f2,j4)
j3+=B.a.h(f3,j4)}a6=b2}B.a.sm(i4,a6)
if(!(h7<f2.length))return A.a(f2,h7)
s=f2[h7]
if(!(h7<f3.length))return A.a(f3,h7)
p=f3[h7]
j8=A.kt(j2!==0,j3!==0,p2)
j9=A.kt(j2+s!==0,j3+p!==0,p2)
if(j8===j9)continue
if(j9)i3.$2(d8,h8)
else i3.$2(h8,d8)}k0=p4.k1
B.a.l(k0)
k1=h4.length
for(k2=0,n=0;n<h6.length;++n){h7=h6[n]
if(!(h7<f0.length))return A.a(f0,h7)
d8=f0[h7]
if(!(h7<f1.length))return A.a(f1,h7)
h8=f1[h7]
s=e6.length
if(!(d8>=0&&d8<s))return A.a(e6,d8)
i7=e6[d8]
if(!(h8>=0&&h8<s))return A.a(e6,h8)
e0=e6[h8]
s=e7.length
if(!(d8<s))return A.a(e7,d8)
i8=e7[d8]
if(!(h8<s))return A.a(e7,h8)
e1=e7[h8]
i9=0.5*(i7+e0)
j0=0.5*(i8+e1)
while(k2<k1){if(!(k2>=0&&k2<h4.length))return A.a(h4,k2)
j1=h4[k2]
if(!(j1<f0.length))return A.a(f0,j1)
k3=f0[j1]
if(!(j1<f1.length))return A.a(f1,j1)
k4=f1[j1]
s=e7.length
if(!(k3>=0&&k3<s))return A.a(e7,k3)
p=e7[k3]
if(!(k4>=0&&k4<s))return A.a(e7,k4)
if(Math.min(p,e7[k4])>j0)break
B.a.j(k0,j1);++k2}for(k5=0,k6=0,a6=0,a7=0;a7<k0.length;++a7){j4=k0[a7]
k7=B.a.h(f0,j4)
k8=B.a.h(f1,j4)
s=e7.length
if(!(k7>=0&&k7<s))return A.a(e7,k7)
j7=e7[k7]
if(!(k8>=0&&k8<s))return A.a(e7,k8)
k9=e7[k8]
if((j7>k9?j7:k9)<=j0)continue
b2=a6+1
if(!(a6<k0.length))return A.a(k0,a6)
k0[a6]=j4
if(j4===h7){a6=b2
continue}s=e6.length
if(!(k7<s))return A.a(e6,k7)
j5=e6[k7]
if(!(k8<s))return A.a(e6,k8)
j6=e6[k8]
l0=j7<k9?1:-1
l1=(j0-j7)*(j6-j5)
l2=(i9-j5)*(k9-j7)
if(l0===1?l1<l2:l1>l2){k5-=B.a.h(f2,j4)*l0
k6-=B.a.h(f3,j4)*l0}a6=b2}B.a.sm(k0,a6)
l3=i8<e1?1:-1
if(!(h7<f2.length))return A.a(f2,h7)
s=f2[h7]
if(!(h7<f3.length))return A.a(f3,h7)
p=f3[h7]
l4=A.kt(k5!==0,k6!==0,p2)
if(l4===A.kt(k5-s*l3!==0,k6-p*l3!==0,p2))continue
if(l4===(l3===1))i3.$2(d8,h8)
else i3.$2(h8,d8)}l5=i0.length
B.f.aw(l,0,e6.length,-1)
for(m=l5-1,s=i0.length,p=f4.$flags|0,a3=l.$flags|0;m>=0;--m){if(!(m<s))return A.a(i0,m)
a4=i0[m]
if(!(a4>=0&&a4<a1))return A.a(l,a4)
a5=l[a4]
p&2&&A.d(f4)
if(!(m<f4.length))return A.a(f4,m)
f4[m]=a5
a3&2&&A.d(l)
l[a4]=m}l6=p4.ok
l7=p4.p1
B.a.l(l7)
l8=p4.p2
B.a.l(l8)
l9=p4.p3
B.a.l(l9)
m0=p4.p4
B.a.l(m0)
m1=p4.R8
B.a.l(m1)
m2=p4.RG
B.a.l(m2)
m3=p4.rx
B.a.l(m3)
m4=p4.ry
B.a.l(m4)
for(s=f4.length,m5=l5+1,m6=0;m6<l5;++m6){if(!(m6<i2.length))return A.a(i2,m6)
if(i2[m6])continue
B.a.l(l6)
if(!(m6<i0.length))return A.a(i0,m6)
m7=i0[m6]
for(m8=m5,m9=m6;n0=m8-1,n1=!1,m8>0;m8=n0,m9=n2){B.a.k(i2,m9,!0)
if(!(m9>=0&&m9<i0.length))return A.a(i0,m9)
d8=i0[m9]
if(!(m9<i1.length))return A.a(i1,m9)
h8=i1[m9]
B.a.j(l6,d8)
if(h8===m7){n1=!0
break}if(!(h8>=0&&h8<a1))return A.a(l,h8)
j1=l[h8]
p=i2.length
n2=-1
n3=0
while(j1!==-1){if(!(j1>=0&&j1<p))return A.a(i2,j1)
if(!i2[j1]){++n3
n2=j1}if(!(j1<s))return A.a(f4,j1)
j1=f4[j1]}if(n3===0)break
if(n3>1){p=e7.length
if(!(d8>=0&&d8<p))return A.a(e7,d8)
a3=e7[d8]
if(!(h8<p))return A.a(e7,h8)
p=e7[h8]
a4=e6.length
if(!(d8<a4))return A.a(e6,d8)
a5=e6[d8]
if(!(h8<a4))return A.a(e6,h8)
n4=Math.atan2(a3-p,a5-e6[h8])
j1=l[h8]
n5=1/0
while(j1!==-1){A:{if(!(j1>=0&&j1<i2.length))return A.a(i2,j1)
if(i2[j1])break A
if(!(j1<i1.length))return A.a(i1,j1)
n6=i1[j1]
p=e7.length
if(!(n6>=0&&n6<p))return A.a(e7,n6)
a3=e7[n6]
if(!(h8<p))return A.a(e7,h8)
p=e7[h8]
a4=e6.length
if(!(n6<a4))return A.a(e6,n6)
a5=e6[n6]
if(!(h8<a4))return A.a(e6,h8)
n7=n4-Math.atan2(a3-p,a5-e6[h8])
while(n7<=0)n7+=6.283185307179586
if(n7<n5){n5=n7
n2=j1}}if(!(j1<s))return A.a(f4,j1)
j1=f4[j1]}}}if(!n1||l6.length<3){p3.x=p3.w=p3.r=p3.f=0
return p3.y=!1}n8=l6.length
if(0>=n8)return A.a(l6,0)
p=l6[0]
a3=e8.length
if(!(p>=0&&p<a3))return A.a(e8,p)
n9=e8[p]
a4=e6.length
if(!(p<a4))return A.a(e6,p)
o0=e6[p]
a5=e7.length
if(!(p<a5))return A.a(e7,p)
o1=e7[p]
for(o2=0,m=1;m<n8;++m){o3=l6[m]
if(!(o3>=0&&o3<a3))return A.a(e8,o3)
o4=e8[o3]
if(!(o3<a4))return A.a(e6,o3)
o5=e6[o3]
if(!(o3<a5))return A.a(e7,o3)
o6=e7[o3]
p=!0
if(!(o4<n9))if(o4===n9){if(!(o6<o1))p=o6===o1&&o5<o0}else p=!1
if(p){o1=o6
o0=o5
n9=o4
o2=m}}B.a.j(m4,m4.length)
B.a.j(l8,l7.length)
B.a.ai(l7,l6)
B.a.j(l9,l7.length)
B.a.j(m0,o2)
B.a.j(m1,n9)
B.a.j(m2,o0)
B.a.j(m3,o1)}B.a.b5(m4,new A.kM(m1,m3,m2))
for(o7=0;o7<m4.length;++o7){o8=m4[o7]
if(!(o8<l8.length))return A.a(l8,o8)
s=l8[o8]
if(!(o8<l9.length))return A.a(l9,o8)
p=l9[o8]
if(!(o8<m0.length))return A.a(m0,o8)
A.qV(l7,s,p,m0[o8],e6,e7,p3)}return!0},
kt(a,b,c){var s
switch(c){case 2:s=a||b
break
case 3:s=a&&!b
break
case 4:s=a&&b
break
case 5:s=a!==b
break
default:s=a||b
break}return s},
ro(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
md(a,b){var s=a^B.c.R(a,4294967296)
return(s&65535)*b+(((s>>>16)*b&65535)<<16>>>0)>>>0&2147483647},
nK(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=a1.length
if(!(a>=0&&a<d))return A.a(a1,a)
s=a1[a]
r=a2.length
if(!(a<r))return A.a(a2,a)
q=a2[a]
if(!(b>=0&&b<d))return A.a(a1,b)
p=a1[b]
if(!(b<r))return A.a(a2,b)
o=a2[b]
if(!(s<p))d=s===p&&q<o
else d=!0
if(d){n=a0
m=c
l=b
k=a}else{m=-c
n=-a0
l=a
k=b}d=a7.length
j=d-1
i=k*73856093^l*19349663
h=((i^i>>>16)&j)>>>0
r=a3.length
g=a4.length
for(;;){if(!(h>=0&&h<d))return A.a(a7,h)
f=a7[h]
if(!(f!==0))break
e=f-1
if(!(e>=0&&e<r))return A.a(a3,e)
if(a3[e]===k){if(!(e<g))return A.a(a4,e)
f=a4[e]===l}else f=!1
if(f){if(!(e<a5.length))return A.a(a5,e)
B.a.k(a5,e,a5[e]+m)
if(!(e<a6.length))return A.a(a6,e)
B.a.k(a6,e,a6[e]+n)
return!0}h=(h+1&j)>>>0}if(r>=32768)return!1
B.a.j(a3,k)
B.a.j(a4,l)
B.a.j(a5,m)
B.a.j(a6,n)
a7.$flags&2&&A.d(a7)
a7[h]=r+1
return!0},
qV(a2,a3,a4,a5,a6,a7,a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=a4-a3
a8.am(!0)
for(s=0,r=0,q=0,p=0;p<a1;++p){o=a5+p
n=a3+B.c.aa(o,a1)
m=a2.length
if(!(n<m))return A.a(a2,n)
l=a2[n]
n=a6.length
if(!(l>=0&&l<n))return A.a(a6,l)
k=a6[l]
j=a7.length
if(!(l<j))return A.a(a7,l)
i=a7[l]
o=a3+B.c.aa(o+1,a1)
if(!(o<m))return A.a(a2,o)
h=a2[o]
if(!(h>=0&&h<n))return A.a(a6,h)
g=a6[h]
if(!(h<j))return A.a(a7,h)
f=a7[h]
if(q>0){e=k-s
d=i-r
c=g-k
b=f-i
a=Math.sqrt(e*e+d*d)
a0=Math.sqrt(c*c+b*b)
if(a>0&&a0>0){o=a*a0
if((e*c+d*b)/o>0.999999&&Math.abs(e*b-d*c)/o<=0.000001)continue}}a8.v(k,i);++q
r=i
s=k}a8.ak()},
i1:function i1(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1
_.dx=a2
_.dy=a3
_.fr=a4
_.fx=a5
_.fy=a6
_.go=a7
_.id=a8
_.k1=a9
_.k2=b0
_.k3=b1
_.k4=b2
_.ok=b3
_.p1=b4
_.p2=b5
_.p3=b6
_.p4=b7
_.R8=b8
_.RG=b9
_.rx=c0
_.ry=c1},
kG:function kG(a,b){this.a=a
this.b=b},
kH:function kH(a){this.a=a},
kN:function kN(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
kI:function kI(a,b){this.a=a
this.b=b},
kJ:function kJ(a,b,c){this.a=a
this.b=b
this.c=c},
kK:function kK(a,b,c){this.a=a
this.b=b
this.c=c},
kL:function kL(a,b,c){this.a=a
this.b=b
this.c=c},
kF:function kF(a,b,c){this.a=a
this.b=b
this.c=c},
kM:function kM(a,b,c){this.a=a
this.b=b
this.c=c},
eh(a,b){var s=new Float32Array(b),r=new Float32Array(b),q=new Int32Array(a),p=new Int32Array(a)
return new A.as(s,r,q,p,new Uint8Array(a))},
pF(a,b,c,d,e,f,g,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h=f-3
for(s=a.length,r=c.$flags|0,q=b.length,p=d.$flags|0,o=g,n=e;n<h;){if(!(n>=0&&n<s))return A.a(a,n)
m=a[n]
r&2&&A.d(c)
l=c.length
if(!(o>=0&&o<l))return A.a(c,o)
c[o]=a0*m+a2
if(!(n<q))return A.a(b,n)
m=b[n]
p&2&&A.d(d)
k=d.length
if(!(o<k))return A.a(d,o)
d[o]=a1*m+a3
m=o+1
j=n+1
if(!(j<s))return A.a(a,j)
i=a[j]
if(!(m<l))return A.a(c,m)
c[m]=a0*i+a2
if(!(j<q))return A.a(b,j)
j=b[j]
if(!(m<k))return A.a(d,m)
d[m]=a1*j+a3
j=o+2
m=n+2
if(!(m<s))return A.a(a,m)
i=a[m]
if(!(j<l))return A.a(c,j)
c[j]=a0*i+a2
if(!(m<q))return A.a(b,m)
m=b[m]
if(!(j<k))return A.a(d,j)
d[j]=a1*m+a3
m=o+3
j=n+3
if(!(j<s))return A.a(a,j)
i=a[j]
if(!(m<l))return A.a(c,m)
c[m]=a0*i+a2
if(!(j<q))return A.a(b,j)
j=b[j]
if(!(m<k))return A.a(d,m)
d[m]=a1*j+a3
n+=4
o+=4}while(n<f){if(!(n>=0&&n<s))return A.a(a,n)
m=a[n]
r&2&&A.d(c)
if(!(o>=0&&o<c.length))return A.a(c,o)
c[o]=a0*m+a2
if(!(n<q))return A.a(b,n)
m=b[n]
p&2&&A.d(d)
if(!(o<d.length))return A.a(d,o)
d[o]=a1*m+a3;++n;++o}},
pE(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a6-3
for(s=a1.length,r=a2.length,q=a3.$flags|0,p=a4.$flags|0,o=a7,n=a5;n<a0;){if(!(n>=0&&n<s))return A.a(a1,n)
m=a1[n]
if(!(n<r))return A.a(a2,n)
l=a2[n]
k=n+1
if(!(k<s))return A.a(a1,k)
j=a1[k]
if(!(k<r))return A.a(a2,k)
i=a2[k]
k=n+2
if(!(k<s))return A.a(a1,k)
h=a1[k]
if(!(k<r))return A.a(a2,k)
g=a2[k]
k=n+3
if(!(k<s))return A.a(a1,k)
f=a1[k]
if(!(k<r))return A.a(a2,k)
e=a2[k]
q&2&&A.d(a3)
k=a3.length
if(!(o>=0&&o<k))return A.a(a3,o)
a3[o]=a8*m+b0*l+b2
p&2&&A.d(a4)
d=a4.length
if(!(o<d))return A.a(a4,o)
a4[o]=a9*m+b1*l+b3
c=o+1
if(!(c<k))return A.a(a3,c)
a3[c]=a8*j+b0*i+b2
if(!(c<d))return A.a(a4,c)
a4[c]=a9*j+b1*i+b3
c=o+2
if(!(c<k))return A.a(a3,c)
a3[c]=a8*h+b0*g+b2
if(!(c<d))return A.a(a4,c)
a4[c]=a9*h+b1*g+b3
c=o+3
if(!(c<k))return A.a(a3,c)
a3[c]=a8*f+b0*e+b2
if(!(c<d))return A.a(a4,c)
a4[c]=a9*f+b1*e+b3
n+=4
o+=4}while(n<a6){if(!(n>=0&&n<s))return A.a(a1,n)
b=a1[n]
if(!(n<r))return A.a(a2,n)
a=a2[n]
q&2&&A.d(a3)
if(!(o>=0&&o<a3.length))return A.a(a3,o)
a3[o]=a8*b+b0*a+b2
p&2&&A.d(a4)
if(!(o<a4.length))return A.a(a4,o)
a4[o]=a9*b+b1*a+b3;++n;++o}},
bD:function bD(a){this.a=a},
as:function as(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.x=_.w=_.r=_.f=0
_.y=!1},
qR(a,b){var s,r,q
if(b<=0)return
if(b<=16384){B.k.A(a,0,b,$.mI())
return}for(s=0;s<b;s=r){r=s+16384
q=r<b?r:b
B.k.A(a,s,q,$.mI())}},
t6(a){var s=$.q
if(s!=null)return A.lE(null,t.H)
s=$.mp
return s==null?$.mp=A.kx(a).hG(new A.l0()):s},
kx(a){var s=0,r=A.ky(t.H),q,p,o,n,m
var $async$kx=A.kP(function(b,c){if(b===1)return A.kn(c,r)
for(;;)switch(s){case 0:n=A
m=A
s=2
return A.cR(A.hr(A.H(v.G.WebAssembly.instantiate(a)),t.m),$async$kx)
case 2:o=n.H(m.H(c.instance).exports)
for(q=0;q<16;++q){p=B.aD[q]
if(!(typeof o[p]==="function"))throw A.b(A.av("Missing FastLottie Wasm function: "+p))}o._initialize()
if(t.a.a(A.H(o.memory).buffer).byteLength===0)throw A.b(A.av("FastLottie Wasm memory is empty"))
$.q=o
return A.ko(null,r)}})
return A.kp($async$kx,r)},
b7(a){var s,r,q=$.q
q.toString
s=a===0?1:a
r=A.j(q.malloc(s))>>>0
if(r===0)throw A.b(A.av("Could not allocate "+a+" Wasm bytes"))
B.o.aw(A.lU(t.a.a(A.H($.q.memory).buffer),r,a),0,a,0)
return r},
hX(a){var s=new A.bs(!0,a,null,null),r=$.q!=null
if(r)s.c=A.b7(a*4)
else s.d=new Uint32Array(a)
return s},
cr(a,b){var s
if(b<=0)return
s=a.b
if(b>s)throw A.b(A.al(b,0,s,"count",null))
s=a.c
if(s!=null){$.ag=$.ag+1
$.q.fastlottie_clear_pixels(s,b)}else A.qR(a.gt(),b)},
tl(a,b,c,d,e,f,g){var s,r,q,p=a.c
if(p!=null&&e.b!=null&&d>0&&f>=0&&f*2<=e.a){if(f===0)return!0
$.ag=$.ag+1
s=$.q
s.toString
r=a.b
q=e.b
q.toString
A.cp(s,"fastlottie_fill_solid_spans_v2",[p,r,b,c,d,q,f,g],t.H)
return!0}return!1},
on(a,b,c,d,e,f,g){var s,r=a.c,q=d.c
if(r==null||q==null||e<=0||f<=0||c<=0||b<0||d.b<e*f||b+(f-1)*c+e>a.b)return!1
$.ag=$.ag+1
s=$.q
s.toString
A.cp(s,"fastlottie_blend_rect",[r,b,c,q,e,f,g],t.H)
return!0},
td(a,b,c,d,e,f,g,h){if(h>=255)return A.on(a,b,c,d,e,f,g)
return!1},
te(a,b,c,d,e,f,g,h){var s,r=a.c,q=e.b
if(r==null||q==null||d<=0||f<0||f*2>e.a)return!1
if(f===0)return!0
$.ag=$.ag+1
s=$.q
s.toString
A.cp(s,"fastlottie_blend_solid_v2",[r,a.b,b,c,d,q,f,g,h],t.H)
return!0},
th(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var s,r=a.c,q=d.c
if(r==null||q==null||e<=0||f<=0||i<=0||j<=0||c<=0||b<0||g<0||h<0||g+i>e||h+j>f||d.b<e*f||b+(j-1)*c+i>a.b)return!1
$.ag=$.ag+1
s=$.q
s.toString
A.cp(s,"fastlottie_inner_shadow",[r,b,c,q,e,f,g,h,i,j,k,l,m,n,o,p],t.H)
return!0},
tg(a,b,c,d,e,f,g,h,i,j,k,l,m,a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n=a.c
if(n==null||e.b==null||g.c==null||d<=0||f<0||f*2>e.a||g.b<1024)return!1
if(f===0||h<=0)return!0
s=h>255?255:h
$.ag=$.ag+1
r=$.q
r.toString
q=a.b
p=e.b
p.toString
o=g.c
o.toString
A.cp(r,"fastlottie_gradient_spans_v2",[n,q,b,c,d,p,f,o,s,i,j?1:0,k,l,m,a0,a1,a2,a3,a4,a5,a6],t.H)
return!0},
tf(a,b,c,d,e,f,g,h,i,j,k,l){var s,r,q=a.c,p=e.c,o=f.c,n=!0
if(q!=null)if(p!=null)if(o!=null)if(g>0)if(h>0)if(d>0)if(i>=b)if(j>=c){n=g*h
n=e.b<n||f.b<n}if(n)return!1
n=i-b
if((j-c)*d+n<0||(j+h-1-c)*d+n+g>a.b)return!1
$.ag=$.ag+1
n=$.q
n.toString
s=a.b
r=k?1:0
A.cp(n,"fastlottie_composite_matte",[q,s,b,c,d,p,o,g,h,i,j,r,l?1:0],t.H)
return!0},
pD(){var s,r=$.q==null
if(r)return null
s=A.j($.q.fl_dense_new())
return s!==0?new A.hT(s,A.b7(16)):null},
pC(){var s,r=$.e5
if(r!=null){$.d9=$.d9+1
return r}s=A.pD()
if(s==null)return null
$.e5=s
$.d9=1
return s},
l0:function l0(){},
bJ:function bJ(a){var _=this
_.a=a
_.c=_.b=null
_.d=!1},
bs:function bs(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=!1},
hT:function hT(a,b){var _=this
_.a=a
_.b=b
_.Q=_.z=_.y=_.x=_.w=_.r=_.f=_.e=_.d=_.c=0
_.as=!1},
hV:function hV(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
hU:function hU(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m},
rS(b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=c0+b8,a9=c1+b9,b0=c5.a.gt(),b1=c5.b*2
for(s=b2.length,r=c4===0,q=!c3,p=b7.length,o=b6.length,n=b0.length,m=0;m<b1;m+=2){if(!(m<n))return A.a(b0,m)
l=b0[m]
k=l>>>16&65535
if(k<c1)continue
if(k>=a9)break
j=m+1
if(!(j<n))return A.a(b0,j)
i=b0[j]
h=l&65535
g=h<c0?c0:h
f=h+(i>>>8)
if(f>a8)f=a8
if(g>=f)continue
e=(i&255)+1
d=(k-c1)*b8-c0
c=(k-b4)*b5-b3
for(j=e!==256,b=g;b<f;++b){a=d+b
if(!(a>=0&&a<o))return A.a(b6,a)
a0=b6[a]
if(a0===0)continue
if(!(a<p))return A.a(b7,a)
a1=b7[a]
if(q){a2=a1>>>24
a3=c2?255-a2:a2}else{a4=19595*(a1>>>16&255)+38470*(a1>>>8&255)+7471*(a1&255)+32768>>>16
a5=a4>255?255:a4
a3=c2?255-a5:a5}if(a3===0)continue
a6=a3===255?a0:A.P(a0,a3)
if(j)a6=A.an(a6,e)
if(a6===0)continue
a7=c+b
if(r){if(!(a7>=0&&a7<s))return A.a(b2,a7)
a=A.z(a6,b2[a7])}else{if(!(a7>=0&&a7<s))return A.a(b2,a7)
a=A.bt(a6,b2[a7],c4)}b2.$flags&2&&A.d(b2)
if(!(a7>=0&&a7<s))return A.a(b2,a7)
b2[a7]=a}}},
rR(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
if(a7<=0||a8<=0)return
s=a9-a2
r=a7*a8
if(a4<=0||b0<a3||s<0||s+a7>a4||(b0-a3)*a4+s<0||(b0+a8-1-a3)*a4+s+a7>a1.length||r>a5.length||r>a6.length)return
q=!b2
if(q&&b3===0){if(!b1){A.qS(a1,a3,a4,s,a5,a6,a7,a8,b0)
return}A.qT(a1,a3,a4,s,a5,a6,a7,a8,b0)
return}for(p=a1.length,o=b3===0,n=a6.length,m=a5.length,l=0;l<a8;++l){k=l*a7
j=(b0+l-a3)*a4+s
for(i=0;i<a7;++i){h=k+i
if(!(h>=0&&h<m))return A.a(a5,h)
g=a5[h]
if(g===0)continue
if(!(h<n))return A.a(a6,h)
f=a6[h]
if(q){e=f>>>24
d=b1?255-e:e}else{c=19595*(f>>>16&255)+38470*(f>>>8&255)+7471*(f&255)+32768>>>16
b=c>255?255:c
d=b1?255-b:b}if(d===0)continue
a=d===255?g:A.P(g,d)
a0=j+i
if(o){if(!(a0>=0&&a0<p))return A.a(a1,a0)
h=A.z(a,a1[a0])}else{if(!(a0>=0&&a0<p))return A.a(a1,a0)
h=A.bt(a,a1[a0],b3)}a1.$flags&2&&A.d(a1)
if(!(a0>=0&&a0<p))return A.a(a1,a0)
a1[a0]=h}}},
qS(b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=b6-3
for(s=b4.length,r=b5.length,q=b0.length,p=0;p<b7;++p){o=p*b6
n=(b8+p-b1)*b2+b3
for(m=0;m<a9;){l=o+m
if(!(l>=0&&l<s))return A.a(b4,l)
k=b4[l]
j=l+1
if(!(j<s))return A.a(b4,j)
i=b4[j]
h=l+2
if(!(h<s))return A.a(b4,h)
g=b4[h]
f=l+3
if(!(f<s))return A.a(b4,f)
e=b4[f]
if((k|i|g|e)>>>0===0){m+=4
continue}if(!(l<r))return A.a(b5,l)
d=b5[l]
if(!(j<r))return A.a(b5,j)
c=b5[j]
if(!(h<r))return A.a(b5,h)
b=b5[h]
if(!(f<r))return A.a(b5,f)
a=b5[f]
if(((d|c|b|a)&4278190080)>>>0===0){m+=4
continue}a0=n+m
if((d&c&b&a)>>>0>=4278190080){if((k&i&g&e)>>>0>=4278190080){b0.$flags&2&&A.d(b0)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
b0[a0]=k
j=a0+1
if(!(j<q))return A.a(b0,j)
b0[j]=i
i=a0+2
if(!(i<q))return A.a(b0,i)
b0[i]=g
g=a0+3
if(!(g<q))return A.a(b0,g)
b0[g]=e}else{if(k!==0){if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.z(k,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}if(i!==0){j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
i=A.z(i,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=i}if(g!==0){j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
g=A.z(g,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=g}if(e!==0){j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
e=A.z(e,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=e}}m+=4
continue}a1=d>>>24
if(k!==0&&a1!==0){a2=a1===255?k:A.P(k,a1)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.z(a2,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}a3=c>>>24
if(i!==0&&a3!==0){a2=a3===255?i:A.P(i,a3)
j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.z(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a4=b>>>24
if(g!==0&&a4!==0){a2=a4===255?g:A.P(g,a4)
j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.z(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a5=a>>>24
if(e!==0&&a5!==0){a2=a5===255?e:A.P(e,a5)
j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.z(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}m+=4}while(m<b6){j=o+m
if(!(j>=0&&j<s))return A.a(b4,j)
a6=b4[j]
if(a6!==0){if(!(j<r))return A.a(b5,j)
a7=b5[j]>>>24
if(a7!==0){a2=a7===255?a6:A.P(a6,a7)
a8=n+m
if(!(a8>=0&&a8<q))return A.a(b0,a8)
j=A.z(a2,b0[a8])
b0.$flags&2&&A.d(b0)
b0[a8]=j}}++m}}},
qT(b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=b6-3
for(s=b4.length,r=b5.length,q=b0.length,p=0;p<b7;++p){o=p*b6
n=(b8+p-b1)*b2+b3
for(m=0;m<a9;){l=o+m
if(!(l>=0&&l<s))return A.a(b4,l)
k=b4[l]
j=l+1
if(!(j<s))return A.a(b4,j)
i=b4[j]
h=l+2
if(!(h<s))return A.a(b4,h)
g=b4[h]
f=l+3
if(!(f<s))return A.a(b4,f)
e=b4[f]
if((k|i|g|e)>>>0===0){m+=4
continue}if(!(l<r))return A.a(b5,l)
d=b5[l]
if(!(j<r))return A.a(b5,j)
c=b5[j]
if(!(h<r))return A.a(b5,h)
b=b5[h]
if(!(f<r))return A.a(b5,f)
a=b5[f]
if((d&c&b&a)>>>0>=4278190080){m+=4
continue}a0=n+m
if(((d|c|b|a)&4278190080)>>>0===0){if((k&i&g&e)>>>0>=4278190080){b0.$flags&2&&A.d(b0)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
b0[a0]=k
j=a0+1
if(!(j<q))return A.a(b0,j)
b0[j]=i
i=a0+2
if(!(i<q))return A.a(b0,i)
b0[i]=g
g=a0+3
if(!(g<q))return A.a(b0,g)
b0[g]=e}else{if(k!==0){if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.z(k,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}if(i!==0){j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
i=A.z(i,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=i}if(g!==0){j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
g=A.z(g,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=g}if(e!==0){j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
e=A.z(e,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=e}}m+=4
continue}a1=255-(d>>>24)
if(k!==0&&a1!==0){a2=a1===255?k:A.P(k,a1)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.z(a2,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}a3=255-(c>>>24)
if(i!==0&&a3!==0){a2=a3===255?i:A.P(i,a3)
j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.z(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a4=255-(b>>>24)
if(g!==0&&a4!==0){a2=a4===255?g:A.P(g,a4)
j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.z(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a5=255-(a>>>24)
if(e!==0&&a5!==0){a2=a5===255?e:A.P(e,a5)
j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.z(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}m+=4}while(m<b6){j=o+m
if(!(j>=0&&j<s))return A.a(b4,j)
a6=b4[j]
if(a6!==0){if(!(j<r))return A.a(b5,j)
a7=255-(b5[j]>>>24)
if(a7!==0){a2=a7===255?a6:A.P(a6,a7)
a8=n+m
if(!(a8>=0&&a8<q))return A.a(b0,a8)
j=A.z(a2,b0[a8])
b0.$flags&2&&A.d(b0)
b0[a8]=j}}++m}}},
rQ(b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6=null,b7={}
b7.a=b7.b=null
s=c5.a
b7.b=s[0]
r=s[1]
b7.a=s[2]
q=s[3]
s=d0.a
p=s[0]
o=s[1]
n=s[2]
m=s[3]
l=b8>>>24
k=new A.kS(b7,d6,d1,c1,d3,d4,A.tn(),A.aK((255-(b8>>>16&255))*l),A.aK((255-(b8>>>8&255))*l),A.aK((255-(b8&255))*l))
if(d7!=null){j=d7.a.gt()
i=d7.b*2
if(d5){for(s=c1.length,h=j.length,g=0;g<i;g+=2){if(!(g<h))return A.a(j,g)
f=j[g]
e=f>>>16&65535
if(e<o)continue
if(e>=m)break
d=g+1
if(!(d<h))return A.a(j,d)
c=j[d]
b=f&65535
a=b<p?p:b
a0=b+(c>>>8)
if(a0>n)a0=n
if(a>=a0)continue
a1=e+d2
a2=a1+1
a3=a1>=r&&a1<q?(a1-c3)*c4-c2:b6
a4=a2>=r&&a2<q?(a2-c3)*c4-c2:b6
a5=(e-c3)*c4-c2
a6=(e-c8)*c9-c7
for(a7=a;a7<a0;++a7){d=a5+a7
if(!(d>=0&&d<s))return A.a(c1,d)
a8=c1[d]
if(a8===0)continue
B.k.k(c6,a6+a7,k.$4(a8,a7,a3,a4))}}for(s=b9===255,d=!s,a9=c6.length,g=0;g<i;g+=2){if(!(g<h))return A.a(j,g)
f=j[g]
e=f>>>16&65535
if(e<o)continue
if(e>=m)break
b0=g+1
if(!(b0<h))return A.a(j,b0)
c=j[b0]
b1=(c&255)+1
if(s&&b1===256)continue
b=f&65535
a=b<p?p:b
a0=b+(c>>>8)
if(a0>n)a0=n
if(a>=a0)continue
a6=(e-c8)*c9-c7
for(b0=b1!==256,a7=a;a7<a0;++a7){b2=a6+a7
if(!(b2>=0&&b2<a9))return A.a(c6,b2)
a8=c6[b2]
if(a8===0)continue
if(d)a8=A.P(a8,b9)
if(b0)a8=A.an(a8,b1)
c6.$flags&2&&A.d(c6)
c6[b2]=a8}}return}for(s=c6.length,h=c0===0,d=b9!==255,a9=c1.length,b0=j.length,g=0;g<i;g+=2){if(!(g<b0))return A.a(j,g)
f=j[g]
e=f>>>16&65535
if(e<o)continue
if(e>=m)break
b2=g+1
if(!(b2<b0))return A.a(j,b2)
c=j[b2]
b=f&65535
a=b<p?p:b
a0=b+(c>>>8)
if(a0>n)a0=n
if(a>=a0)continue
b1=(c&255)+1
a1=e+d2
a2=a1+1
a3=a1>=r&&a1<q?(a1-c3)*c4-c2:b6
a4=a2>=r&&a2<q?(a2-c3)*c4-c2:b6
a5=(e-c3)*c4-c2
a6=(e-c8)*c9-c7
for(b2=b1!==256,a7=a;a7<a0;++a7){b3=a5+a7
if(!(b3>=0&&b3<a9))return A.a(c1,b3)
a8=c1[b3]
if(a8===0)continue
a8=k.$4(a8,a7,a3,a4)
if(d)a8=A.P(a8,b9)
if(b2)a8=A.an(a8,b1)
if(a8===0)continue
b4=a6+a7
if(h){if(!(b4>=0&&b4<s))return A.a(c6,b4)
b3=A.z(a8,c6[b4])}else{if(!(b4>=0&&b4<s))return A.a(c6,b4)
b3=A.bt(a8,c6[b4],c0)}c6.$flags&2&&A.d(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=b3}}return}for(s=c6.length,h=c0===0,d=b9!==255,a9=c1.length,e=o;e<m;++e){a1=e+d2
a2=a1+1
a3=a1>=r&&a1<q?(a1-c3)*c4-c2:b6
a4=a2>=r&&a2<q?(a2-c3)*c4-c2:b6
a5=(e-c3)*c4-c2
a6=(e-c8)*c9-c7
for(a7=p;a7<n;++a7){b0=a5+a7
if(!(b0>=0&&b0<a9))return A.a(c1,b0)
a8=c1[b0]
if(a8===0)continue
a8=k.$4(a8,a7,a3,a4)
b4=a6+a7
if(d5){c6.$flags&2&&A.d(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=a8}else{if(d)a8=A.P(a8,b9)
if(h){if(!(b4>=0&&b4<s))return A.a(c6,b4)
b0=A.z(a8,c6[b4])}else{if(!(b4>=0&&b4<s))return A.a(c6,b4)
b0=A.bt(a8,c6[b4],c0)}c6.$flags&2&&A.d(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=b0}}}if(d5&&d)for(e=o;e<m;++e){b5=(e-c8)*c9-c7
for(a7=p;a7<n;++a7){h=b5+a7
if(!(h>=0&&h<s))return A.a(c6,h)
d=A.P(c6[h],b9)
c6.$flags&2&&A.d(c6)
c6[h]=d}}},
rZ(b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=c4.a,a7=a6[0],a8=a6[1],a9=a6[2],b0=a6[3],b1=a6[4],b2=a6[5],b3=c8.a,b4=c8.b,b5=1-b3*b3-b4*b4
if(!(b5>1e-12)||!(c7>0)||!isFinite(c7))return
s=a7/c7
r=a8/c7
q=c0.a.gt()
for(a6=b6.length,p=c3===0,o=c2!==255,n=c1.length,m=q.length,l=0;l<c0.b*2;l+=2){if(!(l<m))return A.a(q,l)
k=q[l]
j=l+1
if(!(j<m))return A.a(q,j)
i=q[j]
h=k&65535
g=k>>>16&65535
f=(i&255)+1
j=h+0.5
e=g+0.5
d=(a7*j+a9*e+b1-c5)/c7-b3
c=(a8*j+b0*e+b2-c6)/c7-b4
b=(g-b8)*b9+h-b7
a=b+(i>>>8)
for(j=f!==256,a0=b;a0<a;++a0,d+=s,c+=r){a1=d*b3+c*b4
a2=a1*a1+b5*(d*d+c*c)
a3=(a1+(a2>0?Math.sqrt(a2):0))/b5
if(!(a3>0))a4=0
else a4=a3>=1?1023:B.d.C(a3*1023+0.5)
if(!(a4>=0&&a4<n))return A.a(c1,a4)
a5=c1[a4]
if(o)a5=A.P(a5,c2)
if(j)a5=A.an(a5,f)
if(p){if(!(a0>=0&&a0<a6))return A.a(b6,a0)
e=A.z(a5,b6[a0])}else{if(!(a0>=0&&a0<a6))return A.a(b6,a0)
e=A.bt(a5,b6[a0],c3)}b6.$flags&2&&A.d(b6)
if(!(a0>=0&&a0<a6))return A.a(b6,a0)
b6[a0]=e}}},
kS:function kS(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
em(a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=65536
if(a9===4){A.ie(a6,a7,a8)
return}a8.l(0)
s=a6.a.gt()
r=a7.a.gt()
q=a6.b*2
p=a7.b*2
o=t.a
n=0
m=0
for(;;){l=n<q
if(!(l||m<p))break
if(l){if(!(n>=0&&n<s.length))return A.a(s,n)
k=s[n]}else k=0
j=m<p
if(j){if(!(m>=0&&m<r.length))return A.a(r,m)
i=r[m]}else i=0
h=l?k>>>16&65535:a5
g=j?i>>>16&65535:a5
f=Math.min(h,g)
e=h===f?k&65535:a5
d=g===f?i&65535:a5
c=Math.min(e,d)
while(c<65536){if(e<=c){l=n+1
if(!(l>=0&&l<s.length))return A.a(s,l)
b=s[l]
a=(b&255)+1
a0=e+(b>>>8)}else{a0=e
a=0}if(d<=c){l=m+1
if(!(l>=0&&l<r.length))return A.a(r,l)
b=r[l]
a1=(b&255)+1
a0=Math.min(a0,d+(b>>>8))}else{a0=Math.min(a0,d)
a1=0}a2=a*a1+128>>>8
switch(a9){case 2:l=a+a1-a2
break
case 3:l=a-a2
break
default:l=a+a1-2*a2
break}if(a8.bN(f,c,a0-c,l)){l=a6.a
if(l.d)s=$.ct()
else{j=l.b
if(j!=null){a3=o.a(A.H($.q.memory).buffer)
a4=l.a
l=new Int32Array(a3,j,a4)
s=l}else{l=l.c
l.toString
s=l}}l=a7.a
if(l.d)r=$.ct()
else{j=l.b
if(j!=null){a3=o.a(A.H($.q.memory).buffer)
a4=l.a
l=new Int32Array(a3,j,a4)
r=l}else{l=l.c
l.toString
r=l}}}l=a===0
if(!l){j=n+1
if(!(j>=0&&j<s.length))return A.a(s,j)
j=e+(s[j]>>>8)===a0}else j=!1
if(j){n+=2
j=n<q
if(j){if(!(n>=0&&n<s.length))return A.a(s,n)
b=s[n]}else b=0
e=j&&(b>>>16&65535)===f?b&65535:a5}j=a1!==0
if(j){a3=m+1
if(!(a3>=0&&a3<r.length))return A.a(r,a3)
a3=d+(r[a3]>>>8)===a0}else a3=!1
if(a3){m+=2
a3=m<p
if(a3){if(!(m>=0&&m<r.length))return A.a(r,m)
b=r[m]}else b=0
d=a3&&(b>>>16&65535)===f?b&65535:a5}c=!l||j?a0:Math.min(e,d)
if(e===65536&&d===65536)break}}},
ne(a,b,c){var s,r,q,p,o
if(b>=32){if(0>=a.length)return A.a(a,0)
s=(a[0]>>>16&65535)>=c}else s=!0
if(s)return 0
for(s=a.length,r=b,q=0;q<r;){p=B.c.O(q+r,1)
o=p*2
if(!(o<s))return A.a(a,o)
if((a[o]>>>16&65535)<c)q=p+1
else r=p}return q*2},
ie(b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3
b6.l(0)
s=b4.b
if(s===0||b5.b===0)return
if(!(b4.c<b5.e&&b5.c<b4.e&&b4.d<b5.f&&b5.d<b4.f))return
r=s*2
q=b5.b*2
p=b4.a.gt()
o=b5.a.gt()
n=A.ne(p,b4.b,b5.d)
m=A.ne(o,b5.b,b4.d)
l=b6.a.gt()
s=t.a
k=0
j=2147483647
i=0
h=-1
g=-1
f=0
for(;;){if(!(n<r&&m<q))break
A:{e=p.length
if(!(n<e))return A.a(p,n)
d=p[n]
c=o.length
if(!(m<c))return A.a(o,m)
b=o[m]
a=d>>>16&65535
a0=b>>>16&65535
if(a<a0){n+=2
break A}if(a0<a){m+=2
break A}a1=d&65535
a2=b&65535
a3=n+1
if(!(a3<e))return A.a(p,a3)
a4=p[a3]
a3=m+1
if(!(a3<c))return A.a(o,a3)
a5=o[a3]
a6=a1+(a4>>>8)
a7=a2+(a5>>>8)
a8=a1>a2?a1:a2
a9=a6<a7?a6:a7
if(a9>a8){b0=((a4&255)+1)*((a5&255)+1)+128>>>8
if(b0>0){b1=a9-a8<<8>>>0
if(h===a&&g===a8&&f===b0){e=k-1
if(!(e>=0&&e<l.length))return A.a(l,e)
c=l[e]
l.$flags&2&&A.d(l)
l[e]=c+b1}else{if(k===l.length){b6.b=k>>>1
e=b6.a
if(e.d)c=$.ct()
else{c=e.b
if(c!=null){a3=s.a(A.H($.q.memory).buffer)
b2=e.a
c=new Int32Array(a3,c,b2)}else{c=e.c
c.toString}}e.aJ(Math.max(2,c.length*2),b6.b*2)
c=b4.a
if(c.d)p=$.ct()
else{e=c.b
if(e!=null){a3=s.a(A.H($.q.memory).buffer)
b2=c.a
e=new Int32Array(a3,e,b2)
p=e}else{e=c.c
e.toString
p=e}}e=b5.a
if(e.d)o=$.ct()
else{c=e.b
if(c!=null){a3=s.a(A.H($.q.memory).buffer)
b2=e.a
e=new Int32Array(a3,c,b2)
o=e}else{e=e.c
e.toString
o=e}}e=b6.a
if(e.d)l=$.ct()
else{c=e.b
if(c!=null){a3=s.a(A.H($.q.memory).buffer)
b2=e.a
e=new Int32Array(a3,c,b2)
l=e}else{e=e.c
e.toString
l=e}}}b3=k+1
l.$flags&2&&A.d(l)
e=l.length
if(!(k<e))return A.a(l,k)
l[k]=(a<<16|a8)>>>0
k=b3+1
if(!(b3<e))return A.a(l,b3)
l[b3]=(b1|b0-1)>>>0
if(a8<j)j=a8
f=b0
h=a}if(a9>i)i=a9
g=a9}}if(a6<=a7)n+=2
if(a7<=a6)m+=2}}if(k===0)return
b6.b=k>>>1
b6.c=j
if(0>=l.length)return A.a(l,0)
b6.d=l[0]>>>16&65535
b6.e=i
b6.f=h+1},
mX(a){var s=$.ou(),r=new Int32Array(0)
return new A.hG(Math.max(64,a),s,s,s,s,s,r)},
dW(a){if(a>=-1048576&&a<=1048576)return B.d.W(a*256)
if(!isFinite(a))return 0
return a>0?268435456:-268435456},
lD(a,b){var s=B.c.R(Math.abs(a)+256,512)
if(!b)return s>=256?256:s
s&=511
return s>256?512-s:s},
aP:function aP(a){var _=this
_.a=a
_.b=0
_.d=_.c=2147483647
_.f=_.e=0},
hG:function hG(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=0
_.w=g
_.x=null
_.Q=_.z=_.y=0
_.at=_.as=!1
_.ax=0
_.ay=-1
_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=0
_.k1=-1
_.p2=_.p1=_.ok=_.k4=_.k3=_.k2=0
_.p3=!1},
ih:function ih(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.y=_.x=_.w=_.r=_.f=0
_.as=_.Q=_.z=!1
_.ch=_.ay=_.ax=_.at=null},
cc(a,b){var s,r,q
if(b<=0)return
s=$.oA()
if(b<=16384){B.k.A(a,0,b,s)
return}for(r=0;r<b;r=q){q=r+16384
B.k.A(a,r,q<b?q:b,s)}},
nn(a,b,c,d){if(a===0)return 0
if(a===255)return(b<<16|c<<8|d|4278190080)>>>0
return(a<<24|B.c.R(b*a+127,255)<<16|B.c.R(c*a+127,255)<<8|B.c.R(d*a+127,255))>>>0},
an(a,b){if(b>=256)return a
if(b<=0||a===0)return 0
return((a&16711935)*b+8388736>>>8&16711935|(a>>>8&16711935)*b+8388736&4278255360)>>>0},
z(a,b){var s,r,q,p
if(a===0)return b
s=a>>>24
if(s===255||b===0)return a
r=255-s
q=(b&16711935)*r+8388736
p=(b>>>8&16711935)*r+8388736
return a+((B.c.O(q+(B.c.O(q,8)&16711935),8)&16711935|p+(B.c.O(p,8)&16711935)&4278255360)>>>0)},
P(a,b){var s,r
if(b>=255)return a
if(b<=0||a===0)return 0
s=(a&16711935)*b+8388736
r=(a>>>8&16711935)*b+8388736
return(B.c.O(s+(B.c.O(s,8)&16711935),8)&16711935|r+(B.c.O(r,8)&16711935)&4278255360)>>>0},
nm(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k
if(f===0||e.b===0)return
if(g!=null&&A.tl(g,b,c,d,e.a,e.b,f))return
s=e.b*2
r=e.a.gt()
for(q=r.length,p=0;p<s;p+=2){if(!(p<q))return A.a(r,p)
o=r[p]
n=p+1
if(!(n<q))return A.a(r,n)
m=r[n]
l=(m&255)+1
k=l===256?f:A.an(f,l)
if(k===0)continue
A.m_(a,null,null,((o>>>16&65535)-c)*d+((o&65535)-b),m>>>8,k)}},
q_(a,b,c,d){var s,r,q,p,o,n=c-3
for(s=a.$flags|0,r=b;r<n;){s&2&&A.d(a)
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
a[r]=d
p=r+1
if(!(p<q))return A.a(a,p)
a[p]=d
p=r+2
if(!(p<q))return A.a(a,p)
a[p]=d
p=r+3
if(!(p<q))return A.a(a,p)
a[p]=d
r+=4}for(;r<c;r=o){o=r+1
s&2&&A.d(a)
if(!(r>=0&&r<a.length))return A.a(a,r)
a[r]=d}},
pY(a,b,c,d,e){var s,r,q,p
for(s=a.length,r=b;r<c;++r){if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=q===0?d:A.q2(d,q,e)
a.$flags&2&&A.d(a)
a[r]=p}},
m_(a,b,c,d,e,f){var s,r
if(f===0||e<=0)return
s=d+e
if(d<0||s>a.length)return
r=f>>>24
if(r===255)A.q_(a,d,s,f)
else A.pY(a,d,s,f,255-r)},
q2(a,b,c){var s=(b&16711935)*c+8388736,r=(b>>>8&16711935)*c+8388736
return a+((B.c.O(s+(B.c.O(s,8)&16711935),8)&16711935|r+(B.c.O(r,8)&16711935)&4278255360)>>>0)},
q4(c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9=null
if(c6===0||c4.b===0)return
s=d5-d3
r=d6-d4
q=s*s+r*r
if(q<=1e-12){if(0>=c5.length)return A.a(c5,0)
p=c5[0]
A.nm(c0,c1,c2,c3,c4,c6<255?A.P(p,c6):p,b9)
return}o=1/q
n=(c7*s+c8*r)*o
m=c4.b*2
l=c4.a.gt()
k=c6>=255
j=c5.length
if(k){if(0>=j)return A.a(c5,0)
i=c5[0]}else{if(0>=j)return A.a(c5,0)
i=A.P(c5[0],c6)}if(k){if(1023>=j)return A.a(c5,1023)
h=c5[1023]}else{if(1023>=j)return A.a(c5,1023)
h=A.P(c5[1023],c6)}g=new A.ir(c0,b9,b9)
for(f=n===0,e=l.length,d=c0.length,c=j<1024,b=n<=0,a=n>=0,a0=b9,a1=0,a2=0,a3=0/0,a4=0;a4<m;a4+=2){if(!(a4<e))return A.a(l,a4)
a5=l[a4]
a6=a4+1
if(!(a6<e))return A.a(l,a6)
a7=l[a6]
a8=a5>>>16&65535
a9=a5&65535
b0=a7>>>8
b1=(a7&255)+1
b2=a8+0.5
b3=a9+0.5
b4=((c7*b3+c9*b2+d1-d3)*s+(c8*b3+d0*b2+d2-d4)*r)*o
b5=(a8-c2)*c3+(a9-c1)
b6=b5+b0
if(b5<0||b6>d||c)continue
if(f){if(!(b4>0))b7=0
else b7=b4>=1?1023:B.d.C(b4*1023+0.5)
if(k){if(!(b7>=0&&b7<j))return A.a(c5,b7)
b8=c5[b7]}else{if(!(b7>=0&&b7<j))return A.a(c5,b7)
b8=A.P(c5[b7],c6)}g.$3(b1===256?b8:A.an(b8,b1),b5,b0)
continue}if(b0>=16&&b1===256&&k){a6=!1
if(b0===a2)if(b4===a3)if(a0==null){a0=A.q1(c5)
a6=a0}else a6=a0
if(a6){B.k.T(c0,b5,b6,c0,a1)
a1=b5
continue}a3=b4
a2=b0
a1=b5}else a2=0
if(b4<=0&&b){g.$3(b1===256?i:A.an(i,b1),b5,b0)
continue}if(b4>=1&&a){g.$3(b1===256?h:A.an(h,b1),b5,b0)
continue}A.pZ(c0,c5,b5,b6,b4,n,b1,c6,k)}},
q1(a){var s,r
for(s=a.length,r=0;r<1024;++r){if(!(r<s))return A.a(a,r)
if(a[r]<4278190080)return!1}return!0},
pZ(a5,a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=1023,a4=b1===256
if(a4&&b3){s=a8-3
for(a4=a5.length,r=a6.length,q=a5.$flags|0,p=a7;p<s;a9=l){o=a9+b0
n=o+b0
m=n+b0
l=m+b0
k=a9>0
if(k&&a9<1&&m>0&&m<1){j=B.d.C(a9*1023+0.5)
i=B.d.C(o*1023+0.5)
h=B.d.C(n*1023+0.5)
g=B.d.C(m*1023+0.5)}else{if(!k)j=0
else j=a9>=1?a3:B.d.C(a9*1023+0.5)
if(!(o>0))i=0
else i=o>=1?a3:B.d.C(o*1023+0.5)
if(!(n>0))h=0
else h=n>=1?a3:B.d.C(n*1023+0.5)
if(!(m>0))g=0
else g=m>=1?a3:B.d.C(m*1023+0.5)}if(!(j>=0&&j<r))return A.a(a6,j)
f=a6[j]
if(!(i>=0&&i<r))return A.a(a6,i)
e=a6[i]
if(!(h>=0&&h<r))return A.a(a6,h)
d=a6[h]
if(!(g>=0&&g<r))return A.a(a6,g)
c=a6[g]
k=p+1
b=p+2
a=p+3
if((f&e&d&c)>>>0>=4278190080){q&2&&A.d(a5)
if(!(p>=0&&p<a4))return A.a(a5,p)
a5[p]=f
if(!(k>=0&&k<a4))return A.a(a5,k)
a5[k]=e
if(!(b>=0&&b<a4))return A.a(a5,b)
a5[b]=d
if(!(a>=0&&a<a4))return A.a(a5,a)
a5[a]=c}else{if(!(p>=0&&p<a4))return A.a(a5,p)
a0=A.z(f,a5[p])
q&2&&A.d(a5)
a5[p]=a0
if(!(k>=0&&k<a4))return A.a(a5,k)
a5[k]=A.z(e,a5[k])
if(!(b>=0&&b<a4))return A.a(a5,b)
a5[b]=A.z(d,a5[b])
if(!(a>=0&&a<a4))return A.a(a5,a)
a5[a]=A.z(c,a5[a])}p+=4}while(p<a8){if(!(a9>0))a1=0
else a1=a9>=1?a3:B.d.C(a9*1023+0.5)
if(!(a1>=0&&a1<r))return A.a(a6,a1)
l=a6[a1]
if(!(p>=0&&p<a4))return A.a(a5,p)
l=A.z(l,a5[p])
q&2&&A.d(a5)
a5[p]=l
a9+=b0;++p}}else if(b3)for(a4=a6.length,r=a5.length,q=a5.$flags|0,p=a7;p<a8;){if(!(a9>0))a1=0
else a1=a9>=1?a3:B.d.C(a9*1023+0.5)
if(!(a1>=0&&a1<a4))return A.a(a6,a1)
l=A.an(a6[a1],b1)
if(!(p>=0&&p<r))return A.a(a5,p)
l=A.z(l,a5[p])
q&2&&A.d(a5)
a5[p]=l
a9+=b0;++p}else if(a4)for(a4=a6.length,r=a5.length,q=a5.$flags|0,p=a7;p<a8;){if(!(a9>0))a1=0
else a1=a9>=1?a3:B.d.C(a9*1023+0.5)
if(!(a1>=0&&a1<a4))return A.a(a6,a1)
l=A.P(a6[a1],b2)
if(!(p>=0&&p<r))return A.a(a5,p)
l=A.z(l,a5[p])
q&2&&A.d(a5)
a5[p]=l
a9+=b0;++p}else for(a4=a6.length,r=a5.length,q=a5.$flags|0,p=a7;p<a8;){if(!(a9>0))a1=0
else a1=a9>=1?a3:B.d.C(a9*1023+0.5)
if(!(a1>=0&&a1<a4))return A.a(a6,a1)
a2=A.an(A.P(a6[a1],b2),b1)
if(!(p>=0&&p<r))return A.a(a5,p)
l=A.z(a2,a5[p])
q&2&&A.d(a5)
a5[p]=l
a9+=b0;++p}},
q5(b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2
if(b9===0||b7.b===0)return
s=c8-c6
r=c9-c7
q=1/Math.max(0.001,Math.sqrt(s*s+r*r))
p=c0*q
o=c1*q
n=c2*q
m=c3*q
l=(c4-c6)*q
k=(c5-c7)*q
j=b7.b*2
i=b7.a.gt()
h=b9<255
g=b8.length
if(1023>=g)return A.a(b8,1023)
f=b8[1023]
e=f>=4278190080
for(d=i.length,c=b3.length,g=g<1024,b=0;b<j;b+=2){if(!(b<d))return A.a(i,b)
a=i[b]
a0=b+1
if(!(a0<d))return A.a(i,a0)
a1=i[a0]
a2=a>>>16&65535
a3=a&65535
a4=a1>>>8
a5=(a1&255)+1
a6=a2+0.5
a7=a3+0.5
a8=p*a7+n*a6+l
a9=o*a7+m*a6+k
b0=(a2-b5)*b6+(a3-b4)
b1=b0+a4
if(b0<0||b1>c||g)continue
if(a4>=8)if(!(Math.abs(a9)>=1&&a9*o>=0))a0=Math.abs(a8)>=1&&a8*p>=0
else a0=!0
else a0=!1
if(a0){b2=h?A.P(f,b9):f
A.m_(b3,null,null,b0,a4,a5===256?b2:A.an(b2,a5))
continue}A.q0(b3,b8,b0,b1,a8,a9,p,o,a5,b9,h,f,e)}},
q0(a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=1023,a5=b5===256&&!b7,a6=b0-3
if(a5){for(a5=a7.length,s=a8.length,r=b8!==0,q=a7.$flags|0,p=a9;p<a6;){o=b1*b1+b2*b2
b1+=b3
b2+=b4
n=b1*b1+b2*b2
b1+=b3
b2+=b4
m=b1*b1+b2*b2
b1+=b3
b2+=b4
l=b1*b1+b2*b2
b1+=b3
b2+=b4
if(o>=1&&n>=1&&m>=1&&l>=1){if(b9){q&2&&A.d(a7)
if(!(p>=0&&p<a5))return A.a(a7,p)
a7[p]=b8
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=b8
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=b8
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=b8}else if(r){if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.z(b8,a7[p])
q&2&&A.d(a7)
a7[p]=k
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=A.z(b8,a7[k])
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=A.z(b8,a7[k])
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=A.z(b8,a7[k])}p+=4
continue}j=Math.sqrt(o)
i=Math.sqrt(n)
h=Math.sqrt(m)
g=Math.sqrt(l)
k=!(j<1)?a4:B.d.C(j*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
f=a8[k]
k=!(i<1)?a4:B.d.C(i*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
e=a8[k]
k=!(h<1)?a4:B.d.C(h*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
d=a8[k]
k=!(g<1)?a4:B.d.C(g*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
c=a8[k]
k=p+1
b=p+2
a=p+3
if((f&e&d&c)>>>0>=4278190080){q&2&&A.d(a7)
if(!(p>=0&&p<a5))return A.a(a7,p)
a7[p]=f
if(!(k>=0&&k<a5))return A.a(a7,k)
a7[k]=e
if(!(b>=0&&b<a5))return A.a(a7,b)
a7[b]=d
if(!(a>=0&&a<a5))return A.a(a7,a)
a7[a]=c}else{if(!(p>=0&&p<a5))return A.a(a7,p)
a0=A.z(f,a7[p])
q&2&&A.d(a7)
a7[p]=a0
if(!(k>=0&&k<a5))return A.a(a7,k)
a7[k]=A.z(e,a7[k])
if(!(b>=0&&b<a5))return A.a(a7,b)
a7[b]=A.z(d,a7[b])
if(!(a>=0&&a<a5))return A.a(a7,a)
a7[a]=A.z(c,a7[a])}p+=4}while(p<b0){a1=b1*b1+b2*b2
a2=!(a1<1)?a4:B.d.C(Math.sqrt(a1)*1023+0.5)
if(!(a2>=0&&a2<s))return A.a(a8,a2)
r=a8[a2]
if(!(p>=0&&p<a5))return A.a(a7,p)
r=A.z(r,a7[p])
q&2&&A.d(a7)
a7[p]=r
b1+=b3
b2+=b4;++p}}else{for(a5=a7.length,s=b5<256,r=a8.length,q=a7.$flags|0,p=a9;p<a6;){o=b1*b1+b2*b2
b1+=b3
b2+=b4
n=b1*b1+b2*b2
b1+=b3
b2+=b4
m=b1*b1+b2*b2
b1+=b3
b2+=b4
l=b1*b1+b2*b2
b1+=b3
b2+=b4
if(o>=1&&n>=1&&m>=1&&l>=1){c=b8
d=c
e=d
f=e}else{j=Math.sqrt(o)
i=Math.sqrt(n)
h=Math.sqrt(m)
g=Math.sqrt(l)
k=!(j<1)?a4:B.d.C(j*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
f=a8[k]
k=!(i<1)?a4:B.d.C(i*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
e=a8[k]
k=!(h<1)?a4:B.d.C(h*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
d=a8[k]
k=!(g<1)?a4:B.d.C(g*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
c=a8[k]}if(b7){f=A.P(f,b6)
e=A.P(e,b6)
d=A.P(d,b6)
c=A.P(c,b6)}if(s){f=A.an(f,b5)
e=A.an(e,b5)
d=A.an(d,b5)
c=A.an(c,b5)}if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.z(f,a7[p])
q&2&&A.d(a7)
a7[p]=k
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=A.z(e,a7[k])
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=A.z(d,a7[k])
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=A.z(c,a7[k])
p+=4}while(p<b0){a1=b1*b1+b2*b2
a2=!(a1<1)?a4:B.d.C(Math.sqrt(a1)*1023+0.5)
if(!(a2>=0&&a2<r))return A.a(a8,a2)
a3=a8[a2]
if(b7)a3=A.P(a3,b6)
if(s)a3=A.an(a3,b5)
if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.z(a3,a7[p])
q&2&&A.d(a7)
a7[p]=k
b1+=b3
b2+=b4;++p}}},
aK(a){var s=A.j(a)+128
return B.c.O(s+B.c.O(s,8),8)},
lZ(a,b,c,d,e){var s
switch(e){case 1:s=a*b
break
case 3:s=2*b<=d?2*a*b:c*d-2*(c-a)*(d-b)
break
case 4:s=Math.min(a*d,b*c)
break
case 5:s=Math.max(a*d,b*c)
break
case 8:s=2*a
s=s<=c?s*b:c*d-2*(c-a)*(d-b)
break
case 10:s=Math.abs(a*d-b*c)
break
case 11:s=a*d+b*c-2*a*b
break
default:s=a*d
break}return A.aK(a*(255-d)+b*(255-c)+s)},
bt(a,b,c){var s,r,q,p,o,n,m,l,k,j
if(a===0)return b
if(b===0)return a
s=a>>>24
r=b>>>24
q=a>>>16&255
p=b>>>16&255
o=a>>>8&255
n=b>>>8&255
m=a&255
l=b&255
if(c===16)return(Math.min(255,s+r)<<24|Math.min(255,q+p)<<16|Math.min(255,o+n)<<8|Math.min(255,m+l))>>>0
k=s+r-A.aK(s*r)
j=!0
if(c!==6)if(c!==7)if(c!==9)j=c>=12&&c<=15
if(j)return A.pX(q,o,m,p,n,l,s,r,k,c)
if(c===2)return(k<<24|q+p-A.aK(q*p)<<16|o+n-A.aK(o*n)<<8|m+l-A.aK(m*l))>>>0
return(k<<24|A.lZ(q,p,s,r,c)<<16|A.lZ(o,n,s,r,c)<<8|A.lZ(m,l,s,r,c))>>>0},
pX(a,b,c,d,e,f,g,h,i,j){var s=a/g,r=b/g,q=c/g,p=new A.b5(s,r,q),o=d/h,n=e/h,m=f/h,l=new A.b5(o,n,m)
switch(j){case 12:s=A.ip(A.nk(p,A.m0(l)),A.fL(l))
break
case 13:s=A.ip(A.nk(l,A.m0(p)),A.fL(l))
break
case 14:s=A.ip(p,A.fL(l))
break
case 15:s=A.ip(l,A.fL(p))
break
default:s=new A.b5(A.lY(o,s,j),A.lY(n,r,j),A.lY(m,q,j))
break}r=new A.io(h,g,i)
q=r.$3(a,d,s.a)
if(typeof q!=="number")return q.bj()
o=r.$3(b,e,s.b)
if(typeof o!=="number")return o.bj()
s=r.$3(c,f,s.c)
if(typeof s!=="number")return A.O(s)
return(i<<24|q<<16|o<<8|s)>>>0},
lY(a,b,c){var s,r
if(c===6){if(a===0)s=0
else s=b===1?1:Math.min(1,a/(1-b))
return s}if(c===7){if(a===1)s=1
else s=b===0?0:1-Math.min(1,(1-a)/b)
return s}if(b<=0.5)return a-(1-2*b)*a*(1-a)
r=a<=0.25?((16*a-12)*a+4)*a:Math.sqrt(a)
return a+(2*b-1)*(r-a)},
fL(a){return 0.3*a.a+0.59*a.b+0.11*a.c},
m0(a){var s=a.a,r=a.b,q=a.c
return Math.max(s,Math.max(r,q))-Math.min(s,Math.min(r,q))},
nk(a,b){var s=a.a,r=a.b,q=a.c,p=Math.min(s,Math.min(r,q)),o=A.m0(a)
if(o===0)return B.bh
return new A.b5((s-p)*b/o,(r-p)*b/o,(q-p)*b/o)},
ip(a,b){var s=b-A.fL(a),r=a.a,q=a.b,p=a.c,o=new A.iq(s,Math.min(r,Math.min(q,p))+s,b,Math.max(r,Math.max(q,p))+s)
return new A.b5(o.$1(r),o.$1(q),o.$1(p))},
nj(a,b){var s,r,q,p,o,n,m,l,k,j
if(a===0)return b
if(b===0)return a
s=a>>>24
r=b>>>24
q=255-s
p=255-r
o=a>>>16&255
n=b>>>16&255
m=a>>>8&255
l=b>>>8&255
k=a&255
j=b&255
return(s+r-A.aK(s*r)<<24|A.aK(o*p+n*q+o*n)<<16|A.aK(m*p+l*q+m*l)<<8|A.aK(k*p+j*q+k*j))>>>0},
q3(a,b,c,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d
if(a2===0)return
if(a4!=null&&A.te(a4,b,c,a0,a1.a,a1.b,a2,a3))return
s=a1.a.gt()
r=a1.b*2
if(a3===1){for(q=a.length,p=s.length,o=0,n=0,m=0,l=0;l<r;l+=2){if(!(l<p))return A.a(s,l)
k=s[l]
j=l+1
if(!(j<p))return A.a(s,j)
i=s[j]
h=A.an(a2,(i&255)+1)
if(h===0)continue
g=((k>>>16&65535)-c)*a0+(k&65535)-b
f=g+(i>>>8)
for(e=g;e<f;++e){if(!(e>=0&&e<q))return A.a(a,e)
d=a[e]
if(h!==o||d!==n){m=A.nj(h,d)
n=d
o=h}a.$flags&2&&A.d(a)
a[e]=m}}return}for(q=a.length,p=s.length,o=0,n=0,m=0,l=0;l<r;l+=2){if(!(l<p))return A.a(s,l)
k=s[l]
j=l+1
if(!(j<p))return A.a(s,j)
i=s[j]
h=A.an(a2,(i&255)+1)
if(h===0)continue
g=((k>>>16&65535)-c)*a0+(k&65535)-b
f=g+(i>>>8)
for(e=g;e<f;++e){if(!(e>=0&&e<q))return A.a(a,e)
d=a[e]
if(h!==o||d!==n){m=A.bt(h,d,a3)
n=d
o=h}a.$flags&2&&A.d(a)
a[e]=m}}},
nl(a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b
if(b0<=0)return
s=b0<255
r=a1*a2+a0
q=a5*a6+a4
for(p=a9===0,o=a.length,n=a3.length,m=a9===1,l=0,k=0,j=0,i=0,h=0,g=0;g<a8;++g,r+=a2,q+=a6)for(f=0;f<a7;++f){e=q+f
if(!(e>=0&&e<n))return A.a(a3,e)
d=a3[e]
if(d===0)continue
if(s){if(d!==l){k=A.P(d,b0)
l=d}if(k===0)continue
d=k}e=r+f
if(!(e>=0&&e<o))return A.a(a,e)
c=a[e]
if(c===0){a.$flags&2&&A.d(a)
a[e]=d
continue}if(p){b=A.z(d,c)
a.$flags&2&&A.d(a)
a[e]=b}else{if(d!==j||c!==i){h=m?A.nj(d,c):A.bt(d,c,a9)
i=c
j=d}a.$flags&2&&A.d(a)
a[e]=h}}},
ir:function ir(a,b,c){this.a=a
this.b=b
this.c=c},
io:function io(a,b,c){this.a=a
this.b=b
this.c=c},
iq:function iq(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hj(a,b){var s=0,r=A.ky(t.D),q,p,o,n,m,l,k,j
var $async$hj=A.kP(function(c,d){if(c===1)return A.kn(d,r)
for(;;)switch(s){case 0:l=v.G
k=A.H(A.H(A.H(A.H(new l.Blob(A.h([a],t.aA))).stream()).pipeThrough(A.H(new l.DecompressionStream("gzip")))).getReader())
j=new A.iE(A.h([],t.bs))
l=t.eo,p=t.m,o=0
case 3:s=5
return A.cR(A.hr(A.H(k.read()),p),$async$hj)
case 5:n=d
if(A.aB(n.done)){s=4
break}m=l.a(n.value)
if(m==null)m=null
if(m==null||m.length===0){s=3
break}o+=m.length
s=o>b?6:7
break
case 6:s=8
return A.cR(A.hr(A.H(k.cancel()),t.iD),$async$hj)
case 8:throw A.b(B.aq)
case 7:j.j(0,m)
s=3
break
case 4:q=j.l0()
s=1
break
case 1:return A.ko(q,r)}})
return A.kp($async$hj,r)},
tb(){var s,r,q=null,p={},o=new A.j1(new A.de(q,q,q,q,t.cI))
p.a=!1
p.b=0
p.c=A.lE(q,t.H)
s=A.H(v.G.self)
p=new A.l3(p,new A.l4(p,o),o)
if(typeof p=="function")A.k(A.a2("Attempting to rewrap a JS function.",q))
r=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.qP,p)
r[$.my()]=p
s.onmessage=r},
l4:function l4(a,b){this.a=a
this.b=b},
l3:function l3(a,b,c){this.a=a
this.b=b
this.c=c},
l2:function l2(a,b,c){this.a=a
this.b=b
this.c=c},
j1:function j1(a){this.a=a},
or(a){return v.mangledGlobalNames[a]},
o9(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g=c-7
for(s=a.length,r=b,q=0;r<g;){if(!(r>=0&&r<s))return A.a(a,r)
p=a[r]
o=r+1
if(!(o<s))return A.a(a,o)
o=a[o]
n=r+2
if(!(n<s))return A.a(a,n)
n=a[n]
m=r+3
if(!(m<s))return A.a(a,m)
m=a[m]
l=r+4
if(!(l<s))return A.a(a,l)
l=a[l]
k=r+5
if(!(k<s))return A.a(a,k)
k=a[k]
j=r+6
if(!(j<s))return A.a(a,j)
j=a[j]
i=r+7
if(!(i<s))return A.a(a,i)
q=(q|p|o|n|m|l|k|j|a[i])>>>0
r+=8}for(;r<c;r=h){h=r+1
if(!(r>=0&&r<s))return A.a(a,r)
q=(q|a[r])>>>0}return q!==0},
qZ(a,b,c){var s,r,q,p,o,n,m,l=c-3
for(s=a.length,r=0;r<l;){q=b+r
if(!(q>=0&&q<s))return A.a(a,q)
p=a[q]
o=q+1
if(!(o<s))return A.a(a,o)
o=a[o]
n=q+2
if(!(n<s))return A.a(a,n)
n=a[n]
m=q+3
if(!(m<s))return A.a(a,m)
if((p|o|n|a[m])>>>0!==0){if(p!==0)return r
if(o!==0)return r+1
if(n!==0)return r+2
return r+3}r+=4}while(r<c){p=b+r
if(!(p>=0&&p<s))return A.a(a,p)
if(a[p]!==0)return r;++r}return c},
qY(a,b,c,d){var s,r,q,p,o,n,m=c-1,l=d+3
for(s=a.length;m>l;){r=b+m
if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=r-1
if(!(p>=0))return A.a(a,p)
p=a[p]
o=r-2
if(!(o>=0))return A.a(a,o)
o=a[o]
n=r-3
if(!(n>=0))return A.a(a,n)
if((q|p|o|a[n])>>>0!==0){if(q!==0)return m
if(p!==0)return m-1
if(o!==0)return m-2
return m-3}m-=4}while(m>d){q=b+m
if(!(q>=0&&q<s))return A.a(a,q)
if(a[q]!==0)return m;--m}return d},
oj(a,b,c,d){var s,r,q,p,o,n,m
if(b<=0||c<=0||d<0||d+b*c>a.length)return new A.bY([!0,0,0,0,0])
for(s=0;s<c;){r=d+s*b
if(A.o9(a,r,r+b))break;++s}if(s===c)return new A.bY([!0,0,0,0,0])
q=c-1
while(q>s){r=d+q*b
if(A.o9(a,r,r+b))break;--q}p=b-1
o=s
n=p
m=0
for(;;){if(!(o<=q)){p=n
break}r=d+o*b
if(n>0)n=A.qZ(a,r,n)
if(m<p)m=A.qY(a,r,b,m)
if(n===0&&m===p){p=n
break}++o}return new A.bY([!1,m,q,p,s])},
ms(a,b,c,d,e,f,g,h,i,j){var s,r
for(s=0;s<j;++s){r=e+s*f
B.k.T(d,r,r+i,a,b+(h+s)*c+g)}},
rs(a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4
for(s=a5.length,r=a7.length,q=0;p=q+256,p<=a9;){for(o=0;q<p;q+=8){n=a6+q
m=a8+q
if(!(n>=0&&n<s))return A.a(a5,n)
l=a5[n]
if(!(m>=0&&m<r))return A.a(a7,m)
k=a7[m]
j=n+1
if(!(j<s))return A.a(a5,j)
j=a5[j]
i=m+1
if(!(i<r))return A.a(a7,i)
i=a7[i]
h=n+2
if(!(h<s))return A.a(a5,h)
h=a5[h]
g=m+2
if(!(g<r))return A.a(a7,g)
g=a7[g]
f=n+3
if(!(f<s))return A.a(a5,f)
f=a5[f]
e=m+3
if(!(e<r))return A.a(a7,e)
e=a7[e]
d=n+4
if(!(d<s))return A.a(a5,d)
d=a5[d]
c=m+4
if(!(c<r))return A.a(a7,c)
c=a7[c]
b=n+5
if(!(b<s))return A.a(a5,b)
b=a5[b]
a=m+5
if(!(a<r))return A.a(a7,a)
a=a7[a]
a0=n+6
if(!(a0<s))return A.a(a5,a0)
a0=a5[a0]
a1=m+6
if(!(a1<r))return A.a(a7,a1)
a1=a7[a1]
a2=n+7
if(!(a2<s))return A.a(a5,a2)
a2=a5[a2]
a3=m+7
if(!(a3<r))return A.a(a7,a3)
o=(o|l^k|j^i|h^g|f^e|d^c|b^a|a0^a1|a2^a7[a3])>>>0}if(o!==0)return!1}a4=a9-7
for(o=0;q<a4;){n=a6+q
m=a8+q
if(!(n>=0&&n<s))return A.a(a5,n)
p=a5[n]
if(!(m>=0&&m<r))return A.a(a7,m)
l=a7[m]
k=n+1
if(!(k<s))return A.a(a5,k)
k=a5[k]
j=m+1
if(!(j<r))return A.a(a7,j)
j=a7[j]
i=n+2
if(!(i<s))return A.a(a5,i)
i=a5[i]
h=m+2
if(!(h<r))return A.a(a7,h)
h=a7[h]
g=n+3
if(!(g<s))return A.a(a5,g)
g=a5[g]
f=m+3
if(!(f<r))return A.a(a7,f)
f=a7[f]
e=n+4
if(!(e<s))return A.a(a5,e)
e=a5[e]
d=m+4
if(!(d<r))return A.a(a7,d)
d=a7[d]
c=n+5
if(!(c<s))return A.a(a5,c)
c=a5[c]
b=m+5
if(!(b<r))return A.a(a7,b)
b=a7[b]
a=n+6
if(!(a<s))return A.a(a5,a)
a=a5[a]
a0=m+6
if(!(a0<r))return A.a(a7,a0)
a0=a7[a0]
a1=n+7
if(!(a1<s))return A.a(a5,a1)
a1=a5[a1]
a2=m+7
if(!(a2<r))return A.a(a7,a2)
o=(o|p^l|k^j|i^h|g^f|e^d|c^b|a^a0|a1^a7[a2])>>>0
q+=8}while(q<a9){p=a6+q
if(!(p>=0&&p<s))return A.a(a5,p)
p=a5[p]
l=a8+q
if(!(l>=0&&l<r))return A.a(a7,l)
o=(o|p^a7[l])>>>0;++q}return o===0},
op(a,b,c,d,e){if(e<=0)return!0
if(b<0||d<0||b+e>a.length||d+e>c.length)return!1
return A.rs(a,b,c,d,e)}},B={}
var w=[A,J,B]
var $={}
A.lJ.prototype={}
J.fo.prototype={
M(a,b){return a===b},
ga0(a){return A.ei(a)},
E(a){return"Instance of '"+A.fC(a)+"'"},
gad(a){return A.cW(A.me(this))}}
J.dY.prototype={
E(a){return String(a)},
cV(a,b){return b||a},
ga0(a){return a?519018:218159},
gad(a){return A.cW(t.y)},
$iR:1,
$in:1}
J.d3.prototype={
M(a,b){return null==b},
E(a){return"null"},
ga0(a){return 0},
$iR:1}
J.e_.prototype={$ia8:1}
J.c4.prototype={
ga0(a){return A.pJ(a)},
E(a){return String(a)}}
J.fB.prototype={}
J.dc.prototype={}
J.bE.prototype={
E(a){var s=a[$.ot()]
if(s==null)s=a[$.my()]
if(s==null)return this.hX(a)
return"JavaScript function for "+J.bp(s)},
$icy:1}
J.d5.prototype={
ga0(a){return 0},
E(a){return String(a)}}
J.d6.prototype={
ga0(a){return 0},
E(a){return String(a)}}
J.v.prototype={
cv(a,b){return new A.bA(a,A.Z(a).i("@<1>").P(b).i("bA<1,2>"))},
j(a,b){A.Z(a).c.a(b)
a.$flags&1&&A.d(a,29)
a.push(b)},
be(a,b){a.$flags&1&&A.d(a,"removeAt",1)
if(b<0||b>=a.length)throw A.b(A.lW(b,null))
return a.splice(b,1)[0]},
ai(a,b){var s
A.Z(a).i("l<1>").a(b)
a.$flags&1&&A.d(a,"addAll",2)
if(Array.isArray(b)){this.ig(a,b)
return}for(s=J.bo(b);s.u();)a.push(s.gD())},
ig(a,b){var s,r
t.dG.a(b)
s=b.length
if(s===0)return
if(a===b)throw A.b(A.aM(a))
for(r=0;r<s;++r)a.push(b[r])},
l(a){a.$flags&1&&A.d(a,"clear","clear")
a.length=0},
by(a,b,c){var s=A.Z(a)
return new A.X(a,s.P(c).i("1(2)").a(b),s.i("@<1>").P(c).i("X<1,2>"))},
aM(a,b){return A.im(a,b,null,A.Z(a).c)},
ab(a,b){if(!(b>=0&&b<a.length))return A.a(a,b)
return a[b]},
d_(a,b,c){var s=a.length
if(b>s)throw A.b(A.al(b,0,s,"start",null))
if(c==null)c=s
else if(c<b||c>s)throw A.b(A.al(c,b,s,"end",null))
if(b===c)return A.h([],A.Z(a))
return A.h(a.slice(b,c),A.Z(a))},
ga_(a){if(a.length>0)return a[0]
throw A.b(A.ai())},
ga5(a){var s=a.length
if(s>0)return a[s-1]
throw A.b(A.ai())},
gal(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
return a[0]}if(s===0)throw A.b(A.ai())
throw A.b(A.dX())},
bf(a,b,c){a.$flags&1&&A.d(a,18)
A.b3(b,c,a.length)
a.splice(b,c-b)},
T(a,b,c,d,e){var s,r,q,p
A.Z(a).i("l<1>").a(d)
a.$flags&2&&A.d(a,5)
A.b3(b,c,a.length)
s=c-b
if(s===0)return
A.aO(e,"skipCount")
r=A.m(d)
r=A.fe(J.lz(d.a,e),r.c,r.y[1])
r=A.a4(r,A.m(r).i("l.E"))
r.$flags=1
q=r
if(s>q.length)throw A.b(A.mY())
if(0<b)for(p=s-1;p>=0;--p){if(!(p>=0&&p<q.length))return A.a(q,p)
a[b+p]=q[p]}else for(p=0;p<s;++p){if(!(p>=0&&p<q.length))return A.a(q,p)
a[b+p]=q[p]}},
aw(a,b,c,d){var s
a.$flags&2&&A.d(a,"fillRange")
A.b3(b,c,a.length)
A.Z(a).c.a(d)
for(s=b;s<c;++s)a[s]=d},
aX(a,b){var s,r
A.Z(a).i("n(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(b.$1(a[r]))return!0
if(a.length!==s)throw A.b(A.aM(a))}return!1},
b2(a,b){var s,r
A.Z(a).i("n(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(!b.$1(a[r]))return!1
if(a.length!==s)throw A.b(A.aM(a))}return!0},
b5(a,b){var s,r,q,p,o,n=A.Z(a)
n.i("c(1,1)?").a(b)
a.$flags&2&&A.d(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.r8()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.bi()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.dF(b,2))
if(p>0)this.jm(a,p)},
eA(a){return this.b5(a,null)},
jm(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
aj(a,b){var s
for(s=0;s<a.length;++s)if(J.p(a[s],b))return!0
return!1},
gS(a){return a.length===0},
gac(a){return a.length!==0},
E(a){return A.lG(a,"[","]")},
gG(a){return new J.cv(a,a.length,A.Z(a).i("cv<1>"))},
ga0(a){return A.ei(a)},
gm(a){return a.length},
sm(a,b){a.$flags&1&&A.d(a,"set length","change the length of")
if(b<0)throw A.b(A.al(b,0,null,"newLength",null))
if(b>a.length)A.Z(a).c.a(null)
a.length=b},
h(a,b){A.j(b)
if(!(b>=0&&b<a.length))throw A.b(A.hq(a,b))
return a[b]},
k(a,b,c){A.Z(a).c.a(c)
a.$flags&2&&A.d(a)
if(!(b>=0&&b<a.length))throw A.b(A.hq(a,b))
a[b]=c},
$iw:1,
$il:1,
$ix:1}
J.fp.prototype={
l7(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.fC(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.hJ.prototype={}
J.cv.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.aa(q)
throw A.b(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iT:1}
J.d4.prototype={
au(a,b){var s
A.du(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gee(b)
if(this.gee(a)===s)return 0
if(this.gee(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gee(a){return a===0?1/a<0:a<0},
C(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.b(A.bT(""+a+".toInt()"))},
bO(a){var s,r
if(a>=0){if(a<=2147483647){s=a|0
return a===s?s:s+1}}else if(a>=-2147483648)return a|0
r=Math.ceil(a)
if(isFinite(r))return r
throw A.b(A.bT(""+a+".ceil()"))},
b3(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.b(A.bT(""+a+".floor()"))},
W(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.b(A.bT(""+a+".round()"))},
ej(a){if(a<0)return-Math.round(-a)
else return Math.round(a)},
I(a,b,c){if(this.au(b,c)>0)throw A.b(A.hp(b))
if(this.au(a,b)<0)return b
if(this.au(a,c)>0)return c
return a},
E(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
ga0(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
aa(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
if(b<0)return s-b
else return s+b},
a3(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.fR(a,b)},
R(a,b){return(a|0)===a?a/b|0:this.fR(a,b)},
fR(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.b(A.bT("Result of truncating division is "+A.K(s)+": "+A.K(a)+" ~/ "+b))},
bj(a,b){if(b<0)throw A.b(A.hp(b))
return b>31?0:a<<b>>>0},
fK(a,b){return b>31?0:a<<b>>>0},
hR(a,b){var s
if(b<0)throw A.b(A.hp(b))
if(a>0)s=this.fL(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
O(a,b){var s
if(a>0)s=this.fL(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
fL(a,b){return b>31?0:a>>>b},
ey(a,b){if(b<0)throw A.b(A.hp(b))
return this.fM(a,b)},
fM(a,b){if(b>31)return 0
return a>>>b},
gad(a){return A.cW(t.q)},
$ibC:1,
$ii:1,
$iaC:1}
J.dZ.prototype={
bC(a,b){var s=this.bj(1,b-1)
return((a&s-1)>>>0)-((a&s)>>>0)},
gjX(a){var s,r=a<0?-a-1:a,q=r
for(s=32;q>=4294967296;){q=this.R(q,4294967296)
s+=32}return s-Math.clz32(q)},
gad(a){return A.cW(t.S)},
$iR:1,
$ic:1}
J.fq.prototype={
gad(a){return A.cW(t.i)},
$iR:1}
J.cz.prototype={
hT(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
d0(a,b,c){return a.substring(b,A.b3(b,c,a.length))},
hW(a,b){return this.d0(a,b,null)},
l4(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.pp(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.pq(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
aS(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.b(B.ak)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
au(a,b){var s
A.E(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
E(a){return a},
ga0(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gad(a){return A.cW(t.N)},
gm(a){return a.length},
h(a,b){A.j(b)
if(!(b>=0&&b<a.length))throw A.b(A.hq(a,b))
return a[b]},
$iR:1,
$ibC:1,
$ii0:1,
$it:1}
A.iE.prototype={
j(a,b){t.L.a(b)
B.a.j(this.b,b)
this.a=this.a+b.length},
l0(){var s,r,q,p,o,n,m,l=this,k=l.a
if(k===0)return $.oL()
s=l.b
r=s.length
if(r===1){if(0>=r)return A.a(s,0)
q=s[0]
l.a=0
B.a.l(s)
return q}q=new Uint8Array(k)
for(p=0,o=0;o<s.length;s.length===r||(0,A.aa)(s),++o,p=m){n=s[o]
m=p+n.length
B.o.A(q,p,m,n)}l.a=0
B.a.l(s)
return q},
gm(a){return this.a}}
A.ce.prototype={
gG(a){return new A.dK(J.bo(this.gaB()),A.m(this).i("dK<1,2>"))},
gm(a){return J.ah(this.gaB())},
gS(a){return J.cu(this.gaB())},
gac(a){return J.p1(this.gaB())},
aM(a,b){var s=A.m(this)
return A.fe(J.lz(this.gaB(),b),s.c,s.y[1])},
ab(a,b){return A.m(this).y[1].a(J.hv(this.gaB(),b))},
ga_(a){return A.m(this).y[1].a(J.lx(this.gaB()))},
ga5(a){return A.m(this).y[1].a(J.mM(this.gaB()))},
gal(a){return A.m(this).y[1].a(J.hw(this.gaB()))},
aj(a,b){return J.p_(this.gaB(),b)},
E(a){return J.bp(this.gaB())}}
A.dK.prototype={
u(){return this.a.u()},
gD(){return this.$ti.y[1].a(this.a.gD())},
$iT:1}
A.cw.prototype={
gaB(){return this.a}}
A.eE.prototype={$iw:1}
A.eC.prototype={
h(a,b){return this.$ti.y[1].a(J.a1(this.a,A.j(b)))},
k(a,b,c){var s=this.$ti
J.oU(this.a,b,s.c.a(s.y[1].a(c)))},
sm(a,b){J.p5(this.a,b)},
j(a,b){var s=this.$ti
J.mJ(this.a,s.c.a(s.y[1].a(b)))},
be(a,b){return this.$ti.y[1].a(J.p4(this.a,b))},
T(a,b,c,d,e){var s=this.$ti
J.ly(this.a,b,c,A.fe(s.i("l<2>").a(d),s.y[1],s.c),e)},
A(a,b,c,d){return this.T(0,b,c,d,0)},
$iw:1,
$ix:1}
A.bA.prototype={
cv(a,b){return new A.bA(this.a,this.$ti.i("@<1>").P(b).i("bA<1,2>"))},
gaB(){return this.a}}
A.bB.prototype={
dP(a,b,c){return new A.bB(this.a,this.$ti.i("@<1,2>").P(b).P(c).i("bB<1,2,3,4>"))},
a2(a){return this.a.a2(a)},
h(a,b){return this.$ti.i("4?").a(this.a.h(0,b))},
k(a,b,c){var s=this.$ti
s.y[2].a(b)
s.y[3].a(c)
this.a.k(0,s.c.a(b),s.y[1].a(c))},
ai(a,b){var s=this.$ti
this.a.ai(0,new A.bB(s.i("W<3,4>").a(b),s.i("bB<3,4,1,2>")))},
J(a,b){return this.$ti.i("4?").a(this.a.J(0,b))},
l(a){this.a.l(0)},
aQ(a,b){this.a.aQ(0,new A.hB(this,this.$ti.i("~(3,4)").a(b)))},
gao(){var s=this.$ti
return A.fe(this.a.gao(),s.c,s.y[2])},
gm(a){var s=this.a
return s.gm(s)},
gS(a){var s=this.a
return s.gS(s)},
gac(a){var s=this.a
return s.gac(s)},
gb1(){return this.a.gb1().by(0,new A.hA(this),this.$ti.i("ak<3,4>"))},
aK(a,b){this.a.aK(0,new A.hC(this,this.$ti.i("n(3,4)").a(b)))}}
A.hB.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.hA.prototype={
$1(a){var s=this.a.$ti
s.i("ak<1,2>").a(a)
return new A.ak(s.y[2].a(a.a),s.y[3].a(a.b),s.i("ak<3,4>"))},
$S(){return this.a.$ti.i("ak<3,4>(ak<1,2>)")}}
A.hC.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
return this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("n(1,2)")}}
A.br.prototype={
E(a){return"LateInitializationError: "+this.a}}
A.l6.prototype={
$0(){return A.lE(null,t.H)},
$S:35}
A.ig.prototype={}
A.w.prototype={}
A.ae.prototype={
gG(a){var s=this
return new A.bF(s,s.gm(s),A.m(s).i("bF<ae.E>"))},
gS(a){return this.gm(this)===0},
ga_(a){if(this.gm(this)===0)throw A.b(A.ai())
return this.ab(0,0)},
ga5(a){var s=this
if(s.gm(s)===0)throw A.b(A.ai())
return s.ab(0,s.gm(s)-1)},
gal(a){var s=this
if(s.gm(s)===0)throw A.b(A.ai())
if(s.gm(s)>1)throw A.b(A.dX())
return s.ab(0,0)},
aj(a,b){var s,r=this,q=r.gm(r)
for(s=0;s<q;++s){if(J.p(r.ab(0,s),b))return!0
if(q!==r.gm(r))throw A.b(A.aM(r))}return!1},
by(a,b,c){var s=A.m(this)
return new A.X(this,s.P(c).i("1(ae.E)").a(b),s.i("@<ae.E>").P(c).i("X<1,2>"))},
aM(a,b){return A.im(this,b,null,A.m(this).i("ae.E"))}}
A.cF.prototype={
i_(a,b,c,d){var s,r=this.b
A.aO(r,"start")
s=this.c
if(s!=null){A.aO(s,"end")
if(r>s)throw A.b(A.al(r,0,s,"start",null))}},
giF(){var s=J.ah(this.a),r=this.c
if(r==null||r>s)return s
return r},
gjy(){var s=J.ah(this.a),r=this.b
if(r>s)return s
return r},
gm(a){var s,r=J.ah(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
ab(a,b){var s=this,r=s.gjy()+b
if(b<0||r>=s.giF())throw A.b(A.hH(b,s.gm(0),s,"index"))
return J.hv(s.a,r)},
aM(a,b){var s,r,q=this
A.aO(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.dP(q.$ti.i("dP<1>"))
return A.im(q.a,s,r,q.$ti.c)},
el(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.B(n),l=m.gm(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.lI(0,n):J.lH(0,n)}r=A.aX(s,m.ab(n,o),b,p.$ti.c)
for(q=1;q<s;++q){B.a.k(r,q,m.ab(n,o+q))
if(m.gm(n)<l)throw A.b(A.aM(p))}return r}}
A.bF.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=J.B(q),o=p.gm(q)
if(r.b!==o)throw A.b(A.aM(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.ab(q,s);++r.c
return!0},
$iT:1}
A.cC.prototype={
gG(a){return new A.e3(J.bo(this.a),this.b,A.m(this).i("e3<1,2>"))},
gm(a){return J.ah(this.a)},
gS(a){return J.cu(this.a)},
ga_(a){return this.b.$1(J.lx(this.a))},
ga5(a){return this.b.$1(J.mM(this.a))},
gal(a){return this.b.$1(J.hw(this.a))},
ab(a,b){return this.b.$1(J.hv(this.a,b))}}
A.dO.prototype={$iw:1}
A.e3.prototype={
u(){var s=this,r=s.b
if(r.u()){s.a=s.c.$1(r.gD())
return!0}s.a=null
return!1},
gD(){var s=this.a
return s==null?this.$ti.y[1].a(s):s},
$iT:1}
A.X.prototype={
gm(a){return J.ah(this.a)},
ab(a,b){return this.b.$1(J.hv(this.a,b))}}
A.ev.prototype={
gG(a){return new A.ew(J.bo(this.a),this.b,this.$ti.i("ew<1>"))}}
A.ew.prototype={
u(){var s,r
for(s=this.a,r=this.b;s.u();)if(r.$1(s.gD()))return!0
return!1},
gD(){return this.a.gD()},
$iT:1}
A.bN.prototype={
aM(a,b){A.hx(b,"count",t.S)
A.aO(b,"count")
return new A.bN(this.a,this.b+b,A.m(this).i("bN<1>"))},
gG(a){var s=this.a
return new A.eo(s.gG(s),this.b,A.m(this).i("eo<1>"))}}
A.d1.prototype={
gm(a){var s=this.a,r=s.gm(s)-this.b
if(r>=0)return r
return 0},
aM(a,b){A.hx(b,"count",t.S)
A.aO(b,"count")
return new A.d1(this.a,this.b+b,this.$ti)},
$iw:1}
A.eo.prototype={
u(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.u()
this.b=0
return s.u()},
gD(){return this.a.gD()},
$iT:1}
A.dP.prototype={
gG(a){return B.ad},
gS(a){return!0},
gm(a){return 0},
ga_(a){throw A.b(A.ai())},
ga5(a){throw A.b(A.ai())},
gal(a){throw A.b(A.ai())},
ab(a,b){throw A.b(A.al(b,0,0,"index",null))},
aj(a,b){return!1},
aM(a,b){A.aO(b,"count")
return this},
el(a,b){var s=this.$ti.c
return b?J.lI(0,s):J.lH(0,s)}}
A.dQ.prototype={
u(){return!1},
gD(){throw A.b(A.ai())},
$iT:1}
A.ex.prototype={
gG(a){return new A.ey(J.bo(this.a),this.$ti.i("ey<1>"))}}
A.ey.prototype={
u(){var s,r
for(s=this.a,r=this.$ti.c;s.u();)if(r.b(s.gD()))return!0
return!1},
gD(){return this.$ti.c.a(this.a.gD())},
$iT:1}
A.a3.prototype={
dH(a,b){return A.k(A.bT("Cannot "+b+" a fixed-length list"))},
sm(a,b){this.dH(a,"change the length of")},
j(a,b){A.aT(a).i("a3.E").a(b)
return this.dH(a,"add to")},
be(a,b){return this.dH(a,"remove from")}}
A.f7.prototype={}
A.eL.prototype={$r:"+(1)",$s:1}
A.eM.prototype={$r:"+contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width(1,2,3,4,5,6,7,8,9,10)",$s:25}
A.eN.prototype={$r:"+contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(1,2,3,4,5,6,7,8,9,10,11,12)",$s:26}
A.eO.prototype={$r:"+entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes(1,2,3,4,5,6,7,8,9,10,11,12,13)",$s:27}
A.D.prototype={$r:"+(1,2)",$s:2}
A.ch.prototype={$r:"+compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes(1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24)",$s:28}
A.dk.prototype={$r:"+calls,copiedBytes(1,2)",$s:3}
A.eP.prototype={$r:"+lastTouch,requiredFrames(1,2)",$s:5}
A.b5.prototype={$r:"+(1,2,3)",$s:6}
A.eQ.prototype={$r:"+contentKey,requestId(1,2,3)",$s:7}
A.dl.prototype={$r:"+entryKey,workerRamBytes(1,2,3)",$s:8}
A.eR.prototype={$r:"+fpHi,fpLo,writtenWords(1,2,3)",$s:11}
A.ci.prototype={$r:"+message,requestId(1,2,3)",$s:9}
A.dm.prototype={$r:"+requestId,workerRamBytes(1,2,3)",$s:10}
A.bX.prototype={$r:"+(1,2,3,4)",$s:12}
A.dn.prototype={$r:"+aliased,entryDiskBytes,fpHi,fpLo(1,2,3,4)",$s:14}
A.eS.prototype={$r:"+bytes,contentKey,options(1,2,3,4)",$s:13}
A.eT.prototype={$r:"+height,width,x,y(1,2,3,4)",$s:15}
A.dp.prototype={$r:"+originalRgb,path,property,slot(1,2,3,4)",$s:16}
A.dq.prototype={$r:"+(1,2,3,4,5)",$s:17}
A.dr.prototype={$r:"+compressedBytes,crc31,entryDiskBytes,fpHi,fpLo(1,2,3,4,5)",$s:19}
A.eU.prototype={$r:"+deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes(1,2,3,4,5)",$s:18}
A.bY.prototype={$r:"+isEmpty,maxX,maxY,minX,minY(1,2,3,4,5)",$s:20}
A.cj.prototype={$r:"+(1,2,3,4,5,6)",$s:21}
A.eV.prototype={$r:"+bytes,contentKey,options,sourceId,theme(1,2,3,4,5,6)",$s:22}
A.ck.prototype={$r:"+compressedCount,frameIndex,presented,renderMicros,requestId,vectorCount(1,2,3,4,5,6,7)",$s:23}
A.cl.prototype={$r:"+bytes,codec,fpHi,fpLo,maxX,maxY,minX,minY,words(1,2,3,4,5,6,7,8,9)",$s:24}
A.dL.prototype={
dP(a,b,c){var s=A.m(this)
return A.n3(this,s.c,s.y[1],b,c)},
gS(a){return this.gm(this)===0},
gac(a){return this.gm(this)!==0},
E(a){return A.lP(this)},
k(a,b,c){var s=A.m(this)
s.c.a(b)
s.y[1].a(c)
A.fj()},
J(a,b){A.fj()},
l(a){A.fj()},
ai(a,b){A.m(this).i("W<1,2>").a(b)
A.fj()},
gb1(){return new A.ds(this.kk(),A.m(this).i("ds<ak<1,2>>"))},
kk(){var s=this
return function(){var r=0,q=1,p=[],o,n,m,l,k
return function $async$gb1(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gao(),o=o.gG(o),n=A.m(s),m=n.y[1],n=n.i("ak<1,2>")
case 2:if(!o.u()){r=3
break}l=o.gD()
k=s.h(0,l)
r=4
return a.b=new A.ak(l,k==null?m.a(k):k,n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
aK(a,b){A.m(this).i("n(1,2)").a(b)
A.fj()},
$iW:1}
A.cx.prototype={
gm(a){return this.b.length},
gfb(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
a2(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.a2(b))return null
return this.b[this.a[b]]},
aQ(a,b){var s,r,q,p
this.$ti.i("~(1,2)").a(b)
s=this.gfb()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])},
gao(){return new A.eF(this.gfb(),this.$ti.i("eF<1>"))}}
A.eF.prototype={
gm(a){return this.a.length},
gS(a){return 0===this.a.length},
gac(a){return 0!==this.a.length},
gG(a){var s=this.a
return new A.cM(s,s.length,this.$ti.i("cM<1>"))}}
A.cM.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0},
$iT:1}
A.dM.prototype={
j(a,b){A.m(this).c.a(b)
A.pf()}}
A.S.prototype={
gm(a){return this.b},
gS(a){return this.b===0},
gac(a){return this.b!==0},
gG(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.cM(s,s.length,r.$ti.i("cM<1>"))},
aj(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.i2.prototype={
$0(){return B.d.b3(1000*this.a.now())},
$S:1}
A.en.prototype={}
A.is.prototype={
aR(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.ef.prototype={
E(a){return"Null check operator used on a null value"}}
A.fs.prototype={
E(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.fO.prototype={
E(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.i_.prototype={
E(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.dR.prototype={}
A.eY.prototype={
E(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$ibe:1}
A.c2.prototype={
E(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.os(r==null?"unknown":r)+"'"},
$icy:1,
gla(){return this},
$C:"$1",
$R:1,
$D:null}
A.ff.prototype={$C:"$0",$R:0}
A.fg.prototype={$C:"$2",$R:2}
A.fM.prototype={}
A.fJ.prototype={
E(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.os(s)+"'"}}
A.d0.prototype={
M(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.d0))return!1
return this.$_target===b.$_target&&this.a===b.a},
ga0(a){return(A.l7(this.a)^A.ei(this.$_target))>>>0},
E(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.fC(this.a)+"'")}}
A.fI.prototype={
E(a){return"RuntimeError: "+this.a}}
A.he.prototype={
E(a){return"Assertion failed: Reached dead code"}}
A.bb.prototype={
gm(a){return this.a},
gS(a){return this.a===0},
gac(a){return this.a!==0},
gao(){return new A.aj(this,A.m(this).i("aj<1>"))},
gb1(){return new A.aW(this,A.m(this).i("aW<1,2>"))},
a2(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.kC(a)},
kC(a){var s=this.d
if(s==null)return!1
return this.bY(this.f5(s,a),a)>=0},
ai(a,b){A.m(this).i("W<1,2>").a(b).aQ(0,new A.hK(this))},
h(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.kD(b)},
kD(a){var s,r,q=this.d
if(q==null)return null
s=this.f5(q,a)
r=this.bY(s,a)
if(r<0)return null
return s[r].b},
k(a,b,c){var s,r,q=this,p=A.m(q)
p.c.a(b)
p.y[1].a(c)
if(typeof b=="string"){s=q.b
q.eE(s==null?q.b=q.dl():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.eE(r==null?q.c=q.dl():r,b,c)}else q.kF(b,c)},
kF(a,b){var s,r,q,p,o=this,n=A.m(o)
n.c.a(a)
n.y[1].a(b)
s=o.d
if(s==null)s=o.d=o.dl()
r=o.cQ(a)
q=s[r]
if(q==null)s[r]=[o.dm(a,b)]
else{p=o.bY(q,a)
if(p>=0)q[p].b=b
else q.push(o.dm(a,b))}},
hC(a,b){var s,r,q=this,p=A.m(q)
p.c.a(a)
p.i("2()").a(b)
if(q.a2(a)){s=q.h(0,a)
return s==null?p.y[1].a(s):s}r=b.$0()
q.k(0,a,r)
return r},
J(a,b){var s=this
if(typeof b=="string")return s.fF(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.fF(s.c,b)
else return s.kE(b)},
kE(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.cQ(a)
r=n[s]
q=o.bY(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.fW(p)
if(r.length===0)delete n[s]
return p.b},
l(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.d1()}},
aQ(a,b){var s,r,q=this
A.m(q).i("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.b(A.aM(q))
s=s.c}},
eE(a,b,c){var s,r=A.m(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.dm(b,c)
else s.b=c},
fF(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.fW(s)
delete a[b]
return s.b},
d1(){this.r=this.r+1&1073741823},
dm(a,b){var s=this,r=A.m(s),q=new A.hO(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else{r=s.f
r.toString
q.d=r
s.f=r.c=q}++s.a
s.d1()
return q},
fW(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.d1()},
cQ(a){return J.a7(a)&1073741823},
f5(a,b){return a[this.cQ(b)]},
bY(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.p(a[r].a,b))return r
return-1},
E(a){return A.lP(this)},
dl(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ilM:1}
A.hK.prototype={
$2(a,b){var s=this.a,r=A.m(s)
s.k(0,r.c.a(a),r.y[1].a(b))},
$S(){return A.m(this.a).i("~(1,2)")}}
A.hO.prototype={}
A.aj.prototype={
gm(a){return this.a.a},
gS(a){return this.a.a===0},
gG(a){var s=this.a
return new A.e2(s,s.r,s.e,this.$ti.i("e2<1>"))},
aj(a,b){return this.a.a2(b)}}
A.e2.prototype={
gD(){return this.d},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aM(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iT:1}
A.cA.prototype={
gm(a){return this.a.a},
gS(a){return this.a.a===0},
gG(a){var s=this.a
return new A.ad(s,s.r,s.e,this.$ti.i("ad<1>"))}}
A.ad.prototype={
gD(){return this.d},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aM(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}},
$iT:1}
A.aW.prototype={
gm(a){return this.a.a},
gS(a){return this.a.a===0},
gG(a){var s=this.a
return new A.e1(s,s.r,s.e,this.$ti.i("e1<1,2>"))}}
A.e1.prototype={
gD(){var s=this.d
s.toString
return s},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aM(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.ak(s.a,s.b,r.$ti.i("ak<1,2>"))
r.c=s.c
return!0}},
$iT:1}
A.a_.prototype={
cQ(a){return A.l7(a)&1073741823},
bY(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;++r){q=a[r].a
if(q==null?b==null:q===b)return r}return-1}}
A.kY.prototype={
$1(a){return this.a(a)},
$S:41}
A.kZ.prototype={
$2(a,b){return this.a(a,b)},
$S:37}
A.l_.prototype={
$1(a){return this.a(A.E(a))},
$S:39}
A.N.prototype={
E(a){return this.fU(!1)},
fU(a){var s,r,q,p,o,n=this.iO(),m=this.bG(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
if(!(q<m.length))return A.a(m,q)
o=m[q]
l=a?l+A.n9(o):l+A.K(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
iO(){var s,r=this.$s
while($.jY.length<=r)B.a.j($.jY,null)
s=$.jY[r]
if(s==null){s=this.iz()
B.a.k($.jY,r,s)}return s},
iz(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=A.h(new Array(l),t.G)
for(s=0;s<l;++s)k[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
B.a.k(k,q,r[s])}}return A.cB(k,t.K)}}
A.cg.prototype={
bG(){return[this.a,this.b]},
M(a,b){if(b==null)return!1
return b instanceof A.cg&&this.$s===b.$s&&J.p(this.a,b.a)&&J.p(this.b,b.b)},
ga0(a){return A.cD(this.$s,this.a,this.b,B.h,B.h,B.h)}}
A.dj.prototype={
bG(){return[this.a]},
M(a,b){if(b==null)return!1
return b instanceof A.dj&&this.$s===b.$s&&J.p(this.a,b.a)},
ga0(a){return A.cD(this.$s,this.a,B.h,B.h,B.h,B.h)}}
A.bk.prototype={
bG(){return[this.a,this.b,this.c]},
M(a,b){var s=this
if(b==null)return!1
return b instanceof A.bk&&s.$s===b.$s&&J.p(s.a,b.a)&&J.p(s.b,b.b)&&J.p(s.c,b.c)},
ga0(a){var s=this
return A.cD(s.$s,s.a,s.b,s.c,B.h,B.h)}}
A.af.prototype={
bG(){return this.a},
M(a,b){if(b==null)return!1
return b instanceof A.af&&this.$s===b.$s&&A.qu(this.a,b.a)},
ga0(a){return A.cD(this.$s,A.eg(this.a),B.h,B.h,B.h,B.h)}}
A.fr.prototype={
E(a){return"RegExp/"+this.a+"/"+this.b.flags},
gj3(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.n_(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
hs(a){var s=this.b.exec(a)
if(s==null)return null
return new A.eG(s)},
jU(a,b,c){var s=b.length
if(c>s)throw A.b(A.al(c,0,s,null,null))
return new A.fQ(this,b,c)},
h1(a,b){return this.jU(0,b,0)},
iM(a,b){var s,r=this.gj3()
if(r==null)r=A.c_(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.eG(s)},
$ii0:1,
$ipM:1}
A.eG.prototype={
h(a,b){var s
A.j(b)
s=this.b
if(!(b>=0&&b<s.length))return A.a(s,b)
return s[b]},
$ifE:1}
A.fQ.prototype={
gG(a){return new A.dd(this.a,this.b,this.c)}}
A.dd.prototype={
gD(){var s=this.d
return s==null?t.lu.a(s):s},
u(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.iM(l,s)
if(p!=null){m.d=p
s=p.b
o=s.index
n=o+s[0].length
if(o===n){s=!1
if(q.b.unicode){q=m.c
o=q+1
if(o<r){if(!(q>=0&&q<r))return A.a(l,q)
q=l.charCodeAt(q)
if(q>=55296&&q<=56319){if(!(o>=0))return A.a(l,o)
s=l.charCodeAt(o)
s=s>=56320&&s<=57343}}}n=(s?n+1:n)+1}m.c=n
return!0}}m.b=m.d=null
return!1},
$iT:1}
A.iF.prototype={
a7(){var s=this.b
if(s===this)throw A.b(new A.br("Local '' has not been initialized."))
return s},
se5(a){if(this.b!==this)throw A.b(new A.br("Local '' has already been initialized."))
this.b=a}}
A.c6.prototype={
gad(a){return B.bH},
hb(a,b,c){A.cn(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
cu(a,b,c){A.cn(a,b,c)
if(c==null)c=B.c.R(a.byteLength-b,4)
return new Uint32Array(a,b,c)},
ha(a){return this.cu(a,0,null)},
h9(a,b,c){A.cn(a,b,c)
if(c==null)c=B.c.R(a.byteLength-b,4)
return new Float32Array(a,b,c)},
h8(a,b,c){A.cn(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
$iR:1,
$ic6:1}
A.d8.prototype={$id8:1}
A.eb.prototype={
gbd(a){if(((a.$flags|0)&2)!==0)return new A.ki(a.buffer)
else return a.buffer},
j_(a,b,c,d){var s=A.al(b,0,c,d,null)
throw A.b(s)},
eI(a,b,c,d){if(b>>>0!==b||b>c)this.j_(a,b,c,d)},
$ia9:1}
A.ki.prototype={
hb(a,b,c){var s=A.lU(this.a,b,c)
s.$flags=3
return s},
cu(a,b,c){var s=A.lT(this.a,b,c)
s.$flags=3
return s},
ha(a){return this.cu(0,0,null)},
h9(a,b,c){var s=A.hW(this.a,b,c)
s.$flags=3
return s},
h8(a,b,c){var s=A.pB(this.a,b,c)
s.$flags=3
return s}}
A.e4.prototype={
gad(a){return B.bI},
ew(a,b,c,d){throw A.b(A.bT("Uint64 accessor not supported by dart2js."))},
$iR:1,
$ilA:1}
A.ay.prototype={
gm(a){return a.length},
fJ(a,b,c,d,e){var s,r,q=a.length
this.eI(a,b,q,"start")
this.eI(a,c,q,"end")
if(b>c)throw A.b(A.al(b,0,c,null,null))
s=c-b
if(e<0)throw A.b(A.a2(e,null))
r=d.length
if(r-e<s)throw A.b(A.av("Not enough elements"))
if(e!==0||r!==s)d=d.subarray(e,e+s)
a.set(d,b)},
$iaV:1}
A.c7.prototype={
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
k(a,b,c){A.Q(c)
a.$flags&2&&A.d(a)
A.c0(b,a,a.length)
a[b]=c},
T(a,b,c,d,e){t.id.a(d)
a.$flags&2&&A.d(a,5)
if(t.dQ.b(d)){this.fJ(a,b,c,d,e)
return}this.eC(a,b,c,d,e)},
A(a,b,c,d){return this.T(a,b,c,d,0)},
$iw:1,
$il:1,
$ix:1}
A.aY.prototype={
k(a,b,c){A.j(c)
a.$flags&2&&A.d(a)
A.c0(b,a,a.length)
a[b]=c},
T(a,b,c,d,e){t.fm.a(d)
a.$flags&2&&A.d(a,5)
if(t.aj.b(d)){this.fJ(a,b,c,d,e)
return}this.eC(a,b,c,d,e)},
A(a,b,c,d){return this.T(a,b,c,d,0)},
$iw:1,
$il:1,
$ix:1}
A.da.prototype={
gad(a){return B.bJ},
d_(a,b,c){return new Float32Array(a.subarray(b,A.nP(b,c,a.length)))},
$iR:1,
$ida:1,
$iaN:1}
A.e7.prototype={
gad(a){return B.bK},
$iR:1,
$idV:1}
A.fy.prototype={
gad(a){return B.bL},
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
$iR:1}
A.e8.prototype={
gad(a){return B.bM},
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
$iR:1,
$ihI:1}
A.ea.prototype={
gad(a){return B.bN},
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
$iR:1,
$ilF:1}
A.ec.prototype={
gad(a){return B.bP},
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
$iR:1,
$im3:1}
A.ed.prototype={
gad(a){return B.bQ},
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
$iR:1,
$icd:1}
A.ee.prototype={
gad(a){return B.bR},
gm(a){return a.length},
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
$iR:1}
A.bK.prototype={
gad(a){return B.bS},
gm(a){return a.length},
h(a,b){A.j(b)
A.c0(b,a,a.length)
return a[b]},
$iR:1,
$ibK:1,
$ibS:1}
A.eH.prototype={}
A.eI.prototype={}
A.eJ.prototype={}
A.eK.prototype={}
A.bd.prototype={
i(a){return A.f6(v.typeUniverse,this,a)},
P(a){return A.nH(v.typeUniverse,this,a)}}
A.h0.prototype={}
A.kg.prototype={
E(a){return A.aL(this.a,null)}}
A.fZ.prototype={
E(a){return this.a}}
A.dt.prototype={$ibQ:1}
A.iz.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:13}
A.iy.prototype={
$1(a){var s,r
this.a.a=t.O.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:30}
A.iA.prototype={
$0(){this.a.$0()},
$S:6}
A.iB.prototype={
$0(){this.a.$0()},
$S:6}
A.kd.prototype={
i2(a,b){if(self.setTimeout!=null)self.setTimeout(A.dF(new A.ke(this,b),0),a)
else throw A.b(A.bT("`setTimeout()` not found."))}}
A.ke.prototype={
$0(){this.b.$0()},
$S:0}
A.fR.prototype={}
A.kq.prototype={
$1(a){return this.a.$2(0,a)},
$S:7}
A.kr.prototype={
$2(a,b){this.a.$2(1,new A.dR(a,t.l.a(b)))},
$S:27}
A.kQ.prototype={
$2(a,b){this.a(A.j(a),b)},
$S:29}
A.f1.prototype={
gD(){var s=this.b
return s==null?this.$ti.c.a(s):s},
jq(a,b){var s,r,q
a=a
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
u(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.u()){o.b=s.gD()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.jq(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.nz
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.nz
throw n
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=1
continue}throw A.b(A.av("sync*"))}return!1},
lc(a){var s,r,q=this
if(a instanceof A.ds){s=a.a()
r=q.e
if(r==null)r=q.e=[]
B.a.j(r,q.a)
q.a=s
return 2}else{q.d=J.bo(a)
return 2}},
$iT:1}
A.ds.prototype={
gG(a){return new A.f1(this.a(),this.$ti.i("f1<1>"))}}
A.b2.prototype={
E(a){return A.K(this.a)},
$iV:1,
gc6(){return this.b}}
A.fV.prototype={
hj(a){var s=this.a
if((s.a&30)!==0)throw A.b(A.av("Future already completed"))
s.d3(A.r7(a,null))}}
A.eA.prototype={}
A.bU.prototype={
kM(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.cq(s,t.iW.a(this.d),a.a,t.y,t.K)},
ky(a){var s,r=this,q=r.e,p=null,o=t.z,n=t.K,m=a.a,l=r.b.b
if(t.U.b(q))p=l.jr(l,q,m,a.b,o,n,t.l)
else p=l.cq(l,t.w.a(q),m,o,n)
try{o=r.$ti.i("2/").a(p)
return o}catch(s){if(t.do.b(A.aD(s))){if((r.c&1)!==0)throw A.b(A.a2("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.b(A.a2("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.Y.prototype={
ek(a,b,c){var s,r,q,p=this.$ti
p.P(c).i("1/(2)").a(a)
s=$.a0
if(s===B.m){if(b!=null&&!t.U.b(b)&&!t.w.b(b))throw A.b(A.fc(b,"onError",u.c))}else{r=p.c
a=s.co(s,c.i("@<0/>").P(r).i("1(2)").a(a),c.i("0/"),r)
if(b!=null)b=A.rw(b,s)}q=new A.Y(s,c.i("Y<0>"))
r=b==null?1:3
this.c8(new A.bU(q,r,a,b,p.i("@<1>").P(c).i("bU<1,2>")))
return q},
l1(a,b){return this.ek(a,null,b)},
fS(a,b,c){var s,r=this.$ti
r.P(c).i("1/(2)").a(a)
s=new A.Y($.a0,c.i("Y<0>"))
this.c8(new A.bU(s,19,a,b,r.i("@<1>").P(c).i("bU<1,2>")))
return s},
hG(a){var s,r,q
t.mY.a(a)
s=this.$ti
r=$.a0
q=new A.Y(r,s)
if(r!==B.m)a=r.cn(r,a,t.z)
this.c8(new A.bU(q,8,a,null,s.i("bU<1,1>")))
return q},
js(a){this.a=this.a&1|16
this.c=a},
c9(a){this.a=a.a&30|this.a&1
this.c=a.c},
c8(a){var s,r=this,q=r.a
if(q<=3){a.a=t.F.a(r.c)
r.c=a}else{if((q&4)!==0){s=t._.a(r.c)
if((s.a&24)===0){s.c8(a)
return}r.c9(s)}q=r.b
q.bK(q,new A.jx(r,a))}},
fw(a){var s,r,q,p,o,n,m=this,l={}
l.a=a
if(a==null)return
s=m.a
if(s<=3){r=t.F.a(m.c)
m.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){n=t._.a(m.c)
if((n.a&24)===0){n.fw(a)
return}m.c9(n)}l.a=m.cp(a)
s=m.b
s.bK(s,new A.jB(l,m))}},
bJ(){var s=t.F.a(this.c)
this.c=null
return this.cp(s)},
cp(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
eS(a){var s,r=this
r.$ti.c.a(a)
s=r.bJ()
r.a=8
r.c=a
A.cL(r,s)},
iy(a){var s=this.bJ()
this.c9(a)
A.cL(this,s)},
ca(a){var s=this.bJ()
this.js(a)
A.cL(this,s)},
ix(a,b){A.c_(a)
t.l.a(b)
this.ca(new A.b2(a,b))},
d2(a){var s=this.$ti
s.i("1/").a(a)
if(s.i("aI<1>").b(a)){this.eH(a)
return}this.ii(a)},
ii(a){var s,r=this
r.$ti.c.a(a)
r.a^=2
s=r.b
s.bK(s,new A.jz(r,a))},
eH(a){A.m5(this.$ti.i("aI<1>").a(a),this,!1)
return},
d3(a){var s
this.a^=2
s=this.b
s.bK(s,new A.jy(this,a))},
$iaI:1}
A.jx.prototype={
$0(){A.cL(this.a,this.b)},
$S:0}
A.jB.prototype={
$0(){A.cL(this.b,this.a.a)},
$S:0}
A.jA.prototype={
$0(){A.m5(this.a.a,this.b,!0)},
$S:0}
A.jz.prototype={
$0(){this.a.eS(this.b)},
$S:0}
A.jy.prototype={
$0(){this.a.ca(this.b)},
$S:0}
A.jE.prototype={
$0(){var s,r,q,p,o,n,m,l=this,k=null
try{q=l.a.a
p=q.b.b
k=p.cr(p,t.mY.a(q.d),t.z)}catch(o){s=A.aD(o)
r=A.cX(o)
if(l.c&&t.v.a(l.b.a.c).a===s){q=l.a
q.c=t.v.a(l.b.a.c)}else{q=l.a
q.c=new A.b2(s,r)}q.b=!0
return}if(k instanceof A.Y&&(k.a&24)!==0){if((k.a&16)!==0){q=l.a
q.c=t.v.a(k.c)
q.b=!0}return}if(k instanceof A.Y){n=l.b.a
m=new A.Y(n.b,n.$ti)
k.ek(new A.jF(m,n),new A.jG(m),t.H)
q=l.a
q.c=m
q.b=!1}},
$S:0}
A.jF.prototype={
$1(a){this.a.iy(this.b)},
$S:13}
A.jG.prototype={
$2(a,b){A.c_(a)
t.l.a(b)
this.a.ca(new A.b2(a,b))},
$S:32}
A.jD.prototype={
$0(){var s,r,q,p,o,n,m,l,k
try{q=this.a
p=q.a
o=p.$ti
n=o.c
m=n.a(this.b)
l=p.b.b
q.c=l.cq(l,o.i("2/(1)").a(p.d),m,o.i("2/"),n)}catch(k){s=A.aD(k)
r=A.cX(k)
q=this.a
q.c=new A.b2(s,r)
q.b=!0}},
$S:0}
A.jC.prototype={
$0(){var s,r,q,p,o,n,m=this
try{s=t.v.a(m.a.a.c)
p=m.b
if(p.a.kM(s)&&p.a.e!=null){p.c=p.a.ky(s)
p.b=!1}}catch(o){r=A.aD(o)
q=A.cX(o)
p=t.v.a(m.a.a.c)
if(p.a===r){n=m.b
n.c=p
p=n}else{p=m.b
p.c=new A.b2(r,q)}p.b=!0}},
$S:0}
A.fS.prototype={}
A.eq.prototype={
gm(a){var s={},r=new A.Y($.a0,t.hy)
s.a=0
this.hz(new A.ij(s,this),!0,new A.ik(s,r),r.giw())
return r}}
A.ij.prototype={
$1(a){this.b.$ti.c.a(a);++this.a.a},
$S(){return this.b.$ti.i("~(1)")}}
A.ik.prototype={
$0(){var s=this.b,r=s.$ti,q=r.i("1/").a(this.a.a),p=s.bJ()
r.c.a(q)
s.a=8
s.c=q
A.cL(s,p)},
$S:0}
A.eZ.prototype={
gjb(){var s,r=this
if((r.b&8)===0)return A.m(r).i("bj<1>?").a(r.a)
s=A.m(r)
return s.i("bj<1>?").a(s.i("f_<1>").a(r.a).gdJ())},
eZ(){var s,r,q=this
if((q.b&8)===0){s=q.a
if(s==null)s=q.a=new A.bj(A.m(q).i("bj<1>"))
return A.m(q).i("bj<1>").a(s)}r=A.m(q)
s=r.i("f_<1>").a(q.a).gdJ()
return r.i("bj<1>").a(s)},
gfQ(){var s=this.a
if((this.b&8)!==0)s=t.gL.a(s).gdJ()
return A.m(this).i("dg<1>").a(s)},
eG(){if((this.b&4)!==0)return new A.bO("Cannot add event after closing")
return new A.bO("Cannot add event while adding a stream")},
eY(){var s=this.c
if(s==null)s=this.c=(this.b&2)!==0?$.mz():new A.Y($.a0,t.cU)
return s},
j(a,b){var s,r=this,q=A.m(r)
q.c.a(b)
s=r.b
if(s>=4)throw A.b(r.eG())
if((s&1)!==0)r.dv(b)
else if((s&3)===0)r.eZ().j(0,new A.cH(b,q.i("cH<1>")))},
dS(){var s=this,r=s.b
if((r&4)!==0)return s.eY()
if(r>=4)throw A.b(s.eG())
r=s.b=r|4
if((r&1)!==0)s.dw()
else if((r&3)===0)s.eZ().j(0,B.V)
return s.eY()},
jB(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=this,h=A.m(i)
h.i("~(1)?").a(a)
t.jE.a(c)
if((i.b&3)!==0)throw A.b(A.av("Stream has already been listened to."))
s=h.c
r=$.a0
q=d?1:0
p=b!=null?32:0
o=t.H
s=r.co(r,t.bm.P(s).i("1(2)").a(a),o,s)
A.qg(r,b)
n=c==null?A.rM():c
m=t.O
l=new A.dg(i,s,r.cn(r,m.a(n),o),r,q|p,h.i("dg<1>"))
k=i.gjb()
if(((i.b|=1)&8)!==0){j=h.i("f_<1>").a(i.a)
j.sdJ(l)
j.kY()}else i.a=l
l.jt(k)
h=m.a(new A.k5(i))
s=l.e
l.e=s|64
h.$0()
l.e&=4294967231
l.eJ((s&4)!==0)
return l},
jh(a){var s,r,q=this,p=A.m(q)
p.i("fK<1>").a(a)
s=null
if((q.b&8)!==0)s=p.i("f_<1>").a(q.a).ld()
q.a=null
q.b=q.b&4294967286|2
r=q.r
new A.k4(q).$0()
return s},
$inh:1,
$iny:1,
$icJ:1}
A.k5.prototype={
$0(){A.ml(this.a.d)},
$S:0}
A.k4.prototype={
$0(){var s=this.a.c
if(s!=null&&(s.a&30)===0)s.d2(null)},
$S:0}
A.fT.prototype={
dv(a){var s=this.$ti
s.c.a(a)
this.gfQ().eF(new A.cH(a,s.i("cH<1>")))},
dw(){this.gfQ().eF(B.V)}}
A.de.prototype={}
A.df.prototype={
ga0(a){return(A.ei(this.a)^892482866)>>>0},
M(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.df&&b.a===this.a}}
A.dg.prototype={
fh(){return this.w.jh(this)},
fi(){var s=this.w,r=A.m(s)
r.i("fK<1>").a(this)
if((s.b&8)!==0)r.i("f_<1>").a(s.a).li()
A.ml(s.e)},
fj(){var s=this.w,r=A.m(s)
r.i("fK<1>").a(this)
if((s.b&8)!==0)r.i("f_<1>").a(s.a).kY()
A.ml(s.f)}}
A.eB.prototype={
jt(a){var s=this
A.m(s).i("bj<1>?").a(a)
if(a==null)return
s.r=a
if(a.c!=null){s.e|=128
a.cW(s)}},
fi(){},
fj(){},
fh(){return null},
eF(a){var s,r=this,q=r.r
if(q==null)q=r.r=new A.bj(A.m(r).i("bj<1>"))
q.j(0,a)
s=r.e
if((s&128)===0){s|=128
r.e=s
if(s<256)q.cW(r)}},
dv(a){var s,r=this,q=A.m(r).c
q.a(a)
s=r.e
r.e=s|64
r.d.l_(r.a,a,q)
r.e&=4294967231
r.eJ((s&4)!==0)},
dw(){var s,r=this,q=new A.iD(r),p=r.e|=8
if((p&128)!==0){s=r.r
if(s.a===1)s.a=3}if((p&64)===0)r.r=null
p=r.f=r.fh()
r.e|=16
if(p!=null&&p!==$.mz())p.hG(q)
else q.$0()},
eJ(a){var s,r,q=this,p=q.e
if((p&128)!==0&&q.r.c==null){p=q.e=p&4294967167
s=!1
if((p&4)!==0)if(p<256){s=q.r
s=s==null?null:s.c==null
s=s!==!1}if(s){p&=4294967291
q.e=p}}for(;;a=r){if((p&8)!==0){q.r=null
return}r=(p&4)!==0
if(a===r)break
q.e=p^64
if(r)q.fi()
else q.fj()
p=q.e&=4294967231}if((p&128)!==0&&p<256)q.r.cW(q)},
$ifK:1,
$icJ:1}
A.iD.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=r|74
s.d.kZ(s.c)
s.e&=4294967231},
$S:0}
A.f0.prototype={
hz(a,b,c,d){var s=this.$ti
s.i("~(1)?").a(a)
t.jE.a(c)
return this.a.jB(s.i("~(1)?").a(a),d,c,b===!0)},
kI(a){return this.hz(a,null,null,null)}}
A.cf.prototype={
sc_(a){this.a=t.lT.a(a)},
gc_(){return this.a}}
A.cH.prototype={
hB(a){this.$ti.i("cJ<1>").a(a).dv(this.b)}}
A.fW.prototype={
hB(a){a.dw()},
gc_(){return null},
sc_(a){throw A.b(A.av("No events after a done."))},
$icf:1}
A.bj.prototype={
cW(a){var s,r=this
r.$ti.i("cJ<1>").a(a)
s=r.a
if(s===1)return
if(s>=1){r.a=1
return}A.tk(new A.jV(r,a))
r.a=1},
j(a,b){var s=this,r=s.c
if(r==null)s.b=s.c=b
else{r.sc_(b)
s.c=b}}}
A.jV.prototype={
$0(){var s,r,q,p=this.a,o=p.a
p.a=0
if(o===3)return
s=p.$ti.i("cJ<1>").a(this.b)
r=p.b
q=r.gc_()
p.b=q
if(q==null)p.c=null
r.hB(s)},
$S:0}
A.h9.prototype={}
A.iw.prototype={
kZ(a){var s,r,q,p,o=this
t.O.a(a)
try{q=o.cr(o,a,t.H)
return q}catch(p){s=A.aD(p)
r=A.cX(p)
o.ck(o,s,r)}},
l_(a,b,c){var s,r,q,p,o=this
c.i("~(0)").a(a)
c.a(b)
try{q=o.cq(o,a,b,t.H,c)
return q}catch(p){s=A.aD(p)
r=A.cX(p)
o.ck(o,s,r)}},
jW(a,b){return new A.ix(this,this.cn(this,b.i("0()").a(a),b),b)},
h(a,b){var s
while(!1){s=null.glh(null).h(0,b)
return s}return null},
ck(a,b,c){var s=null
A.rx(b,t.l.a(c))
return},
cr(a,b,c){var s,r,q
c.i("0()").a(b)
r=$.a0
if(r===a)return b.$0()
s=r
$.a0=a
try{r=b.$0()
return r}finally{$.a0=s}q=null.ghI()
return null.le(q,q.gfk(),a,b)},
cq(a,b,c,d,e){var s,r,q
d.i("@<0>").P(e).i("1(2)").a(b)
e.a(c)
r=$.a0
if(r===a)return b.$1(c)
s=r
$.a0=a
try{r=b.$1(c)
return r}finally{$.a0=s}q=null.ghI()
return null.lf(q,q.gfk(),a,b,c)},
jr(a,b,c,d,e,f,g){var s,r,q
e.i("@<0>").P(f).P(g).i("1(2,3)").a(b)
f.a(c)
g.a(d)
r=$.a0
if(r===a)return b.$2(c,d)
s=r
$.a0=a
try{r=b.$2(c,d)
return r}finally{$.a0=s}q=null.ghI()
return null.lg(q,q.gfk(),a,b,c,d)},
cn(a,b,c){c.i("0()").a(b)
return b},
co(a,b,c,d){c.i("@<0>").P(d).i("1(2)").a(b)
return b},
dt(a,b,c,d,e){c.i("@<0>").P(d).P(e).i("1(2,3)").a(b)
return b},
iJ(a,b,c){return null},
bK(a,b){A.mk(a,t.O.a(b))
return}}
A.ix.prototype={
$0(){var s=this.a
return s.cr(s,this.b,this.c)},
$S(){return this.c.i("0()")}}
A.kE.prototype={
$0(){A.pi(this.a,this.b)},
$S:0}
A.bi.prototype={
gG(a){var s=this,r=new A.bW(s,s.r,A.m(s).i("bW<1>"))
r.c=s.e
return r},
gm(a){return this.a},
gS(a){return this.a===0},
gac(a){return this.a!==0},
aj(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return t.V.a(s[b])!=null}else if(typeof b=="number"&&(b&1073741823)===b){r=this.c
if(r==null)return!1
return t.V.a(r[b])!=null}else return this.iB(b)},
iB(a){var s=this.d
if(s==null)return!1
return this.cj(s[this.cb(a)],a)>=0},
ga_(a){var s=this.e
if(s==null)throw A.b(A.av("No elements"))
return A.m(this).c.a(s.a)},
ga5(a){var s=this.f
if(s==null)throw A.b(A.av("No elements"))
return A.m(this).c.a(s.a)},
j(a,b){var s,r,q=this
A.m(q).c.a(b)
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.eL(s==null?q.b=A.m8():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.eL(r==null?q.c=A.m8():r,b)}else return q.ie(b)},
ie(a){var s,r,q,p=this
A.m(p).c.a(a)
s=p.d
if(s==null)s=p.d=A.m8()
r=p.cb(a)
q=s[r]
if(q==null)s[r]=[p.d5(a)]
else{if(p.cj(q,a)>=0)return!1
q.push(p.d5(a))}return!0},
J(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.eM(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.eM(s.c,b)
else return s.jk(b)},
jk(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.cb(a)
r=n[s]
q=o.cj(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.eN(p)
return!0},
l(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.dk()}},
eL(a,b){A.m(this).c.a(b)
if(t.V.a(a[b])!=null)return!1
a[b]=this.d5(b)
return!0},
eM(a,b){var s
if(a==null)return!1
s=t.V.a(a[b])
if(s==null)return!1
this.eN(s)
delete a[b]
return!0},
dk(){this.r=this.r+1&1073741823},
d5(a){var s,r=this,q=new A.h4(A.m(r).c.a(a))
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.dk()
return q},
eN(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.dk()},
cb(a){return J.a7(a)&1073741823},
cj(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.p(a[r].a,b))return r
return-1},
$ilN:1}
A.b4.prototype={
cb(a){return A.l7(a)&1073741823},
cj(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;++r){q=a[r].a
if(q==null?b==null:q===b)return r}return-1}}
A.h4.prototype={}
A.bW.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.b(A.aM(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.i("1?").a(r.a)
s.c=r.b
return!0}},
$iT:1}
A.C.prototype={
gG(a){return new A.bF(a,this.gm(a),A.aT(a).i("bF<C.E>"))},
ab(a,b){return this.h(a,b)},
gS(a){return this.gm(a)===0},
gac(a){return!this.gS(a)},
ga_(a){if(this.gm(a)===0)throw A.b(A.ai())
return this.h(a,0)},
ga5(a){if(this.gm(a)===0)throw A.b(A.ai())
return this.h(a,this.gm(a)-1)},
gal(a){if(this.gm(a)===0)throw A.b(A.ai())
if(this.gm(a)>1)throw A.b(A.dX())
return this.h(a,0)},
aj(a,b){var s,r=this.gm(a)
for(s=0;s<r;++s){if(J.p(this.h(a,s),b))return!0
if(r!==this.gm(a))throw A.b(A.aM(a))}return!1},
aX(a,b){var s,r
A.aT(a).i("n(C.E)").a(b)
s=this.gm(a)
for(r=0;r<s;++r){if(b.$1(this.h(a,r)))return!0
if(s!==this.gm(a))throw A.b(A.aM(a))}return!1},
by(a,b,c){var s=A.aT(a)
return new A.X(a,s.P(c).i("1(C.E)").a(b),s.i("@<C.E>").P(c).i("X<1,2>"))},
aM(a,b){return A.im(a,b,null,A.aT(a).i("C.E"))},
j(a,b){var s
A.aT(a).i("C.E").a(b)
s=this.gm(a)
this.sm(a,s+1)
this.k(a,s,b)},
ij(a,b,c){var s,r=this,q=r.gm(a),p=c-b
for(s=c;s<q;++s)r.k(a,s-p,r.h(a,s))
r.sm(a,q-p)},
cv(a,b){return new A.bA(a,A.aT(a).i("@<C.E>").P(b).i("bA<1,2>"))},
aw(a,b,c,d){var s,r,q=A.aT(a)
q.i("C.E?").a(d)
s=d==null?q.i("C.E").a(d):d
A.b3(b,c,this.gm(a))
for(r=b;r<c;++r)this.k(a,r,s)},
T(a,b,c,d,e){var s,r,q,p,o
A.aT(a).i("l<C.E>").a(d)
A.b3(b,c,this.gm(a))
s=c-b
if(s===0)return
A.aO(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.lz(d,e).el(0,!1)
r=0}p=J.B(q)
if(r+s>p.gm(q))throw A.b(A.mY())
if(r<b)for(o=s-1;o>=0;--o)this.k(a,b+o,p.h(q,r+o))
else for(o=0;o<s;++o)this.k(a,b+o,p.h(q,r+o))},
A(a,b,c,d){return this.T(a,b,c,d,0)},
be(a,b){var s=this.h(a,b)
this.ij(a,b,b+1)
return s},
hP(a,b,c){A.aT(a).i("l<C.E>").a(c)
this.A(a,b,b+c.length,c)},
E(a){return A.lG(a,"[","]")}}
A.J.prototype={
dP(a,b,c){var s=A.m(this)
return A.n3(this,s.i("J.K"),s.i("J.V"),b,c)},
aQ(a,b){var s,r,q,p=A.m(this)
p.i("~(J.K,J.V)").a(b)
for(s=this.gao(),s=s.gG(s),p=p.i("J.V");s.u();){r=s.gD()
q=this.h(0,r)
b.$2(r,q==null?p.a(q):q)}},
ai(a,b){A.m(this).i("W<J.K,J.V>").a(b).aQ(0,new A.hQ(this))},
gb1(){return this.gao().by(0,new A.hR(this),A.m(this).i("ak<J.K,J.V>"))},
aK(a,b){var s,r,q,p,o,n=this,m=A.m(n)
m.i("n(J.K,J.V)").a(b)
s=A.h([],m.i("v<J.K>"))
for(r=n.gao(),r=r.gG(r),m=m.i("J.V");r.u();){q=r.gD()
p=n.h(0,q)
if(b.$2(q,p==null?m.a(p):p))B.a.j(s,q)}for(m=s.length,o=0;o<s.length;s.length===m||(0,A.aa)(s),++o)n.J(0,s[o])},
a2(a){return this.gao().aj(0,a)},
gm(a){var s=this.gao()
return s.gm(s)},
gS(a){var s=this.gao()
return s.gS(s)},
gac(a){var s=this.gao()
return s.gac(s)},
E(a){return A.lP(this)},
$iW:1}
A.hQ.prototype={
$2(a,b){var s=this.a,r=A.m(s)
s.k(0,r.i("J.K").a(a),r.i("J.V").a(b))},
$S(){return A.m(this.a).i("~(J.K,J.V)")}}
A.hR.prototype={
$1(a){var s=this.a,r=A.m(s)
r.i("J.K").a(a)
s=s.h(0,a)
if(s==null)s=r.i("J.V").a(s)
return new A.ak(a,s,r.i("ak<J.K,J.V>"))},
$S(){return A.m(this.a).i("ak<J.K,J.V>(J.K)")}}
A.hS.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.K(a)
r.a=(r.a+=s)+": "
s=A.K(b)
r.a+=s},
$S:34}
A.bM.prototype={
gS(a){return this.gm(this)===0},
gac(a){return this.gm(this)!==0},
ai(a,b){var s
A.m(this).i("l<1>").a(b)
for(s=b.gG(b);s.u();)this.j(0,s.gD())},
gal(a){var s,r=this
if(r.gm(r)>1)throw A.b(A.dX())
s=r.gG(r)
if(!s.u())throw A.b(A.ai())
return s.gD()},
E(a){return A.lG(this,"{","}")},
aM(a,b){return A.ng(this,b,A.m(this).c)},
ga_(a){var s=this.gG(this)
if(!s.u())throw A.b(A.ai())
return s.gD()},
ga5(a){var s,r=this.gG(this)
if(!r.u())throw A.b(A.ai())
do s=r.gD()
while(r.u())
return s},
ab(a,b){var s,r
A.aO(b,"index")
s=this.gG(this)
for(r=b;s.u();){if(r===0)return s.gD();--r}throw A.b(A.hH(b,b-r,this,"index"))},
$iw:1,
$il:1,
$ibL:1}
A.eW.prototype={}
A.h2.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.jc(b):s}},
gm(a){return this.b==null?this.c.a:this.bn().length},
gS(a){return this.gm(0)===0},
gac(a){return this.gm(0)>0},
gao(){if(this.b==null){var s=this.c
return new A.aj(s,A.m(s).i("aj<1>"))}return new A.h3(this)},
k(a,b,c){var s,r,q=this
A.E(b)
if(q.b==null)q.c.k(0,b,c)
else if(q.a2(b)){s=q.b
s[b]=c
r=q.a
if(r==null?s!=null:r!==s)r[b]=null}else q.fX().k(0,b,c)},
ai(a,b){t.P.a(b).aQ(0,new A.jM(this))},
a2(a){if(this.b==null)return this.c.a2(a)
if(typeof a!="string")return!1
return Object.prototype.hasOwnProperty.call(this.a,a)},
J(a,b){if(this.b!=null&&!this.a2(b))return null
return this.fX().J(0,b)},
l(a){var s,r=this
if(r.b==null)r.c.l(0)
else{if(r.c!=null)B.a.l(r.bn())
r.a=r.b=null
s=t.z
r.c=A.A(s,s)}},
aQ(a,b){var s,r,q,p,o=this
t.lc.a(b)
if(o.b==null)return o.c.aQ(0,b)
s=o.bn()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.ks(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.b(A.aM(o))}},
bn(){var s=t.mi.a(this.c)
if(s==null)s=this.c=A.h(Object.keys(this.a),t.s)
return s},
fX(){var s,r,q,p,o,n=this
if(n.b==null)return n.c
s=A.A(t.N,t.z)
r=n.bn()
for(q=0;p=r.length,q<p;++q){o=r[q]
s.k(0,o,n.h(0,o))}if(p===0)B.a.j(r,"")
else B.a.l(r)
n.a=n.b=null
return n.c=s},
jc(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.ks(this.a[a])
return this.b[a]=s}}
A.jM.prototype={
$2(a,b){this.a.k(0,A.E(a),b)},
$S:36}
A.h3.prototype={
gm(a){return this.a.gm(0)},
ab(a,b){var s=this.a
if(s.b==null)s=s.gao().ab(0,b)
else{s=s.bn()
if(!(b>=0&&b<s.length))return A.a(s,b)
s=s[b]}return s},
gG(a){var s=this.a
if(s.b==null){s=s.gao()
s=s.gG(s)}else{s=s.bn()
s=new J.cv(s,s.length,A.Z(s).i("cv<1>"))}return s},
aj(a,b){return this.a.a2(b)}}
A.kk.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:15}
A.kj.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:15}
A.fh.prototype={}
A.fk.prototype={}
A.ft.prototype={
bR(a,b){var s=A.rr(a,this.gkb().a)
return s},
gkb(){return B.av}}
A.hL.prototype={}
A.iv.prototype={
k0(a){var s,r,q,p,o=a.length,n=A.b3(0,null,o)
if(n===0)return new Uint8Array(0)
s=n*3
r=new Uint8Array(s)
q=new A.kl(r)
if(q.iP(a,0,n)!==n){p=n-1
if(!(p>=0&&p<o))return A.a(a,p)
q.dL()}return new Uint8Array(r.subarray(0,A.nP(0,q.b,s)))}}
A.kl.prototype={
dL(){var s,r=this,q=r.c,p=r.b,o=r.b=p+1
q.$flags&2&&A.d(q)
s=q.length
if(!(p<s))return A.a(q,p)
q[p]=239
p=r.b=o+1
if(!(o<s))return A.a(q,o)
q[o]=191
r.b=p+1
if(!(p<s))return A.a(q,p)
q[p]=189},
jS(a,b){var s,r,q,p,o,n=this
if((b&64512)===56320){s=65536+((a&1023)<<10)|b&1023
r=n.c
q=n.b
p=n.b=q+1
r.$flags&2&&A.d(r)
o=r.length
if(!(q<o))return A.a(r,q)
r[q]=s>>>18|240
q=n.b=p+1
if(!(p<o))return A.a(r,p)
r[p]=s>>>12&63|128
p=n.b=q+1
if(!(q<o))return A.a(r,q)
r[q]=s>>>6&63|128
n.b=p+1
if(!(p<o))return A.a(r,p)
r[p]=s&63|128
return!0}else{n.dL()
return!1}},
iP(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(b!==c){s=c-1
if(!(s>=0&&s<a.length))return A.a(a,s)
s=(a.charCodeAt(s)&64512)===55296}else s=!1
if(s)--c
for(s=k.c,r=s.$flags|0,q=s.length,p=a.length,o=b;o<c;++o){if(!(o<p))return A.a(a,o)
n=a.charCodeAt(o)
if(n<=127){m=k.b
if(m>=q)break
k.b=m+1
r&2&&A.d(s)
s[m]=n}else{m=n&64512
if(m===55296){if(k.b+4>q)break
m=o+1
if(!(m<p))return A.a(a,m)
if(k.jS(n,a.charCodeAt(m)))o=m}else if(m===56320){if(k.b+3>q)break
k.dL()}else if(n<=2047){m=k.b
l=m+1
if(l>=q)break
k.b=l
r&2&&A.d(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>6|192
k.b=l+1
s[l]=n&63|128}else{m=k.b
if(m+2>=q)break
l=k.b=m+1
r&2&&A.d(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>12|224
m=k.b=l+1
if(!(l<q))return A.a(s,l)
s[l]=n>>>6&63|128
k.b=m+1
if(!(m<q))return A.a(s,m)
s[m]=n&63|128}}}return o}}
A.hf.prototype={
eT(a,b,c,d){var s,r,q,p,o,n,m,l=this
t.L.a(a)
s=A.b3(b,c,a.length)
if(b===s)return""
if(a instanceof Uint8Array){r=a
q=r
p=0}else{q=A.qH(a,b,s)
s-=b
p=b
b=0}if(s-b>=15){o=l.a
n=A.qG(o,q,b,s)
if(n!=null){if(!o)return n
if(n.indexOf("\ufffd")<0)return n}}n=l.d8(q,b,s,!0)
o=l.b
if((o&1)!==0){m=A.qI(o)
l.b=0
throw A.b(A.r(m,a,p+l.c))}return n},
d8(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.c.R(b+c,2)
r=q.d8(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.d8(a,s,c,d)}return q.k8(a,b,c,d)},
k8(a,b,a0,a1){var s,r,q,p,o,n,m,l,k=this,j="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE",i=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA",h=65533,g=k.b,f=k.c,e=new A.bP(""),d=b+1,c=a.length
if(!(b>=0&&b<c))return A.a(a,b)
s=a[b]
A:for(r=k.a;;){for(;;d=o){if(!(s>=0&&s<256))return A.a(j,s)
q=j.charCodeAt(s)&31
f=g<=32?s&61694>>>q:(s&63|f<<6)>>>0
p=g+q
if(!(p>=0&&p<144))return A.a(i,p)
g=i.charCodeAt(p)
if(g===0){p=A.ej(f)
e.a+=p
if(d===a0)break A
break}else if((g&1)!==0){if(r)switch(g){case 69:case 67:p=A.ej(h)
e.a+=p
break
case 65:p=A.ej(h)
e.a+=p;--d
break
default:p=A.ej(h)
e.a=(e.a+=p)+p
break}else{k.b=g
k.c=d-1
return""}g=0}if(d===a0)break A
o=d+1
if(!(d>=0&&d<c))return A.a(a,d)
s=a[d]}o=d+1
if(!(d>=0&&d<c))return A.a(a,d)
s=a[d]
if(s<128){for(;;){if(!(o<a0)){n=a0
break}m=o+1
if(!(o>=0&&o<c))return A.a(a,o)
s=a[o]
if(s>=128){n=m-1
o=m
break}o=m}if(n-d<20)for(l=d;l<n;++l){if(!(l<c))return A.a(a,l)
p=A.ej(a[l])
e.a+=p}else{p=A.cb(a,d,n)
e.a+=p}if(n===a0)break A
d=o}else d=o}if(a1&&g>32)if(r){c=A.ej(h)
e.a+=c}else{k.b=77
k.c=a0
return""}k.b=g
k.c=f
c=e.a
return c.charCodeAt(0)==0?c:c}}
A.fY.prototype={
E(a){return this.bo()},
$id2:1}
A.V.prototype={
gc6(){return A.pH(this)}}
A.dJ.prototype={
E(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.hD(s)
return"Assertion failed"}}
A.bQ.prototype={}
A.ba.prototype={
gdc(){return"Invalid argument"+(!this.a?"(s)":"")},
gda(){return""},
E(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.K(p),n=s.gdc()+q+o
if(!s.a)return n
return n+s.gda()+": "+A.hD(s.gec())},
gec(){return this.b}}
A.el.prototype={
gec(){return A.nO(this.b)},
gdc(){return"RangeError"},
gda(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.K(q):""
else if(q==null)s=": Not greater than or equal to "+A.K(r)
else if(q>r)s=": Not in inclusive range "+A.K(r)+".."+A.K(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.K(r)
return s}}
A.fn.prototype={
gec(){return A.j(this.b)},
gdc(){return"RangeError"},
gda(){if(A.j(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gm(a){return this.f}}
A.eu.prototype={
E(a){return"Unsupported operation: "+this.a}}
A.fN.prototype={
E(a){return"UnimplementedError: "+this.a}}
A.bO.prototype={
E(a){return"Bad state: "+this.a}}
A.fi.prototype={
E(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.hD(s)+"."}}
A.fA.prototype={
E(a){return"Out of Memory"},
gc6(){return null},
$iV:1}
A.ep.prototype={
E(a){return"Stack Overflow"},
gc6(){return null},
$iV:1}
A.j2.prototype={
E(a){return"Exception: "+this.a}}
A.bq.prototype={
E(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
if(typeof e=="string"){if(f!=null)s=f<0||f>e.length
else s=!1
if(s)f=null
if(f==null){if(e.length>78)e=B.u.d0(e,0,75)+"..."
return g+"\n"+e}for(r=e.length,q=1,p=0,o=!1,n=0;n<f;++n){if(!(n<r))return A.a(e,n)
m=e.charCodeAt(n)
if(m===10){if(p!==n||!o)++q
p=n+1
o=!1}else if(m===13){++q
p=n+1
o=!0}}g=q>1?g+(" (at line "+q+", character "+(f-p+1)+")\n"):g+(" (at character "+(f+1)+")\n")
for(n=f;n<r;++n){if(!(n>=0))return A.a(e,n)
m=e.charCodeAt(n)
if(m===10||m===13){r=n
break}}l=""
if(r-p>78){k="..."
if(f-p<75){j=p+75
i=p}else{if(r-f<75){i=r-75
j=r
k=""}else{i=f-36
j=f+36}l="..."}}else{j=r
i=p
k=""}return g+l+B.u.d0(e,i,j)+k+"\n"+B.u.aS(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.K(f)+")"):g}}
A.l.prototype={
cv(a,b){return A.fe(this,A.m(this).i("l.E"),b)},
by(a,b,c){var s=A.m(this)
return A.pA(this,s.P(c).i("1(l.E)").a(b),s.i("l.E"),c)},
aj(a,b){var s
for(s=this.gG(this);s.u();)if(J.p(s.gD(),b))return!0
return!1},
aX(a,b){var s
A.m(this).i("n(l.E)").a(b)
for(s=this.gG(this);s.u();)if(b.$1(s.gD()))return!0
return!1},
el(a,b){var s=A.m(this).i("l.E")
if(b)s=A.a4(this,s)
else{s=A.a4(this,s)
s.$flags=1
s=s}return s},
gm(a){var s,r=this.gG(this)
for(s=0;r.u();)++s
return s},
gS(a){return!this.gG(this).u()},
gac(a){return!this.gS(this)},
aM(a,b){return A.ng(this,b,A.m(this).i("l.E"))},
ga_(a){var s=this.gG(this)
if(!s.u())throw A.b(A.ai())
return s.gD()},
ga5(a){var s,r=this.gG(this)
if(!r.u())throw A.b(A.ai())
do s=r.gD()
while(r.u())
return s},
gal(a){var s,r=this.gG(this)
if(!r.u())throw A.b(A.ai())
s=r.gD()
if(r.u())throw A.b(A.dX())
return s},
ab(a,b){var s,r
A.aO(b,"index")
s=this.gG(this)
for(r=b;s.u();){if(r===0)return s.gD();--r}throw A.b(A.hH(b,b-r,this,"index"))},
E(a){return A.pm(this,"(",")")}}
A.ak.prototype={
E(a){return"MapEntry("+A.K(this.a)+": "+A.K(this.b)+")"}}
A.az.prototype={
ga0(a){return A.f.prototype.ga0.call(this,0)},
E(a){return"null"}}
A.f.prototype={$if:1,
M(a,b){return this===b},
ga0(a){return A.ei(this)},
E(a){return"Instance of '"+A.fC(this)+"'"},
gad(a){return A.kX(this)},
toString(){return this.E(this)}}
A.hc.prototype={
E(a){return""},
$ibe:1}
A.ii.prototype={
gbS(){var s,r=this.b
if(r==null)r=$.lV.$0()
s=r-this.a
if($.mC()===1e6)return s
return s*1000}}
A.bP.prototype={
gm(a){return this.a.length},
E(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.fm.prototype={
h(a,b){var s=!0
if(typeof b!="number")s=typeof b=="string"
if(s)A.mU(b)
return this.a.get(b)},
E(a){return"Expando:"+this.b}}
A.hZ.prototype={
E(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.l8.prototype={
$1(a){var s=this.a,r=s.$ti
a=r.i("1/?").a(this.b.i("0/?").a(a))
s=s.a
if((s.a&30)!==0)A.k(A.av("Future already completed"))
s.d2(r.i("1/").a(a))
return null},
$S:7}
A.l9.prototype={
$1(a){if(a==null)return this.a.hj(new A.hZ(a===undefined))
return this.a.hj(a)},
$S:7}
A.fl.prototype={}
A.cO.prototype={
bo(){return"_RamCodec."+this.b}}
A.jX.prototype={
gaH(){return this.a===B.j?0:this.f-this.d+1},
gaG(){return this.a===B.j?0:this.r-this.e+1},
ghd(a){return this.a===B.C?0:this.b.length<<2>>>0}}
A.ek.prototype={
kO(a){var s,r,q,p=this.a.c,o=a.a.c
if(p===o)return!0
s=p.a
if(s!==o.a||p.d!==o.d||p.e!==o.e||p.f!==o.f||p.r!==o.r)return!1
if(s===B.j)return!0
s=p.b
r=s.length
q=o.b
if(r!==q.length)return!1
return A.op(s,0,q,0,r)}}
A.cP.prototype={}
A.h7.prototype={
gbu(){var s=this,r=s.b,q=r>0&&s.e>0,p=s.f
return q?B.c.a3(p*r,s.e):p},
bh(a){var s,r=this.c
if(r!=null){if(a>=0&&a<r.length){if(!(a>=0&&a<r.length))return A.a(r,a)
s=r[a]}else s=null
return s}return this.d.h(0,a)},
ev(a,b){var s,r,q,p,o=this,n=o.c
if(n!=null){if(a>=0&&a<n.length){B.a.k(n,a,b)
if(a<o.z)o.z=a
return}s=A.A(t.S,t.nS)
for(r=n.length,q=0;q<r;++q){p=n[q]
if(p!=null)s.k(0,q,p)}s.k(0,a,b)
o.c=null
o.d=s
return}o.d.k(0,a,b)},
c0(){var s,r,q,p,o=this,n=o.c
if(n!=null){for(s=o.z,r=n.length;s<r;++s){if(!(s>=0))return A.a(n,s)
q=n[s]
if(q!=null){o.z=s
return q}}o.z=r
return null}p=o.d
return p.a===0?null:new A.cA(p,A.m(p).i("cA<2>")).ga_(0)}}
A.hy.prototype={
ki(){var s=this,r=s.ay
if(r<=0)return;--r
s.ay=r
if(r>0)return
for(r=s.fx,r=new A.ad(r,r.r,r.e,A.m(r).i("ad<2>"));r.u();)s.f2(r.d)},
ht(a,b){var s,r,q
if(b<=0)return!1
s=this.y.h(0,a)
if(s!=null&&s.e>=b)return!0
r=this.fx.h(0,a)
if(r!=null)if(!(r.w&&b===1&&r.y>=1))q=r.x&&r.f===b&&r.y>=b
else q=!0
else q=!1
return q},
hQ(a){var s=a==null||a.length===0?null:a
if(s==this.a)return
this.dT()
this.a=s},
iH(a){var s=this.id,r=s.length
if(r>=a)return s
while(r<a)r*=2
this.ok=0
return this.id=new Uint8Array(r)},
ji(a){var s=this,r=s.id
if(r.length<=524288){s.ok=0
return}if(a<=65536){if(++s.ok>=16){s.id=new Uint8Array(65536)
s.ok=0}}else s.ok=0},
iI(a){var s,r=this.k1,q=r.length
if(q>=a)return r
s=Math.max(16384,q)
while(s<a)s*=2
return this.k1=new Uint32Array(s)},
d9(a){var s,r=this.k3,q=r.length
if(q>=a)return r
s=Math.max(16384,q)
while(s<a)s*=2
return this.k3=new Uint32Array(s)},
ex(){var s=this
s.ok=0
if(s.id.length>65536)s.id=new Uint8Array(65536)
if(s.k1.length>16384)s.k1=new Uint32Array(0)
if(s.k3.length>16384)s.k3=new Uint32Array(0)},
kP(a,b){var s=this.y.h(0,a),r=s==null?null:s.bh(b)
if(r==null)return null
if(this.w&&r.d===0&&r.e===0)return null
return new A.ek(r)},
k9(a,b,c,d,e,f,g){var s,r,q=this,p=a.a
q.bH(p)
s=p.c
if(q.d7(s,b,c,d,e,f,g)){r=q.w
q.ch=r?p.d:0
q.CW=r?p.e:0
q.cy=s.a===B.j
q.db=s.d
q.dx=s.e
q.dy=s.f
q.fr=s.r
return!0}q.aF(p)
return!1},
d7(a,b,c,d,e,f,g){var s,r,q,p,o=a.a
if(o===B.j)return!0
s=a.gaH()
r=a.gaG()
if(o===B.R){o=e===0&&d===s
q=a.b
p=c+f*d
if(o)B.k.A(b,p,p+q.length,q)
else A.ms(q,0,s,b,p+e,d,0,0,s,r)
return!0}o=a.b
return A.pQ(o,o.length,b,c,d,e,f,s,r,g)},
iE(a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a1.a
if(a0[0]){s=a.w?A.cE(null,0,0,a5,a2,0,0,0,0):B.a6
a0=$.mx()
return new A.cl([$.hs(),B.j,s.a,s.b,0,0,0,0,a0])}r=a0[3]
q=a0[4]
p=a0[1]-r+1
o=a0[2]-q+1
n=p*o
if(a.b<=0){if(a.w){m=A.cE(a4,a3,a5,a5,a2,r,q,p,o)
l=m.a
k=m.b}else{l=0
k=0}j=$.mx()
i=$.hs()
h=a0[3]
g=a0[4]
return new A.cl([i,B.j,l,k,a0[1],a0[2],h,g,j])}f=a.iI(n)
e=A.pS(a4,a3,a5,a5,a2,r,q,p,o,f,n,a.w)
d=e.c
l=e.a
k=e.b
if(d>0&&d<n){c=new Uint32Array(d)
B.k.A(c,0,d,f)
j=$.hs()
i=a0[3]
h=a0[4]
return new A.cl([j,B.bV,l,k,a0[1],a0[2],i,h,c])}b=new Uint32Array(n)
A.ms(a4,a3,a5,b,0,p,r,q,p,o)
j=$.hs()
i=a0[3]
h=a0[4]
return new A.cl([j,B.R,l,k,a0[1],a0[2],i,h,b])},
eq(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m,l,k,j,i=this
i.CW=i.ch=0
i.cy=!1
i.fr=i.dy=i.dx=i.db=0
s=h*e
if(d<0||d>=g||a<0||a+s>b.length)return!1
r=i.y.h(0,c)
q=r==null?null:r.bh(d)
if(q!=null){i.bH(q)
p=q.c
o=p.a===B.j
n=o||p.gaH()<h||p.gaG()<e
if(n)A.fH(b,a,s)
m=p.d
l=p.e
if(i.d7(p,b,a,h,m,l,n)){if(i.w){k=q.d
if(k===0&&q.e===0){if(o)j=A.cE(null,0,0,h,e,0,0,0,0)
else{p.gaH()
p.gaG()
j=A.cE(b,a,h,h,e,m,l,p.gaH(),p.gaG())}k=q.d=j.a
q.e=j.b}i.ch=k
i.CW=q.e}i.cy=o
i.db=m
i.dx=l
i.dy=p.f
i.fr=p.r
return!0}i.aF(q)}return!1},
ep(a,b,c,d,e,f,g){return this.eq(0,a,b,c,d,e,f,g)},
hF(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j=this,i=g*d,h=i<<2>>>0
if(c<0||c>=f||a.length<h){j.CW=j.ch=0
return!1}s=a.byteOffset
if((s&3)===0)return j.ep(J.mL(B.o.gbd(a),a.byteOffset,i),b,c,d,e,f,g)
r=j.y.h(0,b)
q=r==null?null:r.bh(c)
if(q!=null&&q.c.a!==B.C){j.bH(q)
p=q.c
s=p.a
o=s===B.j
n=o||p.gaH()<g||p.gaG()<d
m=!0
if(o)A.fG(a,0,h)
else if(s===B.R)A.pT(p.b,a,0,g,p.d,p.e,p.gaH(),p.gaG(),n,h)
else{s=p.b
m=A.pR(s,s.length,a,0,g,p.d,p.e,p.gaH(),p.gaG(),n,n,h)}if(m){if(j.w){s=q.d
if(s===0&&q.e===0){l=j.d9(i)
A.p6(a,i,l)
k=o?A.cE(null,0,0,g,d,0,0,0,0):A.cE(l,0,g,g,d,p.d,p.e,p.gaH(),p.gaG())
s=q.d=k.a
q.e=k.b}j.ch=s
j.CW=q.e}j.cy=o
j.db=p.d
j.dx=p.e
j.dy=p.f
j.fr=p.r
return!0}j.aF(q)}l=j.d9(i)
m=j.ep(l,b,c,d,e,f,g)
if(m)A.p7(l,i,a)
return m},
cZ(a,b,c,d,e,f,g,h,i,a0){var s,r,q,p,o,n,m,l,k,j=this
if(c<0||c>=i||g<0||g+a0*d>h.length)return new A.dr([0,0,0,0,0])
s=a==null?A.oj(h,a0,d,g):a
r=j.iE(s,d,g,h,a0).a
q=r[2]
j.ch=q
p=r[3]
j.CW=p
o=s.a
j.cy=o[0]
j.db=o[3]
j.dx=o[4]
j.dy=o[1]
j.fr=o[2]
if(j.b>0){o=r[1]
n=r[8]
m=r[0]
l=r[6]
k=r[7]
j.jf(m,o,b,q,p,c,r[4],r[5],l,k,i,n)}q=r[1]===B.C?0:r[8].length<<2>>>0
return new A.dr([q,0,0,r[2],r[3]])},
hU(a,b,c,d,e,f,g,h){return this.cZ(null,a,b,c,d,e,0,f,g,h)},
kc(a){var s,r=this.fx.J(0,a)
if(r!=null)try{r.c.dS()}catch(s){}return!1},
ct(a,b,c,d,e,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=a1*c
if(b<0||e<0||b>=a0||e>=a0)return new A.dn([!1,0,0,0])
s=g.y.h(0,a)
r=s==null?null:s.bh(b)
q=r!=null
p=0
o=0
if(q){g.bH(r)
if(g.w){if(r.d===0&&r.e===0){n=r.c
if(n.a===B.j){m=A.cE(null,0,0,a1,c,0,0,0,0)
r.d=m.a
r.e=m.b}else{l=g.d9(f)
k=n.gaH()<a1||n.gaG()<c
if(k)A.fH(l,0,f)
j=n.d
i=n.e
if(g.d7(n,l,0,a1,j,i,k)){n.gaH()
n.gaG()
h=A.cE(l,0,a1,a1,c,j,i,n.gaH(),n.gaG())
r.d=h.a
r.e=h.b}}}p=r.d
o=r.e}g.jd(a,e,r,a0)
j=r.c
g.cy=j.a===B.j
g.db=j.d
g.dx=j.e
g.dy=j.f
g.fr=j.r}if(q){g.ch=p
g.CW=o}return new A.dn([q,0,p,o])},
kl(a){var s,r,q,p,o=this
o.z.J(0,a)
s=o.y.J(0,a)
if(s==null)return
r=s.c
if(r!=null)r=new A.ex(r,t.o_)
else{r=s.d
r.toString
r=new A.cA(r,A.m(r).i("cA<2>"))}r=r.gG(r)
while(r.u()){q=r.gD()
o.dj(q)
q=q.c
if(--q.w===0){p=o.at
o.at=p-(q.a===B.C?0:q.b.length<<2>>>0)}}},
dT(){var s,r,q,p
for(r=this.fx,q=new A.ad(r,r.r,r.e,A.m(r).i("ad<2>"));q.u();){s=q.d
this.f2(s)
try{s.c.dS()}catch(p){}}r.l(0)},
hg(){var s=this
s.y.l(0)
s.z.l(0)
s.as=s.Q=null
s.at=0
s.ex()},
di(a){var s=a.r=this.as
a.w=null
if(s!=null)s.w=a
else this.Q=a
this.as=a},
dj(a){var s=a.r,r=a.w
if(s!=null)s.w=r
else this.Q=r
if(r!=null)r.r=s
else this.as=s
a.w=a.r=null},
bH(a){var s,r=this,q=++r.ax
a.f=q
s=r.y.h(0,a.a)
if(s!=null){s.x=q;++s.y}if(r.as===a)return
r.dj(a)
r.di(a)},
jd(a,b,c,d){var s,r,q,p=this,o=c.c,n=p.b
if(n<=0||o.ghd(0)>n)return
n=p.y
s=n.h(0,a)
if(s==null){s=A.m9(a,d)
n.k(0,a,s)}else if(d>0)s.b=d
r=s.bh(b)
if(r!=null){if(r.c===o){p.bH(r)
return}p.aF(r)
s=n.h(0,a)
if(s==null){s=A.m9(a,d)
n.k(0,a,s)}}++o.w
q=new A.cP(a,b,o,c.d,c.e,++p.ax)
s.ev(b,q);++s.e
s.x=q.f
p.di(q)
p.dI(s)},
jf(a,b,c,d,e,a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=b===B.C?0:a6.length<<2>>>0,f=h.b
if(f<=0||g>f)return
f=h.y
s=f.h(0,c)
if(s!=null){if(a5>0)s.b=a5
r=s.bh(a0)
if(r!=null){h.aF(r)
s=f.h(0,c)}}q=s==null
p=q?null:s.e
if(p==null)p=0
o=q?null:s.f
if(o==null)o=0
n=q?null:s.b
if(n==null)n=a5
q=p+1
m=o+g
l=h.h_(n,q,m)
k=++h.ax
if(n>0)m=B.c.a3(m*n,q)
q=h.z
if(l){q.j(0,c)
h.iL(g)
if(h.at+g>h.b)return}else{q.J(0,c)
if(!h.fd(g,m,c))return}s=f.h(0,c)
if(s==null){s=A.m9(c,a5)
f.k(0,c,s)}if(a5>0)s.b=a5
j=new A.jX(b,a6,a,a3,a4,a1,a2)
j.w=1
i=new A.cP(c,a0,j,d,e,k)
s.x=k
s.ev(a0,i);++s.e
s.f+=g
h.at+=g
h.di(i)
h.dI(s)},
h_(a,b,c){var s,r
if(a>0&&b>=1&&b<a){s=B.c.a3(c*a,b)
r=this.b
return s>(b===1?B.c.R(r*5,4):r)}return!1},
dI(a){var s=this.z,r=a.a
if(this.h_(a.b,a.e,a.f))s.j(0,r)
else s.J(0,r)},
iL(a){var s,r,q,p,o,n=this,m=n.z,l=A.m(m),k=l.i("bW<1>"),j=n.y
l=l.c
for(;;){if(!(n.at+a>n.b&&m.a!==0))break
A:{r=new A.bW(m,m.r,k)
r.c=m.e
for(;;){if(!r.u()){s=null
break}q=r.d
p=j.h(0,q==null?l.a(q):q)
if(p!=null&&p.e>0){s=p
break}}if(s==null){m.l(0)
break}o=s.c0()
if(o==null){m.J(0,s.a)
break A}n.aF(o)}}},
fd(a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=null
for(s=a6.y,r=A.m(s).i("ad<2>"),q=a6.z,p=A.m(q),o=p.i("bW<1>"),p=p.c,n=a9>0,m=a9*10;a6.at+a8>a6.b;){l=!1
if(q.a!==0){for(k=new A.bW(q,q.r,o),k.c=q.e,j=a7;k.u();){i=k.d
if(i==null)i=p.a(i)
h=s.h(0,i)
if(h==null||h.e===0)continue
if(i!==b0){j=h
break}if(j==null)j=h}if(j!=null){g=j.c0()
l=g!=null
if(l)a6.aF(g)
else q.J(0,j.a)}}if(l)continue
f=Math.max(16,s.a*12)
for(k=new A.ad(s,s.r,s.e,r),e=a7,d=e;k.u();){c=k.d
i=c.e
if(i<=0||c.a===b0)continue
b=a6.ax
a=c.x
if(b-a>f){if(d==null||a<d.x)d=c
continue}b=c.b
if(!(b>0&&i>=b)){i=!0
if(e!=null)if(c.gbu()<=e.gbu())if(c.gbu()===e.gbu()){i=c.a
b=e.a
if(i===b)i=0
else i=i<b?-1:1
i=i>0}else i=!1
if(i)e=c}}if(d!=null){g=d.c0()
if(g!=null){a6.aF(g)
continue}}if(e!=null){a0=!1
if(b0!=null)if(n){if(a9<=e.gbu())if(a9===e.gbu()){k=e.a
if(b0===k)k=0
else k=b0<k?-1:1
k=k>0}else k=a0
else k=!0
a0=k}if(a0)return!1
g=e.c0()
if(g!=null){a6.aF(g)
continue}}for(k=new A.ad(s,s.r,s.e,r),a1=a7,a2=!1,a3=!0;k.u();){a4=k.d
i=a4.e
if(i<=0||a4.a===b0)continue
b=a4.b
if(b>0&&i>=b&&a6.ax-a4.x<=f){if(a1==null||a4.f>a1.f)a1=a4}else a3=!1
a2=!0}if(b0!=null&&a2&&a3&&a1!=null){if(n&&m<a1.f*9){g=a1.c0()
if(g!=null){a6.aF(g)
continue}}return!1}a5=a6.Q
if(a5==null)break
a6.aF(a5)}return a6.at+a8<=a6.b},
j2(a){return this.fd(a,0,null)},
aF(a){var s,r,q,p,o,n,m,l=this
l.dj(a)
s=l.y
r=a.a
q=s.h(0,r)
p=q!=null
if(p){o=a.b
n=q.c
if(n!=null){if(o>=0&&o<n.length)B.a.k(n,o,null)}else q.d.J(0,o);--q.e}o=a.c
if(--o.w===0){m=o.ghd(0)
l.at-=m
if(p){o=q.f
q.f=o>m?o-m:0}}if(p)if(q.e<=0){s.J(0,r)
l.z.J(0,r)}else l.dI(q)},
f2(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=a.ax
if(c<0&&!a.ch){a.CW=!1
return}try{if(c>=0){s=c
r=a.ay
q=r-s+1
if(q===1){p=A.lB(d.go,0,null)
c=a.Q
g=s
if(!(g>=0&&g<c.length))return A.a(c,g)
B.a4.ew(p,0,c[g],B.S)}else{o=q*16
n=d.iH(o)
m=A.lB(n,0,o)
for(l=0,c=a.Q,g=c.length;l<q;++l){k=s+l
j=l*16
f=k
if(!(f>=0&&f<g))return A.a(c,f)
B.a4.ew(m,j,c[f],B.S)}a.c.l8(36+s*16,n,0,o)
d.ji(o)}}if(a.ch){c=a.w?2:0
i=c|(a.x?1:0)
c=d.fy
h=A.lB(c,0,null)
g=h
g.$flags&2&&A.d(g,11)
g.setUint32(0,i,!0)
g=h
f=a.y
g.$flags&2&&A.d(g,11)
g.setUint32(4,f,!0)
a.c.l8(20,c,0,8)}}catch(e){++d.p1}finally{a.ay=a.ax=-1
a.CW=a.ch=!1}},
skN(a){this.d=A.j(a)},
sk_(a){this.w=A.aB(a)}}
A.hP.prototype={}
A.ic.prototype={
$0(){var s,r=this.a.a+1,q=this.b,p=this.c,o=p.length
for(;;){if(r<q){if(!(r>=0&&r<o))return A.a(p,r)
s=p[r]===0}else s=!1
if(!s)break;++r}return r},
$S:1}
A.id.prototype={
$0(){var s,r=this,q=r.a.a+3,p=r.b,o=r.c,n=o.length,m=r.d
for(;;){if(q<p){if(!(q>=0&&q<n))return A.a(o,q)
s=o[q]===m}else s=!1
if(!s)break;++q}return q},
$S:1}
A.kv.prototype={
$8(a,b,c,d,e,f,g,h){this.a.a4(g,h,a,b,c,d,e,f,this.b)},
$S:16}
A.d7.prototype={
jp(a,b){var s,r=this,q=a.b
if(q.gbA()||r.x.b.gbA()){s=r.c
if(!(s instanceof A.h6))throw A.b(A.av("Compile with FastLottieOptions(indexProperties: true) before binding properties"))
return A.fx(s.h7(a,b),r.w,r.a,b,s,r.d)}q=A.nR(b,q)
return A.fx(new A.cK(a,q,null,new A.a_(t.g)).bE(r.e),r.w,r.a,b,r.c,r.d)},
gbF(){return this.e}}
A.i4.prototype={
iA(a){return},
eU(a){if(this.k1!=null)B.a.j(this.go,a)
else a.a.V()},
eV(){var s,r=this.go
if(r.length===0)return
for(s=0;s<r.length;++s)r[s].a.V()
B.a.l(r)},
br(){var s=this
s.ay=0/0
s.ax=s.at=null
s.cy=s.cx=s.CW=0},
aO(){if(!this.r)return
return},
iQ(){if(!this.r)return
this.r=!1
this.y=null
return},
fT(a,b,c,d,e,f,g,h,i,j,k,l,m){return!1},
jD(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){return!1},
jE(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){return!1},
jG(a,b,c,d,e,f,g){return!1},
jH(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q){return!1},
jF(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0){return!1},
fH(a,b,c,d,e,f,g,h,i,j,k){var s=this,r=s.db,q=r.J(0,a)
if(q==null)return null
if(q.b===b&&q.c===c&&q.d===d&&q.e===e&&q.f===f&&q.r===g&&q.w===h&&q.x===i&&q.y===j&&q.z===k){r.k(0,a,q)
return q.Q}s.id=s.id-q.as
s.eU(q.Q)
return null},
du(a,b,c,d,e,f,g,h,i,j,k,a0){var s,r,q,p,o,n,m=this,l=96+a0.b*8
if(l>131072)return
s=m.db
r=s.$ti.i("aj<1>")
q=m.go
for(;;){if(!(m.id+l>1048576||s.a>=256))break
p=new A.aj(s,r).gG(0)
if(!p.u())A.k(A.ai())
o=s.J(0,p.gD())
m.id=m.id-o.as
n=o.Q
if(m.k1!=null)B.a.j(q,n)
else n.a.V()}r=m.k1
r.toString
s.k(0,a,new A.cG(r,b,c,d,e,f,g,h,i,j,k,a0.k5(),l))
m.id+=l},
jA(a,b){var s,r=this,q=r.k2,p=q.h(0,a)
if(p!=null){if(p.b===b)return p.e?null:p
if(p.c==null){p.b=b
p.e=!1}}else if(q.a<256&&r.k3+256<=524288){s=r.k1
s.toString
q.k(0,a,new A.cQ(s,b))
r.k3+=256}return null},
iN(a,b,c,d){var s,r,q,p=this,o=a.e=!0,n=p.R8
n.l(0)
s=p.gdC()
r=b.f
if(s.ho(c,d,r>>>2&3,r>>>4&3,b.r,a.b,n)?n.f<2:o)return null
q=n.f*8+n.r*9
o=p.k3+q
if(o>524288)return null
p.k3=o
a.e=!1
a.d+=q
return a.c=n.dR()},
dB(a,b){var s,r,q,p=this.cF,o=p.h(0,a)
if(o!=null)return o.b
s=this.RG
s.l(0)
A.hi(a,b,0.01,s)
if(p.a>=512)return s
r=s.dR()
q=this.k1
q.toString
p.k(0,a,new A.ax(q,r,t.lP))
return r},
jz(a,b,c,d){var s,r,q,p=this,o=p.cF,n=o.h(0,a)
if(n!=null)return n.b
s=p.eD(d)
A.nL(a,b,0.01,s,p,c,d)
if(o.a>=512)return s
r=s.dR()
q=p.k1
q.toString
o.k(0,a,new A.ax(q,r,t.lP))
return r},
iT(a){var s=this.cG,r=s.J(0,a)
if(r==null)return null
s.k(0,a,r)
return r.b},
gbs(){var s=this.k4
if(s==null){s=new A.bJ(2048)
s.c7(2048)
s=this.k4=new A.aP(s)}return s},
gd4(){var s=this.ok
if(s==null){s=new A.bJ(2048)
s.c7(2048)
s=this.ok=new A.aP(s)}return s},
gcm(){var s=this.p1
if(s==null){s=new A.bJ(2048)
s.c7(2048)
s=this.p1=new A.aP(s)}return s},
gdC(){var s,r,q=this.cC
if(q==null){q=new Float64Array(256)
s=new Float64Array(256)
r=new Float64Array(256)
q=this.cC=new A.il(this.a.d,new A.bD(q),new A.bD(s),new A.bD(r),new A.bD(new Float64Array(256)))}return q},
iR(a,b,c,d){var s=this,r=s.bv,q=!1
if(a<r.length)if(r[a]===b){r=s.dY
if(!(a<r.length))return A.a(r,a)
if(r[a]===c){r=s.dZ
if(!(a<r.length))return A.a(r,a)
r=r[a]===d}else r=q}else r=q
else r=q
if(r){r=s.cA
if(!(a<r.length))return A.a(r,a)
return r[a]}return null},
je(a,b,c,d){var s,r,q
for(s=this.bv,r=this.dY,q=this.dZ;s.length<=a;){B.a.j(s,null)
B.a.j(r,0/0)
B.a.j(q,0/0)}B.a.k(s,a,b)
B.a.k(r,a,c)
B.a.k(q,a,d)},
ia(a,b){var s,r,q,p
for(s=this.cA;s.length<=a;){r=Math.max(16,b)
B.a.j(s,new Float64Array(r))}q=s[a]
p=q.length
if(p<b){while(p<b)p*=2
q=new Float64Array(p)
B.a.k(s,a,q)}return q},
ic(a){var s,r,q,p,o
for(s=this.rx;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
ib(a){var s,r,q,p,o
for(s=this.ry;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
aU(a){var s,r,q
for(s=this.cD;s.length<=a;){r=new A.bJ(2048)
q=$.q!=null
if(q)r.b=A.b7(8192)
else r.c=new Int32Array(2048)
B.a.j(s,new A.aP(r))}s=s[a]
s.l(0)
return s},
i8(a){var s,r,q,p,o
for(s=this.to;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
eD(a){var s,r,q,p,o
for(s=this.x1;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
i9(a){var s,r,q,p,o
for(s=this.x2;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
i7(a){var s,r,q,p,o
for(s=this.y1;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
f7(a){var s
for(s=this.y2;s.length<=a;)B.a.j(s,new Float64Array(6))
return s[a]},
i5(a){var s,r,q,p,o
for(s=this.e_;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
i4(a){var s,r,q,p,o
for(s=this.e0;s.length<=a;){r=new Float32Array(512)
q=new Float32Array(512)
p=new Int32Array(32)
o=new Int32Array(32)
B.a.j(s,new A.as(r,q,p,o,new Uint8Array(32)))}s=s[a]
s.l(0)
return s},
i6(a){var s,r,q
for(s=this.e1;s.length<=a;){r=new A.bJ(2048)
q=$.q!=null
if(q)r.b=A.b7(8192)
else r.c=new Int32Array(2048)
B.a.j(s,new A.aP(r))}return s[a]},
i3(a){var s,r,q
for(s=this.e2;s.length<=a;){r=new A.bJ(2048)
q=$.q!=null
if(q)r.b=A.b7(8192)
else r.c=new Int32Array(2048)
B.a.j(s,new A.aP(r))}return s[a]},
iS(a,b){var s,r,q,p
if(this.bU===0)return null
s=this.cH.h(0,A.na(a,b))
if(s==null)return null
for(r=J.B(s),q=0;q<r.gm(s);++q){p=r.h(s,q)
if(p.kL(a,b))return p.d}return null},
fD(){var s,r,q,p,o
for(s=this.cH,r=new A.ad(s,s.r,s.e,A.m(s).i("ad<2>"));r.u();){q=r.d
for(p=J.B(q),o=0;o<p.gm(q);++o)p.h(q,o).d.V()}s.l(0)
this.bU=0},
jj(){var s,r
for(s=this.e4,r=new A.ad(s,s.r,s.e,s.$ti.i("ad<2>"));r.u();)r.d.b.V()
s.l(0)
this.fD()},
dq(a){var s,r,q,p,o=this.cM++
for(s=this.kr;r=s.length,r<=o;){r=new Float64Array(0)
B.a.j(s,new A.h5(r,new Int32Array(0)))}if(!(o>=0))return A.a(s,o)
q=s[o]
q.c=++this.ks
if(q.b.length<a){p=Math.max(16,a)
q.a=new Float64Array(p*6)
q.b=new Int32Array(p)}return q},
ei(a){var s,r=this,q={},p=a.gbF()
if(r.at===p)r.br()
s=r.bv
B.a.aw(s,0,s.length,null)
r.db.aK(0,new A.i5(r,p))
r.dx.aK(0,new A.i6(r,p))
if(r.dy<r.fx&&r.fr<4096)r.fy=!1
r.k2.aK(0,new A.i7(r,p))
r.cF.aK(0,new A.i8(p))
r.cG.aK(0,new A.i9(p))
q.a=!1
r.e4.aK(0,new A.ia(q,p))
if(q.a)r.br()
r.cH.aK(0,new A.ib(r,p))},
hD(){var s,r,q,p,o,n=this
n.br()
s=n.bv
B.a.aw(s,0,s.length,null)
n.eV()
for(s=n.db,r=new A.ad(s,s.r,s.e,s.$ti.i("ad<2>"));r.u();)r.d.Q.a.V()
s.l(0)
n.id=0
for(s=n.dx,r=new A.ad(s,s.r,s.e,A.m(s).i("ad<2>"));r.u();){q=r.d
for(p=J.B(q),o=0;o<p.gm(q);++o)p.h(q,o).at.a.V()}s.l(0)
n.fr=n.dy=0
n.fy=!1
n.k2.l(0)
n.k3=0
n.cF.l(0)
n.cG.l(0)
n.jj()},
V(){var s,r,q,p,o=this
o.hD()
o.hq=null
s=o.a
s.ax=null
r=s.at
if(r!=null)r.kW()
s.at=null
s.Q=s.as=!0
s.ch=s.ay=null
s=o.k4
if(s!=null)s.a.V()
s=o.ok
if(s!=null)s.a.V()
s=o.p1
if(s!=null)s.a.V()
o.k4=o.ok=o.p1=null
for(s=o.e1,r=s.length,q=0;q<s.length;s.length===r||(0,A.aa)(s),++q)s[q].a.V()
for(r=o.e2,p=r.length,q=0;q<r.length;r.length===p||(0,A.aa)(r),++q)r[q].a.V()
B.a.l(s)
B.a.l(r)
B.a.l(o.e_)
B.a.l(o.e0)
for(s=o.cD,r=s.length,q=0;q<s.length;s.length===r||(0,A.aa)(s),++q)s[q].a.V()
B.a.l(s)
o.fE()},
eo(a){var s,r,q,p,o,n,m,l,k,j,i=this
i.bT=0
if(a){i.br()
i.cE=0
i.a.z=!1}s=i.a
r=s.at
if(r!=null)q=a||r.e>65536||r.c>8192||r.d>512
else q=!1
if(q){if(r.e>65536){$.q.fl_dense_trim(r.a,65536)
r.e=0}if(r.c>8192){$.q.free(r.r)
$.q.free(r.w)
r.w=r.r=r.c=0}if(r.d>512){$.q.free(r.x)
$.q.free(r.y)
r.y=r.x=r.d=0}if(r.Q>2048){$.q.free(r.z)
r.Q=r.z=0}}if(a)s.ch=s.ay=null
else{q=s.ay
if(q!=null){q.r=0
q.p3=!1
q.k1=-1
q.id=0
p=q.a
o=Math.max(p,2048)
if(q.b.length>o){n=new Int32Array(p)
B.f.aw(n,0,p,-1)
q.b=n
q.at=!1
q.ax=0
q.ay=-1}else q.eK()
if(q.c.length>32768){q.c=new Int32Array(8192)
q.d=new Int32Array(8192)
q.e=new Int32Array(8192)
q.f=new Int32Array(8192)}if(q.w.length>131072){q.w=new Int32Array(0)
q.x=null
q.Q=0
q.as=!1}}s=s.ch
if(s!=null)s.aE()}if(a){i.hq=null
i.fE()
B.a.l(i.rx)
B.a.l(i.ry)
B.a.l(i.to)
B.a.l(i.x1)
B.a.l(i.x2)
s=i.xr
if(s!=null)s.a1(!0)
B.a.l(i.y1)
B.a.l(i.cA)
B.a.l(i.bv)
B.a.l(i.dY)
B.a.l(i.dZ)
B.a.l(i.y2)
B.a.l(i.hp)
B.a.l(i.hr)
i.cC=null}else{for(s=i.e3,q=t.a,m=0;p=s.length,m<p;++m){l=s[m]
if(l!=null)if(m<5){if(l.e)p=$.hu()
else{p=l.c
if(p!=null){n=q.a(A.H($.q.memory).buffer)
k=l.b
p=new Uint32Array(n,p,k)}else{p=l.d
p.toString}}p=p.length>262144}else p=!0
else p=!1
if(p){l.V()
B.a.k(s,m,null)}}if(p>5)B.a.sm(s,5)
s=i.rx
q=s.length
B.a.bf(s,Math.min(2,q),q)
for(q=s.length,j=0;j<s.length;s.length===q||(0,A.aa)(s),++j)s[j].aE()
s=i.ry
q=s.length
B.a.bf(s,Math.min(2,q),q)
for(q=s.length,j=0;j<s.length;s.length===q||(0,A.aa)(s),++j)s[j].aE()
s=i.to
q=s.length
B.a.bf(s,Math.min(2,q),q)
q=i.x1
s=q.length
B.a.bf(q,Math.min(2,s),s)
s=i.x2
q=s.length
B.a.bf(s,Math.min(2,q),q)
q=i.xr
if(q!=null)q.a1(!1)
s=i.y1
q=s.length
B.a.bf(s,Math.min(2,q),q)
for(q=s.length,j=0;j<s.length;s.length===q||(0,A.aa)(s),++j)s[j].aE()
s=i.cA
q=s.length
B.a.bf(s,Math.min(2,q),q)
q=i.bv
B.a.aw(q,0,q.length,null)
for(m=0;m<s.length;++m)if(s[m].length>4096)B.a.k(s,m,new Float64Array(64))
s=i.cC
if(s!=null){s.b.aE()
s.c.aE()
s.d.aE()
s.e.aE()
s=s.f
if(s!=null)s.aE()}}i.p2.a1(a)
i.p3.a1(a)
i.p4.a1(a)
i.R8.a1(a)
i.RG.a1(a)
for(s=i.to,m=0;m<s.length;++m)s[m].a1(a)
for(s=i.x1,m=0;m<s.length;++m)s[m].a1(a)
for(s=i.x2,m=0;m<s.length;++m)s[m].a1(a)
if(a){for(s=i.cD,q=s.length,j=0;j<s.length;s.length===q||(0,A.aa)(s),++j)s[j].a.V()
B.a.l(s)}else for(s=i.cD,q=s.length,j=0;j<s.length;s.length===q||(0,A.aa)(s),++j)s[j].aE()
s=i.k4
if(s!=null)s.a1(a)
s=i.ok
if(s!=null)s.a1(a)
s=i.p1
if(s!=null)s.a1(a)
for(s=i.e_,m=0;m<s.length;++m)s[m].a1(a)
for(s=i.e0,m=0;m<s.length;++m)s[m].a1(a)
for(s=i.e1,m=0;m<s.length;++m)s[m].a1(a)
for(s=i.e2,m=0;m<s.length;++m)s[m].a1(a)
i.cB.a1(a)},
l6(){return this.eo(!1)},
fE(){var s,r,q,p
for(s=this.e3,r=s.length,q=0;q<s.length;s.length===r||(0,A.aa)(s),++q){p=s[q]
if(p!=null)p.V()}B.a.l(s)},
aY(a,b){var s,r,q
if(b>this.bT)this.bT=b
s=this.e3
if(s.length<=a)B.a.sm(s,a+1)
if(!(a<s.length))return A.a(s,a)
r=s[a]
if(r==null){q=A.hX(b)
B.a.k(s,a,q)
return q}if(r.gt().length<b)r.aJ(b,0)
return r},
fO(a){var s
for(s=this.hr;s.length<=a;)B.a.j(s,new Float64Array(6))
return s[a]}}
A.i5.prototype={
$2(a,b){var s
A.c_(a)
t.iQ.a(b)
if(b.a!==this.b)return!1
s=this.a
s.id=s.id-b.as
s.eU(b.Q)
return!0},
$S:26}
A.i6.prototype={
$2(a,b){var s,r,q,p,o,n,m
A.j(a)
t.fd.a(b)
for(s=J.B(b),r=s.gm(b)-1,q=this.b,p=this.a,o=p.go;r>=0;--r){n=s.h(b,r)
if(n.a===q){p.dy=p.dy-n.ax;--p.fr
m=n.at
if(p.k1!=null)B.a.j(o,m)
else m.a.V()
s.be(b,r)}}return s.gS(b)},
$S:72}
A.i7.prototype={
$2(a,b){var s
t.r.a(a)
t.be.a(b)
if(b.a!==this.b)return!1
s=this.a
s.k3=s.k3-b.d
return!0},
$S:74}
A.i8.prototype={
$2(a,b){A.c_(a)
return t.lP.a(b).a===this.a},
$S:75}
A.i9.prototype={
$2(a,b){A.c_(a)
return t.hN.a(b).a===this.a},
$S:81}
A.ia.prototype={
$2(a,b){t.iB.a(a)
t.oU.a(b)
if(b.a!==this.b)return!1
this.a.a=!0
b.b.V()
return!0},
$S:85}
A.ib.prototype={
$2(a,b){var s,r,q,p
A.j(a)
t.pi.a(b)
for(s=J.B(b),r=s.gm(b)-1,q=this.b,p=this.a;r>=0;--r)if(s.h(b,r).a===q){s.h(b,r).d.V()
s.be(b,r);--p.bU}return s.gS(b)},
$S:92}
A.h5.prototype={}
A.cQ.prototype={}
A.ax.prototype={}
A.cG.prototype={}
A.cI.prototype={
kL(a,b){var s,r,q,p,o
if(this.b!==a||this.c.length!==b.length)return!1
for(s=this.c,r=s.length,q=b.length,p=0;p<r;++p){o=s[p]
if(!(p<q))return A.a(b,p)
if(o!==b[p])return!1}return!0}}
A.kB.prototype={
$2(a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=a0.a
a1.l(0)
s=a0.b
s.l(0)
r=a0.c
A.hi(a2.a,r,a0.d,a1)
q=a0.e
p=a0.f
o=a0.r
n=a0.w
m=a0.x
l=a0.y
s.aC(a1,q,p,o,n,m,l)
k=a0.z
j=k.a
i=a0.Q
h=a0.as
g=a0.at
f=a0.ax
j.bB(s,!1,a3,i,h,g,f)
e=a2.e
if(e==null)d=null
else{r=e.q(r)
if(0>=r.length)return A.a(r,0)
r=r[0]
d=r}if(d==null)d=0
if(d!==0)r=a3.b===0&&d<0
else r=!0
if(r)return
c=k.R8
c.l(0)
A.qX(a1,d,a0.ay,c,k.gdC())
s.l(0)
s.aC(c,q,p,o,n,m,l)
b=k.aU(3)
a=k.aU(4)
j.bB(s,!1,b,i,h,g,f)
a3.bk(a)
A.em(a,b,a3,d>0?2:3)},
$S:97}
A.kA.prototype={
$2(a,b){var s,r,q,p,o,n,m,l=this,k=A.cS(a),j=l.d,i=l.b,h=l.c,g=l.a.a
if(k)A.hk(a,i,g,h,!1,b,j,l.e+1)
else{k=g.a
s=k[0]
r=k[1]
q=k[2]
p=k[3]
o=k[4]
n=k[5]
m=j.p4
m.l(0)
A.bw(a,i,s,r,q,p,o,n,0.0625,m,j,0,0)
h=h.a
j.a.bB(m,!1,b,h[0],h[1],h[2],h[3])}},
$S:106}
A.fU.prototype={
kX(a,b){var s
t.f9.a(a)
if(a==null)return b
s=a.h(0,this.a)
if(s==null)s=this.b
if(s==null){s=this.c
s.toString
s=A.k(s)}return s}}
A.iG.prototype={
i0(a,b){var s,r,q,p,o=A.eD(b,B.t)
for(s=a.gb1(),s=s.gG(s),r=this.a;s.u();){q=s.gD()
p=q.a
r.k(0,p,o.bL(q.b,new A.e(new A.e(new A.e(B.i,"slots"),p),"p"),3,B.A,!0))}o.de()}}
A.e.prototype={
bM(a){var s,r,q=this.a
if(q==null){a.a+="$"
return}q.bM(a)
s=this.b
if(A.o(s))a.a+="["+A.K(s)+"]"
else{r="."+A.K(s)
a.a+=r}},
E(a){var s,r=new A.bP("")
this.bM(r)
s=r.a
return s.charCodeAt(0)==0?s:s}}
A.di.prototype={
bo(){return"_LayerEffect."+this.b}}
A.fX.prototype={
cl(a){var s=this.c,r=a===0?0:a
s.$flags&2&&A.d(s,13)
s.setFloat64(0,r,!0)
return(s.getUint32(0,!0)*2654435761^s.getUint32(4,!0))>>>0},
eX(a){var s,r,q=this.a,p=q.a,o=p.length
if(a<=o)return
s=o<64?64:o*2
while(s<a)s*=2
r=new Float64Array(s)
B.l.A(r,0,this.d,p)
q.a=r},
hv(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=(((((l.cl(a)*16777619^l.cl(b))>>>0)*16777619^l.cl(c))>>>0)*16777619^l.cl(d))>>>0,j=l.a,i=j.a,h=l.b,g=h.h(0,k),f=A.o(g)
if(f){s=i.length
if(g>>>0!==g||g>=s)return A.a(i,g)
r=!1
if(i[g]===a){q=g+1
if(!(q<s))return A.a(i,q)
if(i[q]===b){q=g+2
if(!(q<s))return A.a(i,q)
if(i[q]===c){r=g+3
if(!(r<s))return A.a(i,r)
r=i[r]===d
s=r}else s=r}else s=r}else s=r
if(s)return g}else if(t.L.b(g))for(s=g.length,r=i.length,p=0;p<s;++p){o=g[p]
if(!(o>=0&&o<r))return A.a(i,o)
q=!1
if(i[o]===a){n=o+1
if(!(n<r))return A.a(i,n)
if(i[n]===b){n=o+2
if(!(n<r))return A.a(i,n)
if(i[n]===c){q=o+3
if(!(q<r))return A.a(i,q)
q=i[q]===d}}}if(q)return o}o=l.d
s=o+4
l.eX(s)
m=j.a
m.$flags&2&&A.d(m)
j=m.length
if(!(o>=0&&o<j))return A.a(m,o)
m[o]=a
r=o+1
if(!(r<j))return A.a(m,r)
m[r]=b
r=o+2
if(!(r<j))return A.a(m,r)
m[r]=c
r=o+3
if(!(r<j))return A.a(m,r)
m[r]=d
l.d=s
if(g==null)h.k(0,k,o)
else if(f)h.k(0,k,A.h([g,o],t.X))
else B.a.j(t.L.a(g),o)
return o},
h3(a,b){var s=this,r=s.d,q=r+b
s.eX(q)
B.l.A(s.a.a,r,q,a)
s.d=q
return r}}
A.jN.prototype={
h5(a,b){var s,r,q,p,o,n,m,l=this.f
for(s=this.b,r=l,q=b,p=0;q>0;){o=B.c.R(r,512)
n=r-o*512
if(o===s.length)B.a.j(s,new Float64Array(512))
m=Math.min(q,512-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.l.T(s[o],n,n+m,a,p)
r=this.f+=m
p+=m
q-=m}return l},
h6(a,b,c){var s,r,q,p,o,n,m,l,k,j=this
if(c){s=j.r
r=((s+3&4294967292)>>>0)-s
if(r>0){j.r=s+r
for(s=j.c;B.c.R(j.r+2048-1,2048)>s.length;)B.a.j(s,new Float32Array(2048))}}q=j.r
for(s=j.c,p=q,o=b,n=0;o>0;){m=B.c.R(p,2048)
l=p-m*2048
if(m===s.length)B.a.j(s,new Float32Array(2048))
k=Math.min(o,2048-l)
if(!(m>=0&&m<s.length))return A.a(s,m)
B.e.T(s[m],l,l+k,a,n)
p=j.r+=k
n+=k
o-=k}return q},
h2(a,b){var s,r,q,p,o,n,m,l=this.w
for(s=this.d,r=l,q=b,p=0;q>0;){o=B.c.R(r,1024)
n=r-o*1024
if(o===s.length)B.a.j(s,new Int32Array(1024))
m=Math.min(q,1024-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.f.T(s[o],n,n+m,a,p)
r=this.w+=m
p+=m
q-=m}return l},
h4(a,b){var s,r,q,p,o,n,m,l=this.x
for(s=this.e,r=l,q=b,p=0;q>0;){o=B.c.R(r,2048)
n=r-o*2048
if(o===s.length)B.a.j(s,new Float32Array(2048))
m=Math.min(q,2048-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.e.T(s[o],n,n+m,a,p)
r=this.x+=m
p+=m
q-=m}return l},
kt(a){var s,r,q,p,o,n,m=this,l=m.a
l.e=a
s=m.f
if(s>0){r=new Float64Array(s)
s=m.b
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<m.f))break
n=q+Math.min(512,m.f-q)
if(!(p<o))return A.a(s,p)
B.l.A(r,q,n,s[p]);++p
q=n}l.a=r}B.a.l(m.b)
s=m.r
if(s>0){r=new Float32Array(s)
s=m.c
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<m.r))break
n=q+Math.min(2048,m.r-q)
if(!(p<o))return A.a(s,p)
B.e.A(r,q,n,s[p]);++p
q=n}l.b=r}B.a.l(m.c)
l.f=null
s=m.w
if(s>0){r=new Int32Array(s)
s=m.d
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<m.w))break
n=q+Math.min(1024,m.w-q)
if(!(p<o))return A.a(s,p)
B.f.A(r,q,n,s[p]);++p
q=n}l.c=r}B.a.l(m.d)
s=m.x
if(s>0){r=new Float32Array(s)
s=m.e
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<m.x))break
n=q+Math.min(2048,m.x-q)
if(!(p<o))return A.a(s,p)
B.e.A(r,q,n,s[p]);++p
q=n}l.d=r}B.a.l(m.e)}}
A.h8.prototype={
gdF(){var s,r=this,q=r.c
if(q===$){s=J.mK(B.e.gbd(r.b))
r.c!==$&&A.aH()
r.c=s
q=s}return q},
aA(a){var s,r,q=this,p=q.b
p.$flags&2&&A.d(p)
p[0]=a
s=q.c
if(s===$){r=J.mK(B.e.gbd(p))
q.c!==$&&A.aH()
q.c=r
s=r}if(0>=s.length)return A.a(s,0)
return s[0]},
bx(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(!b){if(a===0)return $.U()
if(a===1)return $.cZ()
if(a===100)return $.aU()}s=h.aA(a)
r=((b?16:1)*16777619^s)>>>0
q=h.a.h(0,r)
if(q instanceof A.F){p=q.a
p.toString
o=!1
if(q.f===b){n=p.length
if(n===1){if(0>=n)return A.a(p,0)
p=h.aA(p[0])===s}else p=o}else p=o
if(p)return q}else if(t.x.b(q))for(p=h.b,o=p.$flags|0,m=0;m<q.length;++m){l=q[m]
n=l.a
n.toString
k=!1
if(l.f===b){j=n.length
if(j===1){if(0>=j)return A.a(n,0)
n=n[0]
o&2&&A.d(p)
p[0]=n
n=h.gdF()
if(0>=n.length)return A.a(n,0)
n=n[0]===s}else n=k}else n=k
if(n)return l}p=new Float32Array(1)
p[0]=a
i=new A.F(p,null,!1,b)
h.dr(r,q,i)
return i},
eb(a){return this.bx(a,!1)},
cO(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
if(!c){if(a===0&&b===0)return $.b9()
if(a===100&&b===100)return $.cs()}s=e.aA(a)
r=e.aA(b)
q=((((c?32:2)*16777619^s)>>>0)*16777619^r)>>>0
p=e.a.h(0,q)
if(p instanceof A.F){o=p.a
o.toString
n=!1
if(p.f===c){m=o.length
if(m===2){if(0>=m)return A.a(o,0)
if(e.aA(o[0])===s){if(1>=m)return A.a(o,1)
o=e.aA(o[1])===r}else o=n}else o=n}else o=n
if(o)return p}else if(t.x.b(p))for(o=e.b,n=o.$flags|0,l=0;l<p.length;++l){k=p[l]
m=k.a
m.toString
j=!1
if(k.f===c){i=m.length
if(i===2){if(0>=i)return A.a(m,0)
h=m[0]
n&2&&A.d(o)
o[0]=h
h=e.gdF()
if(0>=h.length)return A.a(h,0)
if(h[0]===s){if(1>=i)return A.a(m,1)
o[0]=m[1]
m=h[0]===r}else m=j}else m=j}else m=j
if(m)return k}g=new Float32Array(2)
g[0]=a
g[1]=b
f=new A.F(g,null,!1,c)
e.dr(q,p,f)
return f},
cN(a,b){return this.cO(a,b,!1)},
cP(a,b,c,a0){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.aA(a),g=i.aA(b),f=i.aA(c),e=((((((a0?48:3)*16777619^h)>>>0)*16777619^g)>>>0)*16777619^f)>>>0,d=i.a.h(0,e)
if(d instanceof A.F){s=d.a
s.toString
r=!1
if(d.f===a0){q=s.length
if(q===3){if(0>=q)return A.a(s,0)
if(i.aA(s[0])===h){if(1>=q)return A.a(s,1)
if(i.aA(s[1])===g){if(2>=q)return A.a(s,2)
s=i.aA(s[2])===f}else s=r}else s=r}else s=r}else s=r
if(s)return d}else if(t.x.b(d))for(s=i.b,r=s.$flags|0,p=0;p<d.length;++p){o=d[p]
q=o.a
q.toString
n=!1
if(o.f===a0){m=q.length
if(m===3){if(0>=m)return A.a(q,0)
l=q[0]
r&2&&A.d(s)
s[0]=l
l=i.gdF()
if(0>=l.length)return A.a(l,0)
if(l[0]===h){if(1>=m)return A.a(q,1)
s[0]=q[1]
if(l[0]===g){if(2>=m)return A.a(q,2)
s[0]=q[2]
q=l[0]===f}else q=n}else q=n}else q=n}else q=n
if(q)return o}k=new Float32Array(3)
k[0]=a
k[1]=b
k[2]=c
j=new A.F(k,null,!1,a0)
i.dr(e,d,j)
return j},
dr(a,b,c){if(b==null)this.a.k(0,a,c)
else if(b instanceof A.F)this.a.k(0,a,A.h([b,c],t.d))
else B.a.j(t.x.a(b),c)}}
A.bf.prototype={
ghc(){var s,r,q=this,p=q.w
if(p===$){s=q.c
s===$&&A.I()
r=q.d
r===$&&A.I()
p=q.w=new A.aZ(0,0,0+s,0+r)}return p},
gL(){var s,r,q,p=this,o=p.ay
if(o===$){s=p.e
s===$&&A.I()
r=p.f
r===$&&A.I()
q=p.kG(s,r)
p.ay!==$&&A.aH()
p.ay=q
o=q}return o},
ge9(){var s,r=this,q=r.ch
if(q===$){s=B.a.aX(r.x,new A.iZ())
r.ch!==$&&A.aH()
r.ch=s
q=s}return q},
de(){var s,r,q,p,o,n=this,m=n.cy
if(m!=null){s=m.d
if(s===0)m.a.a=$.ox()
else{r=m.a
q=r.a
if(s<q.length){p=new Float64Array(s)
B.l.A(p,0,s,q)
r.a=p}}m.b.l(0)}m=n.cy
o=m==null?null:m.a
if(o==null)o=$.ht()
m=n.db
if(m!=null)m.kt(o)
n.at=n.dx=n.db=n.cy=null
n.a=B.t
n.CW=n.go=n.fy=n.fx=n.fr=n.dy=null},
dO(a,b){var s,r,q,p=this,o=!0
if(a>0)if(a<b){o=p.e
o===$&&A.I()
s=p.f
s===$&&A.I()
s=o+a>=s
o=s}if(o)return a
if(p.gL())return 0
if(b>8192)return a
r=p.id
if(r==null||r.length!==b){o=p.e
o===$&&A.I()
q=new A.jw(o,new Uint16Array(b))
q.hh(p,0,1,0,b)
r=p.id=q.kv()}if(!(a>=0&&a<r.length))return A.a(r,a)
return r[a]},
bZ(a,b,c,d){return B.a.b2(this.x,new A.j_(a,b,d,c))},
kG(a,b){return this.bZ(a,b,!1,!0)},
aq(a,b){var s=this,r="Composition exceeds command budget (200000)",q=s.y+=a,p=s.CW
if(p!=null){B.a.k(p,0,p[0]+a)
if(p[0]>2e5)s.n(b,r)}else if(q>2e5)s.n(b,r)},
n(a,b){return A.k(new A.fP(b+" at "+a.E(0),null,null))},
az(a,b,c){if(!t.P.b(b))this.n(c,"Expected object")
return b},
eh(a,b,c){var s
if(typeof a!="number"||!isFinite(a)){A:{if(A.o(c)){s=new A.e(b,c)
break A}if(typeof c=="string"){s=new A.e(b,c)
break A}s=b
break A}this.n(s,"Expected finite number")}return a},
a6(a,b){return this.eh(a,b,null)},
aI(a,b,c){var s,r=this.eh(a,b,c)
if(Math.abs(r)>34028234663852886e22){A:{if(A.o(c)){s=new A.e(b,c)
break A}s=b
break A}this.n(s,"Number exceeds float32 range")}return r},
bW(a,b){return this.aI(a,b,null)},
he(a,b,c,d){var s,r,q,p,o,n
t.P.a(a)
s=t.gi
s.a(c)
s.a(d)
for(s=a.gao(),s=s.gG(s),r=this.b.e===B.p,q=b!==B.i;s.u();){p=s.gD()
if(c.aj(0,p))continue
if(r)o=!q||d.aj(0,p)
else o=!1
if(o){o=this.cx
if(o!=null){n=new A.bP("")
new A.e(b,p).bM(n)
p=n.a
o.k(0,p.charCodeAt(0)==0?p:p,"Ignored extra metadata")}}else this.n(new A.e(b,p),"Unsupported field")}},
Z(a,b,c){return this.he(a,b,c,B.aa)},
hH(a,b,c){t.P.a(a)
if(a.h(0,b)!=null&&!J.p(a.h(0,b),0)&&!J.p(a.h(0,b),!1))this.n(new A.e(c,b),"Unsupported nonzero "+b)},
hi(h5,h6,h7,h8,h9,i0,i1,i2,i3,i4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1=this,g2="layers",g3=null,g4="ip",g5="op",g6="fr",g7="Expected object",g8="hasMask",g9="tp",h0="td",h1="masksProperties",h2="shapes",h3="refId",h4=t.P
h4.a(h5)
t.jg.a(h6)
t.h.a(i3)
t.gi.a(i1)
t.lx.a(i2)
t.kl.a(h7)
t.lG.a(i4)
g1.cx=i4
s=h8===B.i?B.bT:new A.e(h8,g2)
if(i0==null){r=$.mH()
A.pj(h5)
r=r.a.get(h5)}else r=i0
q=r!==!1
g1.CW=h7==null?A.h([1],t.X):h7
g1.Z(h5,B.i,B.br)
g1.hH(h5,"ddd",B.i)
p=h5.h(0,"slots")
if(p!=null)r=!(t.j.b(p)&&J.cu(p))
else r=!1
if(r){i3=g1.az(0,p,new A.e(B.i,"slots"))
if(i3.gac(i3))g1.Q=!0}for(r=["fonts","chars","props"],o=r.length,n=g1.b,m=n.e===B.p,l=t.f,k=t.j,j=0;j<o;++j){i=r[j]
if(m&&i==="fonts"){h=h5.h(0,i)
if(l.b(h)&&h.gm(h)===1&&k.b(h.h(0,"list"))&&J.cu(k.a(h.h(0,"list")))){g=g1.cx
if(g!=null){f=new A.bP("")
new A.e(B.i,i).bM(f)
e=f.a
g.k(0,e.charCodeAt(0)==0?e:e,"Ignored empty font list")}continue}}d=h5.h(0,i)
g=!1
if(d!=null)if(!(k.b(d)&&J.cu(d)))g=!(l.b(d)&&d.gS(d))
if(g)g1.n(new A.e(B.i,i),"Unsupported "+i)}g1.c=g1.a6(h5.h(0,"w"),new A.e(B.i,"w"))
g1.d=g1.a6(h5.h(0,"h"),new A.e(B.i,"h"))
g1.e=g1.a6(h5.h(0,g4),new A.e(B.i,g4))
g1.f=g1.a6(h5.h(0,g5),new A.e(B.i,g5))
r=g1.r=g1.a6(h5.h(0,g6),new A.e(B.i,g6))
c=g1.f-g1.e
if(g1.c<=0||g1.d<=0||r<0.001||r>1e4||c<=0||c>36e3)g1.n(B.i,"Invalid bounds/timing")
r=h6==null
b=r?A.A(t.N,t.km):h6
if(r)for(r=["assets","comps"],o=r.length,j=0;j<o;++j){a=r[j]
a0=h5.h(0,a)
if(a0==null)a0=[]
if(!k.b(a0))g1.n(new A.e(B.i,a),"Expected asset definitions")
for(a1=0;m=J.B(a0),a1<m.gm(a0);++a1){a2=new A.e(new A.e(B.i,a),a1)
m=m.h(a0,a1)
if(!h4.b(m))g1.n(a2,g7)
a3=m.h(0,"id")
if(typeof a3!="string")g1.n(new A.e(B.i,a),"Expected asset id")
b.k(0,a3,new A.D(m,a2))}}a4=h5.h(0,g2)
if(!k.b(a4))g1.n(s,"Expected layers")
a5=i2==null?A.A(t.ai,t.c):i2
a6=new A.k2(g1,a4,s,new A.a_(t.eB),new A.b4(t.bY))
r=t.S
o=t.C
a7=A.A(r,o)
a8=A.A(o,r)
m=A.h([],t.G)
a9=new A.j3(g1,m)
b0=A.A(o,t.bj)
for(o=J.B(a4),l=g1.x,g=h9==null,e=t.K,b1=t.g,b2=!g,b3=t.N,b4=t.z,a1=0;a1<o.gm(a4);++a1){b5=new A.e(s,a1)
g1.aq(1,b5)
b6=o.h(a4,a1)
if(!h4.b(b6))g1.n(b5,g7)
g1.he(b6,b5,B.bq,B.a9)
b7=b6.h(0,"bm")
if(b7==null)b8=0
else b8=A.o(b7)?b7:g3
if(b8==null||b8<0||b8>16)g1.n(new A.e(b5,"bm"),"Blend mode "+A.K(b6.h(0,"bm")))
for(b7=["ddd","ao"],b9=b7.length,j=0;j<b9;++j)g1.hH(b6,b7[j],b5)
if(b6.h(0,g8)!=null&&!A.bm(b6.h(0,g8))&&!J.p(b6.h(0,g8),0)&&!J.p(b6.h(0,g8),1))g1.n(new A.e(b5,g8),"Expected boolean hasMask")
b7=b6.h(0,"tt")
if(b7==null)c0=0
else c0=A.o(b7)?b7:g3
if(c0==null||c0<0||c0>4)g1.n(new A.e(b5,"tt"),"Matte type")
if(b6.h(0,g9)!=null&&!J.p(b6.h(0,g9),0)){b7=!0
if(c0!==0)if(a1!==0){b7=b6.h(0,g9)
b9=a1-1
c1=J.a1(o.h(a4,b9),"ind")
b7=!J.p(b7,c1==null?b9:c1)}if(b7)g1.n(new A.e(b5,g9),"Unsupported nonzero tp")}if(b6.h(0,h0)!=null&&!J.p(b6.h(0,h0),0)&&!J.p(b6.h(0,h0),1))g1.n(new A.e(b5,h0),"Matte source flag")
c2=g1.ip(b6.h(0,h1),new A.e(b5,h1))
if(q){h4.a(b6)
a9.jR(b6,k.a(k.b(b6.h(0,h2))?b6.h(0,h2):B.a2),b5,m)}b7=b6.h(0,"sr")
if(b7==null)b7=1
c3=g1.a6(b7,new A.e(b5,"sr"))
if(c3===0)g1.n(new A.e(b5,"sr"),"Invalid zero time stretch")
c4=b6.h(0,"ty")
b7=J.aS(c4)
if(!b7.M(c4,4)&&!b7.M(c4,3)&&!b7.M(c4,0)&&!b7.M(c4,1))g1.n(new A.e(b5,"ty"),"Layer type "+A.K(c4))
c5=g1.iD(b6.h(0,"ef"),new A.e(b5,"ef"),a4)
c6=c5.a
c7=c5.b
c8=g1.iY(b6.h(0,"sy"),new A.e(b5,"sy"))
if(c8!=null&&c6!=null)g1.n(new A.e(b5,"ef"),"Fill with Inner Shadow")
b9=c7==null
c1=!b9
if(c1)c9=!b7.M(c4,4)||c0!==0||b8!==0
else c9=!1
if(c9)g1.n(c7.b,"Set Matte requires a normal shape layer without a track matte")
if(!g){c9=b6.h(0,"nm")
d0=h9.d
B.a.j(d0,typeof c9=="string"?c9:"")}d1=g1.dD(b6.h(0,"ks"),new A.e(b5,"ks"),i3)
if(b7.M(c4,4))d2=g1.iV(b6.h(0,h2),new A.e(b5,h2),a6,i3,h9)
else if(b7.M(c4,1)){c9=b6.h(0,"sw")
if(c9==null)c9=0
d3=g1.a6(c9,new A.e(b5,"sw"))
c9=b6.h(0,"sh")
if(c9==null)c9=0
d4=g1.a6(c9,new A.e(b5,"sh"))
d5=b6.h(0,"sc")
if(typeof d5!="string"||!B.u.hT(d5,"#"))g1.n(new A.e(b5,"sc"),"Invalid solid color")
d6=A.t8(B.u.hW(d5,1),16)
c9=B.c.O(d6,16)
d0=B.c.O(d6,8)
d7=g1.dx
if(d7==null)d7=g1.dx=new A.h8(A.A(r,e),new Float32Array(1))
d8=new A.aE(!1,!1,d7.cN(d3*0.5,d4*0.5),g1.dx.cN(d3,d4),$.U())
d9=g1.dx.cP((c9&255)/255,(d0&255)/255,(d6&255)/255,!0)
e0=$.aU()
e1=$.cZ()
c9=[d8][0]
e2=new A.ap(c9,d9,e0,e1,g3,20,4,g3,g3)
c9=$.bz()
d0=[d8][0]
d7=[e2][0]
d2=new A.M(d0,d7,c9)
if(!g)h9.hA(e2,b6)}else d2=g3
if(b7.M(c4,0)){a3=b6.h(0,h3)
e3=b.h(0,a3)
if(typeof a3!="string"||e3==null||!k.b(e3.a.h(0,g2)))g1.n(new A.e(b5,h3),"Missing precomposition")
e4=e3.a
e5=e3.b
if(i1.aj(0,a3))g1.n(new A.e(b5,h3),"Cyclic precomposition")
b7=b6.h(0,"w")
if(b7==null)b7=g1.c
e6=g1.a6(b7,new A.e(b5,"w"))
b7=b6.h(0,"h")
if(b7==null)b7=g1.d
e7=g1.a6(b7,new A.e(b5,"h"))
e8=e4.h(0,g4)!=null?g1.a6(e4.h(0,g4),new A.e(b5,h3)):0
e9=e4.h(0,g5)!=null?g1.a6(e4.h(0,g5),new A.e(b5,h3)):e8+(g1.f-g1.e)
f0=e9>e8?e9:e8+(g1.f-g1.e)
f1=e4.h(0,g6)!=null?g1.a6(e4.h(0,g6),new A.e(b5,h3)):g1.r
if(f1<0.001||f1>1e4)g1.n(new A.e(b5,h3),"Invalid precomp frame rate")
f2=new A.dq([a3,e6,e7,e8,f0])
f3=a5.h(0,f2)
if(f3==null){f4=g?g3:h9.b.length
f3=A.eD(n,g1.a)
b7=A.pw(["w",e6,"h",e7,"ip",e8,"op",f0,"fr",g1.r,"layers",e4.h(0,g2)],b3,b4)
c9=A.px(b3)
c9.ai(0,i1)
c9.j(0,a3)
f3.hi(b7,b,g1.CW,e5,h9,q,c9,a5,i3,i4)
a5.k(0,f2,f3)
if(b2){f4.toString
h9.e.k(0,f3,new A.b5(f4,h9.b.length,h9.d.length))}g1.y=g1.y+f3.y
f5=f3}else{g1.aq(f3.y,new A.e(b5,h3))
f6=new A.cK(g3,g3,g3,new A.a_(b1))
f5=f6.bE(f3)
if(!g)h9.k6(f3,f6)}g1.z=B.G.cV(g1.z,f5.z)
g1.Q=B.G.cV(g1.Q,f5.Q)}else f5=g3
f7=b6.h(0,"tm")!=null?g1.U(b6.h(0,"tm"),new A.e(b5,"tm"),1,B.q):g3
b7=b6.h(0,g4)
if(b7==null)b7=g1.e
b7=g1.a6(b7,new A.e(b5,g4))
c9=b6.h(0,g5)
if(c9==null)c9=g1.f
c9=g1.a6(c9,new A.e(b5,g5))
d0=J.p(b6.h(0,"hd"),!0)
d7=b6.h(0,"st")
if(d7==null)d7=0
d7=g1.a6(d7,new A.e(b5,"st"))
f8=A.m7(d1,d2,b7,c9,d0,b8,f5,c6,c8,c2,b9?c0:1,d7,c3,f7,c1)
if(!g)h9.c1(f8,b6.h(0,"ks"))
if(!g){b7=h9.d
if(0>=b7.length)return A.a(b7,-1)
b7.pop()}if(c1)b0.k(0,f8,c7)
B.a.j(l,f8)
b7=b6.h(0,"ind")
if(b7==null)a3=a1
else a3=A.o(b7)?b7:g3
if(a3==null||a7.a2(a3))g1.n(new A.e(b5,"ind"),"Invalid/duplicate layer id")
a7.k(0,a3,f8)
f9=b6.h(0,"parent")
if(f9!=null){g0=A.o(f9)?f9:g3
if(g0==null)g1.n(new A.e(b5,"parent"),"Invalid parent id")
a8.k(0,f8,g0)}}g1.j0(a4,a7,b0,s)
g1.j1(a7,a8,s)
g1.fz()
g1.de()
g1.cx=null},
jY(a,b,c){var s=null
return this.hi(a,s,s,B.i,b,s,B.aa,s,s,c)},
ip(a,b){var s,r,q,p,o,n,m,l,k,j,i=this,h="pt"
if(a==null)return null
if(!t.j.b(a))i.n(b,"Expected list")
s=J.B(a)
if(s.gS(a))return null
r=A.h([],t.hi)
for(q=t.P,p=0;p<s.gm(a);++p){o=new A.e(b,p)
n=s.h(a,p)
if(!q.b(n))i.n(o,"Expected object")
i.Z(n,o,B.bp)
m=J.p(n.h(0,"inv"),!0)
l=A.hg(n.h(0,"mode"))
if(l==null)l="a"
if(!B.by.aj(0,l))i.n(new A.e(o,"mode"),"Unsupported mask mode "+l)
if(n.h(0,h)==null)i.n(new A.e(o,h),"Missing mask path")
k=i.dn(n.h(0,h),new A.e(o,h))
j=n.h(0,"o")!=null?i.U(n.h(0,"o"),new A.e(o,"o"),1,B.H):$.aU()
B.a.j(r,new A.aw(k,l,j,m,n.h(0,"x")!=null?i.U(n.h(0,"x"),new A.e(o,"x"),1,B.q):null))}return r},
j0(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=this
t.j.a(a)
t.fC.a(b)
t.ly.a(c)
for(s=i.x,r=0;r<s.length;++r){q=s[r]
if(q.y!==0&&!q.ax){if(r===0)i.n(new A.e(new A.e(d,r),"tt"),"Missing preceding matte source")
p=r-1
if(!(p>=0&&p<s.length))return A.a(s,p)
o=s[p]
if(o.y!==0)i.n(new A.e(new A.e(d,r),"tt"),"Chained matte")
q.ay=o
o.ch=!0
i.aq(4,new A.e(new A.e(d,r),"tt"))}}for(p=new A.aW(c,A.m(c).i("aW<1,2>")).gG(0);p.u();){n=p.d
m=n.a
l=n.b
k=l.b
o=b.h(0,l.a)
j=!0
if(o!=null)if(o.b!=null)if(!o.e)j=o!==m&&o.y!==0
if(j)i.n(k,"Set Matte requires a visible shape source without its own matte")
m.ay=o
i.aq(4,k)}for(p=J.B(a),r=0;r<s.length;++r){if(J.p(J.a1(p.h(a,r),"td"),1)){if(!(r<s.length))return A.a(s,r)
j=!s[r].ch}else j=!1
if(j)i.n(new A.e(new A.e(d,r),"td"),"Unpaired matte source")}},
j1(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.fC.a(a)
t.ac.a(b)
s=new A.a_(t.f8)
for(r=new A.aW(b,A.m(b).i("aW<1,2>")).gG(0);r.u();){q=r.d
p=q.b
o=a.h(0,p)
if(o==null)h.n(c,"Missing parent "+p)
q.a.db=o
o.CW=!0
p=s.h(0,o)
n=(p==null?0:p)+1
s.k(0,o,n)
if(n>=2)h.ax=!0}for(r=h.x,p=r.length,m=t.C,l=0;l<r.length;r.length===p||(0,A.aa)(r),++l){k=r[l]
j=A.lO(m)
for(i=k;i!=null;i=i.db)if(!j.j(0,i))h.n(c,"Cyclic parenting")}},
fz(){var s,r,q
for(s=this.x,r=s.length-1;r>=0;--r){if(!(r<s.length))return A.a(s,r)
q=s[r]
if(q.e){q.ay=q.at=q.as=q.z=q.f=q.b=null
if(!q.CW&&!q.ch)B.a.be(s,r)}}for(r=0;r<s.length;++r)s[r].cx=r},
aL(a){var s,r,q,p,o,n,m,l,k,j,i
for(s=this.x,r=s.length-1,q=null;r>=0;--r){if(!(r<s.length))return A.a(s,r)
p=s[r]
if(!p.ch){if(!p.e)o=(p.b!=null||p.f!=null)&&a>=p.c&&a<p.d
else o=!1
o=!o}else o=!0
if(o)continue
o=p.a.e.q(a)
if(0>=o.length)return A.a(o,0)
if(B.d.W(B.c.I(B.d.C(255*A.aR(o[0])/100),0,255)*p.c3(a)/255)===0)continue
n=p.ay
m=p.aL(a)
if(m==null)continue
if(n!=null){o=p.y
l=o===2||o===4
if(!n.e)o=(n.b!=null||n.f!=null)&&a>=n.c&&a<n.d
else o=!1
if(o){o=n.a.e.q(a)
if(0>=o.length)return A.a(o,0)
k=B.d.W(B.c.I(B.d.C(255*A.aR(o[0])/100),0,255)*n.c3(a)/255)>0}else k=!1
if(!k){if(!l)continue}else if(!l){j=n.aL(a)
if(j==null)continue
m=m.cR(j)
if(m.a>=m.c||m.b>=m.d)continue}}q=A.dC(q,m)}if(q==null)return null
i=q.cR(this.ghc())
return i.gS(0)?null:i},
b8(a,b,c){var s,r,q,p,o,n=this,m="sid"
t.h.a(b)
if(!t.P.b(a)||!a.a2(m))return a
s=a.h(0,m)
if(typeof s!="string"||s.length===0)n.n(new A.e(c,m),"Invalid property slot ID")
r=n.Q=!0
q=A.fv(a,t.N,t.z)
q.J(0,m)
if(b!=null?!b.a2(s):r)return q
p=new A.e(new A.e(B.i,"slots"),s)
o=n.az(0,b.h(0,s),p).h(0,"p")
if(o instanceof A.ca){q.k(0,"k",o.b)
r=o.a
if(r!=null)q.k(0,"a",r)
r=o.c
if(r!=null)q.k(0,"x",r)}else q.ai(0,n.az(0,o,new A.e(p,"p")))
return q},
dD(a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this,a6=null,a7="3D transform"
t.h.a(b0)
s=a8==null?A.A(t.N,t.z):a5.az(0,a8,a9)
a5.Z(s,a9,B.bE)
if(s.h(0,"rx")!=null)a5.n(new A.e(a9,"rx"),a7)
if(s.h(0,"ry")!=null)a5.n(new A.e(a9,"ry"),a7)
if(s.h(0,"rz")!=null)a5.n(new A.e(a9,"rz"),a7)
if(s.h(0,"or")!=null)a5.n(new A.e(a9,"or"),a7)
r=s.h(0,"sk")
q=r==null?$.U():a5.U(r,new A.e(a9,"sk"),1,B.q)
p=s.h(0,"sa")
o=p==null?$.U():a5.U(p,new A.e(a9,"sa"),1,B.q)
n=a5.b8(s.h(0,"p"),b0,a9)
if(t.f.b(n)&&J.p(n.h(0,"s"),!0)){m=new A.e(a9,"p")
l=a5.az(0,n,m)
a5.Z(l,m,B.bt)
k=l.h(0,"x")==null?$.U():a5.U(l.h(0,"x"),new A.e(m,"x"),1,B.q)
j=l.h(0,"y")==null?$.U():a5.U(l.h(0,"y"),new A.e(m,"y"),1,B.q)
n=a6}else{j=a6
k=j}i=s.h(0,"a")
h=i==null?$.b9():a5.bc(i,new A.e(a9,"a"),2,B.X,!0)
g=n==null?$.b9():a5.bc(n,new A.e(a9,"p"),2,B.X,!0)
f=a5.b8(s.h(0,"s"),b0,a9)
e=f==null?$.cs():a5.jJ(f,new A.e(a9,"s"),2,B.ax,100)
d=a5.b8(s.h(0,"r"),b0,a9)
c=d==null?$.U():a5.U(d,new A.e(a9,"r"),1,B.q)
b=a5.b8(s.h(0,"o"),b0,a9)
a=b==null?$.aU():a5.U(b,new A.e(a9,"o"),1,B.H)
a0=$.U()
a1=q===a0?a6:q
a2=o===a0?a6:o
a3=$.b9()
if(h===a3&&g===a3&&e===$.cs()&&c===a0&&a===$.aU()&&k==null&&j==null&&a1==null&&a2==null)return $.bz()
a4=A.hd(h,g,e,c,a,k,j,a1,a2)
return(a4.y&40)===40?$.bz():a4},
jL(a,b){return this.dD(a,b,null)},
iD(b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0="Expected object",b1="en",b2="ef",b3="Missing layer control target",b4=t.j
b4.a(b7)
if(b5==null)return B.bg
if(!b4.b(b5))a9.n(b6,"Expected effects array")
for(s=J.aF(b7),r=t.n,q=t.P,p=a9.b.e===B.p,o=null,n=null,m=0;l=J.B(b5),m<l.gm(b5);++m){k=new A.e(b6,m)
l=l.h(b5,m)
if(!q.b(l))a9.n(new A.e(b6,m),b0)
j=A.o1(l)
i=j==null
if(i&&p&&A.o(l.h(0,"ty"))){l=a9.cx
if(l!=null){h=new A.bP("")
k.bM(h)
i=h.a
l.k(0,i.charCodeAt(0)==0?i:i,"Ignored unsupported visual effect")}continue}a9.Z(l,k,B.bA)
if(i)a9.n(k,"Unsupported visual effect")
if(J.p(l.h(0,b1),0)||J.p(l.h(0,b1),!1))continue
if(l.h(0,b1)!=null&&!J.p(l.h(0,b1),1)&&!J.p(l.h(0,b1),!0))a9.n(new A.e(k,b1),"Invalid effect enabled flag")
if(j!==B.ac){g=j===B.ab
if(o!=null||n!=null)a9.n(k,"Multiple visual effects")
f=g?B.az:B.aE
e=l.h(0,b2)
if(!b4.b(e)||J.ah(e)!==f.length)a9.n(new A.e(k,b2),"Invalid effect parameters")
d=new A.iK(a9,k,e,f)
c=new A.iL(a9,d,k)
if(g){for(l=[0,1,3,4,5],i=l.length,b=0;b<i;++b)c.$2(l[b],0)
o=new A.h_(d.$2$dimensions(2,3),d.$1(6))}else{for(l=[B.bb,B.bc,B.bd,B.be,B.bf],i=l.length,b=0;b<i;++b){a=l[b]
c.$2(a.a,a.b)}a0=d.$1(0)
l=a0.q(0)
if(0>=l.length)return A.a(l,0)
a1=l[0]
a2=new A.e(new A.e(new A.e(k,b2),0),"v")
if(a0.a==null||a1<=0||a1!==B.d.ej(a1))a9.n(a2,"Expected a static layer index")
n=new A.D(B.d.C(a1),a2)}continue}a3=l.h(0,b2)
if(!b4.b(a3)||J.ah(a3)!==1)a9.n(k,"Invalid layer control")
l=J.hw(a3)
if(!q.b(l))a9.n(new A.e(new A.e(k,b2),0),b0)
a9.Z(l,new A.e(new A.e(k,b2),0),B.a7)
if(!J.p(l.h(0,"ty"),10)||!J.p(l.h(0,"mn"),"ADBE Layer Control-0001"))a9.n(k,"Unsupported effect control")
a0=a9.U(l.h(0,"v"),new A.e(new A.e(new A.e(k,b2),0),"v"),1,A.h([0],r))
a4=a0.a
if(a4!=null)for(l=a4.length,b=0;b<l;++b){a1=a4[b]
if(a1===B.d.ej(a1))i=a1!==0&&!s.aX(b7,new A.iI(a1))
else i=!0
if(i)a9.n(k,b3)}else{l=a0.b
l.toString
a5=l.f
a6=a5+l.r
for(l=a9.db.c,a7=a5;a7<a6;++a7){a8=B.c.R(a7,2048)
if(!(a8>=0&&a8<l.length))return A.a(l,a8)
i=l[a8]
a=a7-a8*2048
if(!(a>=0&&a<2048))return A.a(i,a)
a1=i[a]
if(a1===B.d.ej(a1))i=a1!==0&&!s.aX(b7,new A.iJ(a1))
else i=!0
if(i)a9.n(k,b3)}}}return new A.D(o,n)},
iY(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
if(a!=null)s=t.j.b(a)&&J.cu(a)
else s=!0
if(s)return null
if(!t.j.b(a)||J.ah(a)!==1)d.n(b,"Expected one Inner Shadow style")
r=new A.e(b,0)
q=d.az(0,J.hw(a),r)
if(!J.p(q.h(0,"ty"),2))d.n(new A.e(r,"ty"),"Unsupported layer style")
d.Z(q,r,B.bn)
p=new A.iP(d,q,r)
for(s=["s","ch","no"],o=s.length,n=0;n<o;++n){m=s[n]
if(!J.p(p.$2(m,0),0))d.n(new A.e(r,m),"Unsupported Inner Shadow parameter")}if(!J.p(p.$2("bm",1),1))d.n(new A.e(r,"bm"),"Inner Shadow requires Multiply")
l=d.U(q.h(0,"c"),new A.e(r,"c"),3,A.h([0,0,0],t.n))
if(l.a==null)d.n(new A.e(r,"c"),"Animated Inner Shadow")
k=l.q(0)
s=p.$2("o",100)
if(typeof s!=="number")return s.aS()
j=B.c.I(B.d.W(s*255/100),0,255)
s=p.$2("a",0)
if(typeof s!=="number")return s.aa()
i=B.d.aa(s,360)*3.141592653589793/180
h=p.$2("d",0)
if(h<0)d.n(new A.e(r,"d"),"Negative Inner Shadow distance")
if(h===0||j===0)return null
s=Math.cos(i)
o=Math.sin(i)
g=k.length
if(0>=g)return A.a(k,0)
f=B.c.I(B.d.W(k[0]*255),0,255)
if(1>=g)return A.a(k,1)
e=B.c.I(B.d.W(k[1]*255),0,255)
if(2>=g)return A.a(k,2)
return new A.h1(-s*h,o*h,(j<<24|f<<16|e<<8|B.c.I(B.d.W(k[2]*255),0,255))>>>0)},
dn(a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0={}
a0.a=a0.b=null
a0.c=!1
s=a.jK(a1,a2,-1,A.h([],t.n),new A.iR(a0),new A.iS(a0,a,a1))
r=A.h([],t.I)
q=s.b
if(q!=null&&a0.c){p=a0.a
p.toString
o=q.b
n=A.aX(o,!1,!1,t.y)
m=a0.b
m.toString
for(l=p.length,k=m,j=0;j<o;++j){m=j*2
i=m<l
h=i?p[m]:0
if(i){++m
if(!(m<l))return A.a(p,m)
g=p[m]}else g=0
B.a.k(n,j,h===0?k:h===1)
k=g===0?n[j]:g===1}f=a.db
for(m=o-1,i=q.w,e=f.d,j=0;j<o;++j){d=j*2
if(d<l){++d
if(!(d<l))return A.a(p,d)
g=p[d]}else g=0
d=i+j
c=B.c.R(d,1024)
if(!(c>=0&&c<e.length))return A.a(e,c)
b=e[c]
d-=c*1024
if(!(d>=0&&d<1024))return A.a(b,d)
d=b[d]
b=n[j]
if((d&1)!==0)d=b
else d=g!==0?g===1:B.a.h(n,Math.min(j+1,m))
B.a.j(r,new A.D(b,d))}}a.aq(B.c.R(s.gbD(),6),a2)
p=a0.b
return new A.am(s,p!==!1,r,!1)},
jl(c2,c3,c4,c5,c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0=this,c1=null
t.P.a(c2)
t.u.a(c4)
t.R.a(c5)
s=new A.e(c3,"tr")
r=c0.az(0,c2.h(0,"tr"),s)
c0.Z(r,s,B.bk)
q=c2.h(0,"m")
if(q==null)p=1
else p=A.o(q)?q:c1
q=p===1
if(!q&&p!==2)c0.n(new A.e(c3,"m"),"Repeater order")
if(c2.h(0,"c")==null)c0.n(new A.e(c3,"c"),"Missing repeater count")
o=t.n
n=c0.U(c2.h(0,"c"),new A.e(c3,"c"),1,A.h([0],o))
m=c0.U(c2.h(0,"o"),new A.e(c3,"o"),1,A.h([0],o))
l=c0.U(r.h(0,"so"),new A.e(s,"so"),1,A.h([100],o))
k=c0.U(r.h(0,"eo"),new A.e(s,"eo"),1,A.h([100],o))
o=A.fv(r,t.N,t.z)
o.J(0,"so")
o.J(0,"eo")
j=c0.jL(o,s)
if(n.a==null||m.a==null||(j.y&16)===0||l.a==null||k.a==null)c0.n(c3,"Animated repeater parameters")
o=n.q(0)
if(0>=o.length)return A.a(o,0)
i=o[0]
if(i<0||i>256)c0.n(new A.e(c3,"c"),"Repeater count outside 0..256")
h=B.d.bO(i)
o=m.q(0)
if(0>=o.length)return A.a(o,0)
g=o[0]
if(g!==(g<0?Math.ceil(g):Math.floor(g)))c0.n(new A.e(c3,"o"),"Fractional repeater offset")
c0.aq(h*(c6+2),c3)
o=$.bz()
f=new A.M(A.jK(c4),A.jJ(c5),o)
B.a.l(c4)
B.a.l(c5)
o=j.a
e=o.a
e.toString
d=j.c.a
d.toString
c=j.b.a
c.toString
b=j.f
if(b==null)a=c1
else{b=b.q(0)
if(0>=b.length)return A.a(b,0)
b=b[0]
a=b}if(a==null){if(0>=c.length)return A.a(c,0)
a=c[0]}b=j.r
if(b==null)a0=c1
else{b=b.q(0)
if(0>=b.length)return A.a(b,0)
b=b[0]
a0=b}if(a0==null){if(1>=c.length)return A.a(c,1)
a0=c[1]}a1=c0.dx
if(a1==null)a1=c0.dx=A.k3()
a2=new A.iU(c0,s)
for(c=e.length,b=j.d,a3=d.length,a4=h-1,a5=h===1,a6=0;a6<h;++a6){a7=(q?a6:a4-a6)+g
if(a5){a8=l.q(0)
if(0>=a8.length)return A.a(a8,0)
a9=a8[0]}else{a8=l.q(0)
if(0>=a8.length)return A.a(a8,0)
a8=a8[0]
b0=k.q(0)
if(0>=b0.length)return A.a(b0,0)
b0=b0[0]
b1=l.q(0)
if(0>=b1.length)return A.a(b1,0)
a9=a8+(b0-b1[0])*a6/a4}a8=b.q(0)
if(0>=a8.length)return A.a(a8,0)
b2=a1.eb(a2.$1(a8[0]*a7))
if(0>=a3)return A.a(d,0)
a8=a2.$1(100*Math.pow(d[0]/100,a7))
if(1>=a3)return A.a(d,1)
b3=a1.cN(a8,a2.$1(100*Math.pow(d[1]/100,a7)))
a8=b2.q(0)
if(0>=a8.length)return A.a(a8,0)
if(a8[0]!==0){a8=b3.a
b0=a8.length
if(0>=b0)return A.a(a8,0)
b1=a8[0]
if(1>=b0)return A.a(a8,1)
b4=b1!==a8[1]}else b4=!1
if(b4){a8=$.cs()
b0=$.aU()
b1=A.nA(o,o,a8,b2,b0,c1,c1,c1,c1)
b5=[f][0]
b6=[f][0]
b7=new A.M(b5,b6,new A.aA(o,o,a8,b2,b0,c1,c1,c1,c1,b1))}else b7=f
if(0>=c)return A.a(e,0)
a8=a2.$1(e[0]+a*a7)
if(1>=c)return A.a(e,1)
a8=a1.cN(a8,a2.$1(e[1]+a0*a7))
b0=b4?$.U():b2
b1=a1.eb(a2.$1(a9))
b5=A.nA(o,a8,b3,b0,b1,c1,c1,c1,c1)
b6=[b7][0]
b8=[b7][0]
b9=new A.M(b6,b8,new A.aA(o,a8,b3,b0,b1,c1,c1,c1,c1,b5))
B.a.j(c4,b9)
B.a.j(c5,b9)}},
ff(a,b){var s
t.u.a(a)
s=A.h([],t.lQ)
new A.iQ(this,new A.b4(t.eP),b,s).$1(a)
return s},
j5(a,b,c){var s,r,q,p,o,n,m=this,l=null
t.h.a(c)
if(a==null)return new A.D($.lw(),l)
if(!t.P.b(a)||!a.a2("sid"))return new A.D(m.bL(a,b,3,B.A,!0),l)
o=m.Q=!0
s=a.h(0,"sid")
if(typeof s=="string"?s.length===0:o)m.n(new A.e(b,"sid"),"Invalid color slot ID")
m.Z(a,b,B.bu)
r=m.a.h(0,s)
try{q=m.jv(s,a,b,c)
o=r
if(o==null)o=q
return new A.D(o,new A.fU(s,q,l))}catch(n){o=A.aD(n)
if(o instanceof A.fP){p=o
if(r==null)throw n
return new A.D(r,new A.fU(s,l,p))}else throw n}},
jv(a,b,c,d){var s,r,q,p,o,n,m,l=this
A.E(a)
s=t.P
s.a(b)
t.h.a(d)
if(d==null||!d.a2(a)){s=A.fv(b,t.N,t.z)
s.J(0,"sid")
return l.bL(s,c,3,B.A,!0)}r=new A.e(new A.e(B.i,"slots"),a)
q=l.az(0,d.h(0,a),r).h(0,"p")
p=new A.e(r,"p")
o=q instanceof A.ca
if(!o&&!s.b(q))l.n(p,"Expected a color property")
if(!(o&&q.a!=null))n=t.f.b(q)&&q.a2("k")&&q.a2("a")
else n=!0
if(n){s=l.at
if(s==null)s=l.at=A.A(t.N,t.A)
return s.hC(a,new A.iV(l,q,p))}m=A.fv(b,t.N,t.z)
m.J(0,"sid")
if(o){m.k(0,"k",q.b)
s=q.c
if(s!=null)m.k(0,"x",s)}else m.ai(0,s.a(q))
return l.bL(m,p,3,B.A,!0)},
f6(e3,e4,e5,e6,e7,e8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7=this,d8=null,d9="d",e0="Path direction",e1="ks",e2="r"
t.h.a(e6)
if(e8>64)d7.n(e4,"Shape group nesting exceeds 64")
if(!t.j.b(e3))d7.n(e4,"Expected shape list")
s=d7.y
r=t.o
q=A.h([],r)
p=A.h([],t.Q)
for(o=t.P,n=t.iv,m=t.aO,l=m.i("l.E"),k=t.r,j=e7==null,i=t.t,h=t.n,g=t.S,f=t.p3,e=t.f,d=e8+1,c=d8,b=0;a=J.B(e3),b<a.gm(e3);++b){a0=new A.e(e4,b)
d7.aq(1,a0)
a1=a.h(e3,b)
if(!o.b(a1))d7.n(a0,"Expected object")
a2=a1.h(0,"ty")
a3=a1.h(0,"bm")
if(a3==null)a4=0
else a4=A.o(a3)?a3:d8
if(a4==null||a4<0||a4>16)d7.n(new A.e(a0,"bm"),"Blend mode "+A.K(a1.h(0,"bm")))
a5=J.p(a1.h(0,"hd"),!0)
switch(a2){case"tr":if(c!=null||b!==a.gm(e3)-1)d7.n(a0,"Transform must be last and unique")
c=d7.dD(a1,a0,e6)
break
case"gr":d7.Z(a1,a0,B.bs)
if(!j){a=a1.h(0,"nm")
a3=e7.d
B.a.j(a3,typeof a=="string"?a:"")}a=a1.h(0,"it")
a1=a5?d8:e7
a6=d7.f6(a,new A.e(a0,"it"),e5,e6,a1,d)
if(!j){a=e7.d
if(0>=a.length)return A.a(a,-1)
a.pop()}if(!a5){B.a.j(q,a6)
B.a.j(p,a6)}break
case"sh":d7.Z(a1,a0,B.bw)
if(a1.h(0,d9)!=null&&!J.p(a1.h(0,d9),1)&&!J.p(a1.h(0,d9),2)&&!J.p(a1.h(0,d9),3))d7.n(new A.e(a0,d9),e0)
if(a1.h(0,e1)==null)d7.n(new A.e(a0,e1),"Missing path data")
a7=e5.es(a1.h(0,e1),new A.e(a0,e1))
if(J.p(a1.h(0,d9),3)&&!a7.f)a7=new A.am(a7.c,a7.d,a7.e,!0)
if(!a5)B.a.j(q,new A.L(a7))
break
case"rc":case"el":d7.Z(a1,a0,B.bB)
if(a1.h(0,d9)!=null&&!J.p(a1.h(0,d9),1)&&!J.p(a1.h(0,d9),2)&&!J.p(a1.h(0,d9),3))d7.n(new A.e(a0,d9),e0)
a8=d7.bc(a1.h(0,"p"),new A.e(a0,"p"),2,A.h([0,0],h),!0)
a9=d7.bc(a1.h(0,"s"),new A.e(a0,"s"),2,A.h([0,0],h),!0)
b0=d7.U(a1.h(0,e2),new A.e(a0,e2),1,A.h([0],h))
d7.aq(8,a0)
if(!a5)B.a.j(q,new A.L(new A.aE(J.p(a2,"el"),J.p(a1.h(0,d9),3),a8,a9,b0)))
break
case"sr":d7.Z(a1,a0,B.bz)
b1=a1.h(0,"sy")
if(b1==null)b1=1
a=J.aS(b1)
if(!a.M(b1,1)&&!a.M(b1,2))d7.n(new A.e(a0,"sy"),"PolyStar type "+A.K(b1))
if(a1.h(0,d9)!=null&&!J.p(a1.h(0,d9),1)&&!J.p(a1.h(0,d9),2)&&!J.p(a1.h(0,d9),3))d7.n(new A.e(a0,d9),e0)
b2=d7.U(a1.h(0,"pt"),new A.e(a0,"pt"),1,A.h([5],h))
a8=d7.bc(a1.h(0,"p"),new A.e(a0,"p"),2,A.h([0,0],h),!0)
b3=d7.U(a1.h(0,e2),new A.e(a0,e2),1,A.h([0],h))
b4=d7.U(a1.h(0,"or"),new A.e(a0,"or"),1,A.h([0],h))
b5=d7.U(a1.h(0,"os"),new A.e(a0,"os"),1,A.h([0],h))
if(a.M(b1,1))b6=a1.h(0,"ir")!=null?d7.U(a1.h(0,"ir"),new A.e(a0,"ir"),1,A.h([0],h)):$.U()
else b6=d8
if(a.M(b1,1))b7=a1.h(0,"is")!=null?d7.U(a1.h(0,"is"),new A.e(a0,"is"),1,A.h([0],h)):$.U()
else b7=d8
d7.aq(12,a0)
if(!a5)B.a.j(q,new A.L(new A.b_(a.M(b1,1),J.p(a1.h(0,d9),3),b2,a8,b3,b4,b5,b6,b7)))
break
case"rp":d7.Q=!0
d7.Z(a1,a0,B.bv)
if(!a5){if(b+1<a.gm(e3))a=b+2!==a.gm(e3)||!e.b(a.ga5(e3))||!J.p(J.a1(a.ga5(e3),"ty"),"tr")
else a=!1
if(a)d7.n(a0,"Repeater must follow its paints and precede the group transform")
d7.jl(a1,a0,q,p,d7.y-s)}break
case"rd":d7.Q=!0
d7.Z(a1,a0,B.bF)
if(a1.h(0,e2)==null)d7.n(new A.e(a0,e2),"Missing corner radius")
b0=d7.U(a1.h(0,e2),new A.e(a0,e2),1,A.h([0],h))
if(!a5){a=b0.a
if(a!=null){if(0>=a.length)return A.a(a,0)
a=a[0]===0}else a=!1
a=!a}else a=!1
if(a)for(a=d7.ff(q,a0),a1=a.length,b8=0;b8<a.length;a.length===a1||(0,A.aa)(a),++b8){b9=a[b8]
c0=b9.a
if(c0 instanceof A.aE&&c0.b)continue
a3=!0
if(c0 instanceof A.bh)if(!(c0 instanceof A.bl))a3=c0 instanceof A.am&&c0.e.length!==0
if(a3)d7.n(a0,"Round corners after a modifier or on a changing closure")
b9.a=new A.bl(c0,b0)}break
case"tm":d7.Z(a1,a0,B.bD)
c1=a1.h(0,"m")
if(c1==null)c1=1
a=J.aS(c1)
if(!a.M(c1,1)&&!a.M(c1,2))d7.n(new A.e(a0,"m"),"Trim mode")
a3=A.h([],r)
c2=new A.bv(a3,d7.U(a1.h(0,"s"),new A.e(a0,"s"),1,A.h([0],h)),d7.U(a1.h(0,"e"),new A.e(a0,"e"),1,A.h([100],h)),d7.U(a1.h(0,"o"),new A.e(a0,"o"),1,A.h([0],h)),a.M(c1,2),A.A(g,f))
if(!a5){c3=d7.ff(q,a0)
a=A.Z(c3)
B.a.ai(a3,new A.X(c3,a.i("G(1)").a(new A.iN()),a.i("X<1,G>")))
for(c4=0;c4<c3.length;++c4)c3[c4].a=new A.b0(c2,c4)}d7.aq(1,a0)
break
case"fl":case"st":case"gf":case"gs":d7.Z(a1,a0,B.bl)
a=J.aS(a2)
c5=a.M(a2,"st")||a.M(a2,"gs")
if(c5)d7.z=!0
c6=c5?d7.iC(a1.h(0,d9),new A.e(a0,d9)):d8
c7=a1.h(0,e2)
if(c7==null)c7=1
a3=J.aS(c7)
if(!a3.M(c7,1)&&!a3.M(c7,2))d7.n(new A.e(a0,e2),"Fill rule")
c8=a1.h(0,"lc")
if(c8==null)c9=1
else c9=A.o(c8)?c8:d8
c8=a1.h(0,"lj")
if(c8==null)d0=1
else d0=A.o(c8)?c8:d8
if(c9==null||c9<1||c9>3||d0==null||d0<1||d0>3)d7.n(a0,"Stroke cap/join")
d1=d7.j5(a1.h(0,"c"),new A.e(a0,"c"),e6)
d2=a1.h(0,"o")==null?$.aU():d7.U(d7.b8(a1.h(0,"o"),e6,a0),new A.e(a0,"o"),1,B.H)
if(!c5&&a1.h(0,"w")==null)d3=$.cZ()
else d3=a1.h(0,"w")==null?$.cZ():d7.U(d7.b8(a1.h(0,"w"),e6,a0),new A.e(a0,"w"),1,B.aw)
if(!a5){d7.aq(q.length+2,a0)
a3=a3.M(c7,2)
c8=a1.h(0,"ml")
if(c8==null)c8=4
c8=d7.a6(c8,new A.e(a0,"ml"))
a=a.M(a2,"gf")||a.M(a2,"gs")?d7.iU(a1,a0,e6):d8
d4=q.length
if(d4===1){if(0>=d4)return A.a(q,0)
d4=q[0]}else if(d4===0)d4=B.J
else{d4=A.a4(q,i)
d4.$flags=1
d4=d4}d5=c5?1:0
a3=a3?2:0
B.a.j(p,new A.ap(d4,d1.a,d2,d3,d1.b,d5|a3|(c9&3)<<2|(d0&3)<<4,c8,a,c6))
if(!j)e7.hA(k.a(B.a.ga5(p)),a1)}else d7.aq(2,a0)
break
case"mm":d7.Z(a1,a0,B.bx)
a=a1.h(0,"mm")
if(a==null)c1=1
else c1=A.o(a)?a:d8
if(c1==null||c1<1||c1>5)d7.n(new A.e(a0,"mm"),"Shape op mm mode "+A.K(a1.h(0,"mm")))
if(!a5&&q.length!==0){d7.aq(q.length+1,a0)
d6=A.a4(new A.ev(q,n.a(new A.iO()),m),l)
B.a.l(q)
a=d6.length
if(a===1){if(c1!==3)B.a.j(q,B.a.gal(d6))}else if(a>1)B.a.j(q,new A.L(new A.aQ(d6,c1)))}else{if(a5)B.a.l(q)
d7.aq(1,a0)}break
default:d7.n(new A.e(a0,"ty"),"Shape op "+A.K(a2))}}r=c==null
o=r?$.bz():c
a6=new A.M(A.jK(q),A.jJ(p),o)
if(e8===0)A.nq(a6)
else if(!j)e7.c1(a6,r?d8:a.ga5(e3))
return a6},
iV(a,b,c,d,e){return this.f6(a,b,c,d,e,0)},
iC(a,b){var s,r,q,p,o,n,m,l,k,j=this
if(a==null)return null
if(!t.j.b(a))j.n(b,"Expected dash array")
s=A.h([],t.d)
for(r=t.n,q=t.P,p=null,o=0;n=J.B(a),o<n.gm(a);++o){m=new A.e(b,o)
n=n.h(a,o)
if(!q.b(n))j.n(new A.e(b,o),"Expected object")
j.Z(n,m,B.bC)
l=j.U(n.h(0,"v"),new A.e(m,"v"),1,A.h([0],r))
k=n.h(0,"n")
n=J.aS(k)
if(n.M(k,"o")){if(p!=null)j.n(m,"Duplicate dash offset")
p=l}else if(n.M(k,(s.length&1)===0?"d":"g"))B.a.j(s,l)
else j.n(new A.e(m,"n"),"Expected alternating dash/gap")}r=s.length
if(r===0)return null
if((r&1)===1)B.a.j(s,B.a.ga5(s))
return A.m4(s,p==null?$.U():p)},
iU(a,b,c){var s,r,q,p,o,n,m,l,k=this
t.P.a(a)
t.h.a(c)
s=k.az(0,a.h(0,"g"),new A.e(b,"g"))
k.Z(s,new A.e(b,"g"),B.bG)
r=s.h(0,"p")
r=A.o(r)?r:null
if(r==null||r<=0)k.n(new A.e(new A.e(b,"g"),"p"),"Invalid gradient stop count")
q=t.n
p=k.jI(k.b8(s.h(0,"k"),c,b),new A.e(new A.e(b,"g"),"k"),-1,A.h([],q),new A.iM(k,r))
if(!J.p(a.h(0,"t"),1)&&!J.p(a.h(0,"t"),2))k.n(new A.e(b,"t"),"Gradient type")
o=k.bc(a.h(0,"s"),new A.e(b,"s"),2,A.h([0,0],q),!0)
n=k.bc(a.h(0,"e"),new A.e(b,"e"),2,A.h([0,0],q),!0)
m=J.p(a.h(0,"t"),2)
l=a.h(0,"h")==null?null:k.U(a.h(0,"h"),new A.e(b,"h"),1,A.h([0],q))
return A.m6(r,p,o,n,m,l,a.h(0,"a")==null?null:k.U(a.h(0,"a"),new A.e(b,"a"),1,A.h([0],q)))},
bt(a,b,c,d,e,f,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
t.bd.a(d)
t.hB.a(f)
t.e.a(e)
if(a==null){s=g.dx
if(s!=null){r=d.length
if(r===1){if(0>=r)return A.a(d,0)
return s.bx(d[0],a0)}if(r===2){if(0>=r)return A.a(d,0)
q=d[0]
if(1>=r)return A.a(d,1)
return s.cO(q,d[1],a0)}if(r===3){if(0>=r)return A.a(d,0)
q=d[0]
if(1>=r)return A.a(d,1)
p=d[1]
if(2>=r)return A.a(d,2)
return s.cP(q,p,d[2],a0)}}return a0?A.m1(d,!0):A.qa(d)}if(a instanceof A.ca){o=a.a
n=a.c
m=a.b}else{l=g.az(0,a,b)
g.Z(l,b,B.a8)
o=l.h(0,"a")
n=l.h(0,"x")
m=l.h(0,"k")}if(o!=null){r=J.aS(o)
r=!r.M(o,0)&&!r.M(o,1)}else r=!1
if(r)g.n(new A.e(b,"a"),"Invalid animated flag")
if(n!=null&&!J.p(n,""))g.n(new A.e(b,"x"),"Expressions")
k=new A.e(b,"k")
r=t.j.b(m)
j=!1
if(r){q=J.B(m)
if(q.gac(m)){if(!(q.ga_(m) instanceof A.c9&&t.a8.a(q.ga_(m)).a!=null))q=t.f.b(q.ga_(m))&&J.a1(q.ga_(m),"t")!=null
else q=!0
j=q}}if(!J.p(o,1)&&!j){if(f==null&&c<=3){s=g.dx
if(s==null)s=g.dx=A.k3()
if(r){r=J.B(m)
if(r.gm(m)<c)g.n(k,"Expected "+c+" components")
if(c===1){r=s.bx(g.aI(r.h(m,0),k,0),a0)
return r}else if(c===2){i=g.aI(r.h(m,0),k,0)
h=g.aI(r.h(m,1),k,1)
if(r.gm(m)>2&&g.a6(r.h(m,2),k)!==a2)g.n(k,"Non-planar component")
r=s.cO(i,h,a0)
return r}else{r=s.cP(g.aI(r.h(m,0),k,0),g.aI(r.h(m,1),k,1),g.aI(r.h(m,2),k,2),a0)
return r}}else{if(c!==1)g.n(k,"Expected "+c+" components")
r=s.bx(g.aI(m,k,0),a0)
return r}}return new A.F(g.cf(m,k,c,a2,f,null,0,0),null,!1,a0)}if(!r||J.cu(m))g.n(k,"Expected keyframes")
return g.ih(m,k,c,a2,a1,f,e,a0)},
U(a,b,c,d){return this.bt(a,b,c,d,null,null,!1,!1,0)},
bc(a,b,c,d,e){return this.bt(a,b,c,d,null,null,!1,e,0)},
jI(a,b,c,d,e){return this.bt(a,b,c,d,null,e,!1,!1,0)},
bL(a,b,c,d,e){return this.bt(a,b,c,d,null,null,e,!1,0)},
jK(a,b,c,d,e,f){return this.bt(a,b,c,d,e,f,!1,!1,0)},
jJ(a,b,c,d,e){return this.bt(a,b,c,d,null,null,!1,!1,e)},
cs(a,b,c,d){var s
A.j(c)
if(b==null)return new Float32Array(c)
if(c!==d){s=a.a
s.toString
this.n(s,"Morph topology/component count changes")}return b},
cf(a,b,c,d,e,f,g,h){var s,r,q,p,o,n=this
t.hB.a(e)
if(e!=null)return e.$5(a,b,f,g,h)
if(f==null)s=new Float32Array(c)
else s=f
if(t.j.b(a)){r=J.B(a)
if(r.gm(a)<c)n.n(b,"Expected "+c+" components")
for(q=0;q<c;++q){p=g+q
o=n.aI(r.h(a,q),b,q)
s.$flags&2&&A.d(s)
if(!(p>=0&&p<s.length))return A.a(s,p)
s[p]=o}if(c===2&&r.gm(a)>2&&n.a6(r.h(a,2),b)!==d)n.n(b,"Non-planar component")}else{if(c!==1)n.n(b,"Expected "+c+" components")
r=n.aI(a,b,0)
s.$flags&2&&A.d(s)
if(!(g>=0&&g<s.length))return A.a(s,g)
s[g]=r}return s},
ih(i4,i5,i6,i7,i8,i9,j0,j1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7=this,h8=null,h9="e",i0="Missing terminal keyframe",i1="Expected object",i2={},i3=t.j
i3.a(i4)
t.hB.a(i9)
t.e.a(j0)
s=J.aF(i4)
r=s.ga5(i4)
if(r instanceof A.c9){if(r.c!=null&&!J.p(r.d,1))h7.n(new A.e(new A.e(i5,s.gm(i4)-1),h9),i0)}else if(t.P.b(r)&&r.h(0,h9)!=null&&!J.p(r.h(0,"h"),1))h7.n(new A.e(new A.e(i5,s.gm(i4)-1),h9),i0)
q=s.gm(i4)
p=h7.fr
if(p==null||p.length<q){o=Math.max(16,q)
p=h7.fr=new Float64Array(o)}n=h7.fx
m=q*3
if(n==null||n.length<m){o=Math.max(48,m)
n=h7.fx=new Int32Array(o)}for(o=s.gG(i4),l=t.P,k=0;o.u();){j=o.gD()
if(j instanceof A.c9){if(j.c!=null)++k}else if(l.b(j))k=j.h(0,h9)!=null?k+1:k}i2.a=null
i=A.bu()
h=A.bu()
g=A.bu()
f=A.bu()
e=A.bu()
d=new A.iH(i2,h7,q)
for(o=2*q,c=n.$flags|0,b=q-1,a=p.$flags|0,a0=p.length,a1=q+k,a2=h7.b.d,a3=i6===2,a4=t.S,a5=t.K,a6=q,a7=!1,a8=0,a9=!1,b0=!0,b1=0,b2=0,b3=0;b3<s.gm(i4);++b3){b4=new A.e(i5,b3)
b5=s.h(i4,b3)
if(b5 instanceof A.c9){b6=b5.w
b7=b5.r
b8=b5.a
b9=b5.b
c0=b5.c
c1=b5.d
c2=b5.f
c3=b5.e}else{if(!l.b(b5))h7.n(b4,i1)
h7.Z(b5,b4,B.bo)
b6=b5.h(0,"to")
b7=b5.h(0,"ti")
b8=b5.h(0,"t")
b9=b5.h(0,"s")
c0=b5.h(0,h9)
c1=b5.h(0,"h")
c2=b5.h(0,"o")
c3=b5.h(0,"i")}c4=b6==null
c5=!c4
if(c5)a7=h7.h0(b6,"to",i6,b4,i2.a,b3*4,d)?!0:a7
c6=b7==null
if(!c6)a7=h7.h0(b7,"ti",i6,b4,i2.a,b3*4+2,d)?!0:a7
if(c4!==c6)h7.n(b4,"Incomplete spatial tangents")
c7=h7.eh(b8,b4,"t")
c4=b3===0
if(!c4){c6=b3-1
if(!(c6>=0&&c6<a0))return A.a(p,c6)
c6=c7<=p[c6]}else c6=!1
if(c6)h7.n(b4,"Keyframe times must increase")
a&2&&A.d(p)
if(!(b3<a0))return A.a(p,b3)
p[b3]=c7
if(c4){if(b9==null)h7.n(b4,"Missing initial keyframe value")
c8=h7.cf(b9,new A.e(b4,"s"),i6,i7,i9,h8,0,0)
if(g.b!==g)A.k(A.fu(""))
g.b=c8
if(f.b!==f)A.k(A.fu(""))
c4=f.b=c8.length
if(a2)c6=c4>=32
else c6=!1
if(c6)c4=(c4+3&4294967292)>>>0
if(e.b!==e)A.k(A.fu(""))
e.b=c4
if(h.b!==h)A.k(A.fu(""))
c4=h.b=a1*c4
c9=h7.fy
if(c9!=null){c6=c9.length
c6=c6<c4}else c6=!0
if(c6){c4=Math.max(256,c4)
c9=h7.fy=new Float32Array(c4)}if(i.b!==i)A.k(A.fu(""))
i.b=c9
c4=f.b
if(c4===f)A.k(A.u(""))
B.e.A(c9,0,c4,c8)
c4=e.b
if(c4===e)A.k(A.u(""))
c6=f.b
if(c6===f)A.k(A.u(""))
if(typeof c4!=="number")return c4.bi()
if(typeof c6!=="number")return A.O(c6)
if(c4>c6){d0=i.b
if(d0===i)A.k(A.u(""))
J.dI(d0,c6,c4,0)}}else{c4=e.b
if(c4===e)A.k(A.u(""))
if(typeof c4!=="number")return A.O(c4)
d1=b3*c4
if(b9==null){c4=i.b
if(c4===i)A.k(A.u(""))
c6=f.b
if(c6===f)A.k(A.u(""))
if(typeof c6!=="number")return A.O(c6)
J.ly(c4,d1,d1+c6,c4,a8)}else{c4=i.b
if(c4===i)A.k(A.u(""))
c6=f.b
if(c6===f)A.k(A.u(""))
h7.cf(b9,new A.e(b4,"s"),i6,i7,i9,c4,d1,c6)}c4=e.b
if(c4===e)A.k(A.u(""))
c6=f.b
if(c6===f)A.k(A.u(""))
if(typeof c4!=="number")return c4.bi()
if(typeof c6!=="number")return A.O(c6)
if(c4>c6){d0=i.b
if(d0===i)A.k(A.u(""))
J.dI(d0,d1+c6,d1+c4,0)}}d2=J.p(c1,1)
d3=(d2?1:0)|8
if(c5)d3|=4
c4=e.b
if(c4===e)A.k(A.u(""))
if(typeof c4!=="number")return A.O(c4)
a8=b3*c4
if(c0!=null){d4=a6+1
d1=a6*c4
c4=i.b
if(c4===i)A.k(A.u(""))
c5=f.b
if(c5===f)A.k(A.u(""))
h7.cf(c0,new A.e(b4,h9),i6,i7,i9,c4,d1,c5)
c4=e.b
if(c4===e)A.k(A.u(""))
c5=f.b
if(c5===f)A.k(A.u(""))
if(typeof c4!=="number")return c4.bi()
if(typeof c5!=="number")return A.O(c5)
if(c4>c5){c6=i.b
if(c6===i)A.k(A.u(""))
J.dI(c6,d1+c5,d1+c4,0)}B.f.k(n,q+b3,d1)
d3=(d3|2)>>>0
a8=d1
a6=d4}else{c5=Math.min(b3+1,b)
B.f.k(n,q+b3,c5*c4)}c4=o+b3
c&2&&A.d(n)
c5=n.length
if(!(c4>=0&&c4<c5))return A.a(n,c4)
n[c4]=0
if(!d2&&c2!=null&&c3!=null){if(c2 instanceof A.bc){d5=c2.a
d6=c2.b}else{if(!l.b(c2))h7.n(new A.e(b4,"o"),i1)
d5=c2.h(0,"x")
d6=c2.h(0,"y")}if(c3 instanceof A.bc){d7=c3.a
d8=c3.b}else{if(!l.b(c3))h7.n(new A.e(b4,"i"),i1)
d7=c3.h(0,"x")
d8=c3.h(0,"y")}d9=h7.cg(d5,b4)
e0=h7.cg(d6,b4)
e1=h7.cg(d7,b4)
e2=h7.cg(d8,b4)
e3=Math.max(Math.max(d9,e0),Math.max(e1,e2))
c6=!1
if(e3!==1){d0=f.b
if(d0===f)A.k(A.u(""))
if(e3!==d0)c6=!(a3&&e3===3)}if(c6)h7.n(b4,"Easing component count")
c6=!0
if(d9===1||d9===e3)if(e0===1||e0===e3)if(e1===1||e1===e3)c6=!(e2===1||e2===e3)
if(c6)h7.n(b4,"Easing component mismatch")
if(i8){c6=f.b
if(c6===f)A.k(A.u(""))}else{c6=f.b
if(c6===f)A.k(A.u(""))
c6=Math.min(A.kR(c6),1)}e4=Math.min(A.kR(c6),e3)
e5=h7.dy
if(e5==null||e5.length<e4*4){c6=Math.max(8,e4*4)
e5=h7.dy=new Float64Array(c6)}for(c6=e5.$flags|0,d0=i3.b(d8),e6=i3.b(d7),e7=i3.b(d6),e8=i3.b(d5),e9=0;e9<e4;++e9){if(e8){f0=J.B(d5)
f0=f0.h(d5,f0.gm(d5)===1?0:e9)}else f0=d5
f1=B.d.I(A.du(f0),0,1)
if(e7){f0=J.B(d6)
f0=f0.h(d6,f0.gm(d6)===1?0:e9)}else f0=d6
A.du(f0)
if(e6){f2=J.B(d7)
f2=f2.h(d7,f2.gm(d7)===1?0:e9)}else f2=d7
f3=B.d.I(A.du(f2),0,1)
if(d0){f2=J.B(d8)
f2=f2.h(d8,f2.gm(d8)===1?0:e9)}else f2=d8
A.du(f2)
f4=e9*4
c6&2&&A.d(e5)
f5=e5.length
if(!(f4<f5))return A.a(e5,f4)
e5[f4]=f1
f6=f4+1
if(!(f6<f5))return A.a(e5,f6)
e5[f6]=f0
f6=f4+2
if(!(f6<f5))return A.a(e5,f6)
e5[f6]=f3
f6=f4+3
if(!(f6<f5))return A.a(e5,f6)
e5[f6]=f2
if(f1!==f0||f3!==f2)d3=(d3&4294967287)>>>0}if((d3&8)===0){if(e4>1){c6=e5.length
e9=1
for(;;){if(!(e9<e4)){f7=!0
break}f4=e9*4
if(!(f4<c6))return A.a(e5,f4)
d0=e5[f4]
if(0>=c6)return A.a(e5,0)
e6=!0
if(d0===e5[0]){d0=f4+1
if(!(d0<c6))return A.a(e5,d0)
d0=e5[d0]
if(1>=c6)return A.a(e5,1)
if(d0===e5[1]){d0=f4+2
if(!(d0<c6))return A.a(e5,d0)
d0=e5[d0]
if(2>=c6)return A.a(e5,2)
if(d0===e5[2]){d0=f4+3
if(!(d0<c6))return A.a(e5,d0)
d0=e5[d0]
if(3>=c6)return A.a(e5,3)
d0=d0!==e5[3]}else d0=e6}else d0=e6}else d0=e6
if(d0){f7=!1
break}++e9}if(f7)e4=1}for(c6=e5.length,e9=0;e9<e4;++e9){d0=e9*4
e6=d0+1
if(!(e6<c6))return A.a(e5,e6)
f8=e5[e6]
d0+=3
if(!(d0<c6))return A.a(e5,d0)
f9=e5[d0]
if(!isFinite(f8)||Math.abs(f8)>1e15||!isFinite(f9)||Math.abs(f9)>1e15)b0=!1}g0=h7.cy
if(g0==null){d0=new Float64Array(64)
g0=h7.cy=new A.fX(new A.dN(d0),A.A(a4,a5),new DataView(new ArrayBuffer(8)))}if(e4===1){if(0>=c6)return A.a(e5,0)
d0=e5[0]
if(1>=c6)return A.a(e5,1)
e6=e5[1]
if(2>=c6)return A.a(e5,2)
e7=e5[2]
if(3>=c6)return A.a(e5,3)
g1=g0.hv(d0,e6,e7,e5[3])}else g1=g0.h3(e5,e4*4)
n[c4]=g1
d3=(d3|e4<<4)>>>0
if(e4>b1)b1=e4
if(g1>b2)b2=g1
a9=!0}}if(!(b3<c5))return A.a(n,b3)
n[b3]=d3}if(q===1)return new A.F(g.a7(),h8,!1,j1)
if(!a7){i2.a=null
g2=j0==null?h8:j0.$0()
if(g2==null)g2=!0
for(i3=n.length,g3=!1,b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
c&2&&A.d(n)
n[b3]=(s&4294967291)>>>0
if(b3<b&&(n[b3]&1)===0){g4=!1
if(g2){s=e.b
if(s===e)A.k(A.u(""))
if(typeof s!=="number")return A.O(s)
g5=b3*s
s=q+b3
if(!(s<i3))return A.a(n,s)
g6=n[s]
g7=0
for(;;){s=f.b
if(s===f)A.k(A.u(""))
if(typeof s!=="number")return A.O(s)
if(!(g7<s)){g4=!0
break}s=i.b
if(s===i)A.k(A.u(""))
s=J.a1(s,g5+g7)
l=i.b
if(l===i)A.k(A.u(""))
if(s!==J.a1(l,g6+g7))break;++g7}}if(g4)n[b3]=(n[b3]|1)>>>0
else g3=!0}}if(!g3){for(b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
c&2&&A.d(n)
n[b3]=s&15
s=o+b3
if(!(s>=0&&s<i3))return A.a(n,s)
n[s]=0}a9=!1
b0=!0
b1=0
b2=0}}g8=k===0&&b1<16&&B.c.O(b2,2)<8388608
if(g8){for(i3=n.length,b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
l=o+b3
if(!(l>=0&&l<i3))return A.a(n,l)
l=B.c.O(n[l],2)
c&2&&A.d(n)
n[b3]=(s&255|l<<8)>>>0}g9=q}else g9=m
h0=a9?h7.cy.a:$.ht()
h1=h7.db
if(h1==null)h1=h7.db=A.ns(h0)
h2=h1.h5(p,q)
i3=i.a7()
s=h.a7()
if(a2){o=f.a7()
if(typeof o!=="number")return o.bg()
o=o>=32}else o=!1
h3=h1.h6(i3,s,o)
h4=h1.h2(n,g9)
i3=i2.a
h5=i3!=null?h1.h4(i3,q*4):-1
h6=A.lL(i.a7(),0,h.a7())
i3=f.a7()
return new A.F(h8,A.hN(h1.a,g8,q,b0,h4,a2,e.a7(),h5,h2,h.a7(),h3,h6,i3),a2,j1)},
h0(a,b,c,d,e,f,g){var s,r,q,p,o,n=this
t.kj.a(g)
if(!t.j.b(a)||J.ah(a)<2)n.n(new A.e(d,b),"Invalid spatial tangent")
if(c!==2&&J.oV(a,new A.iY()))n.n(new A.e(d,b),"Spatial tangent on non-position")
s=J.B(a)
r=n.bW(s.h(a,0),d)
q=n.bW(s.h(a,1),d)
if(r===0&&q===0)return!1
p=e==null?g.$0():e
p.$flags&2&&A.d(p)
s=p.length
if(!(f<s))return A.a(p,f)
p[f]=r
o=f+1
if(!(o<s))return A.a(p,o)
p[o]=q
return!0},
cg(a,b){var s,r
if(!t.j.b(a)){this.a6(a,b)
return 1}for(s=J.aF(a),r=s.gG(a);r.u();)this.a6(r.gD(),b)
return s.gm(a)}}
A.iZ.prototype={
$1(a){var s,r,q
t.C.a(a)
s=a.k2
if(s===$){if(a.Q===0){r=a.f
r=r==null?null:r.ge9()
q=r===!0}else q=!0
a.k2!==$&&A.aH()
s=a.k2=q}return s},
$S:18}
A.j_.prototype={
$1(a){var s=this
return t.C.a(a).bZ(s.a,s.b,s.d,s.c)},
$S:18}
A.iK.prototype={
$2$dimensions(a,b){var s,r,q=this,p=new A.e(new A.e(q.b,"ef"),a),o=q.a,n=o.az(0,J.a1(q.c,a),p)
o.Z(n,p,B.a7)
s=n.h(0,"ty")
r=q.d
if(!(a>=0&&a<r.length))return A.a(r,a)
if(!J.p(s,r[a])||n.h(0,"v")==null)o.n(p,"Invalid effect parameter")
return o.U(n.h(0,"v"),new A.e(p,"v"),b,A.h([],t.n))},
$1(a){return this.$2$dimensions(a,1)},
$S:28}
A.iL.prototype={
$2(a,b){var s,r=this.b.$1(a)
if(r.a!=null){s=r.q(0)
if(0>=s.length)return A.a(s,0)
s=s[0]!==b}else s=!0
if(s)this.a.n(new A.e(new A.e(new A.e(this.c,"ef"),a),"v"),"Unsupported effect parameter value")},
$S:8}
A.iI.prototype={
$1(a){return J.p(J.a1(a,"ind"),this.a)},
$S:9}
A.iJ.prototype={
$1(a){return J.p(J.a1(a,"ind"),this.a)},
$S:9}
A.iP.prototype={
$2(a,b){var s=this.a,r=this.c,q=s.U(this.b.h(0,a),new A.e(r,a),1,A.h([b],t.n))
if(q.a==null)s.n(new A.e(r,a),"Animated Inner Shadow")
s=q.q(0)
if(0>=s.length)return A.a(s,0)
return s[0]},
$S:31}
A.iS.prototype={
$5(c1,c2,c3,c4,c5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6=this,b7="Number exceeds float32 range",b8="Invalid path topology",b9=t.j,c0=!1
if(b9.b(c1)){s=J.B(c1)
if(s.gm(c1)===1)c0=s.ga_(c1) instanceof A.c8||t.f.b(s.ga_(c1))}if(c0)c1=J.lx(c1)
c0=c1 instanceof A.c8
if(c0){r=c1.a
q=c1.b
p=c1.c
o=c1.d}else{s=b6.b
n=s.az(0,c1,c2)
s.Z(n,c2,B.bm)
r=n.h(0,"c")
q=n.h(0,"v")
p=n.h(0,"i")
o=n.h(0,"o")}if(!A.bm(r))b6.b.n(new A.e(c2,"c"),"Expected closed flag")
s=b6.a
m=s.b
if(m==null){s.b=r
m=r}if(r!==m)s.c=!0
m=c2.a
l=m==null?null:m.b
if(A.o(l))m=s.c||s.a!=null
else m=!1
if(m){m=b6.c
k=m instanceof A.ca?b9.a(m.b):b9.a(J.a1(m,"k"))
j=s.a
if(j==null){m=J.ah(k)*2
i=s.a=new Uint8Array(m)
s=s.b
s.toString
h=s?1:2
for(g=0;g<l;++g){s=g*2
if(!(s<m))return A.a(i,s)
i[s]=h}if(c2.b==="e"){s=l*2
if(!(s>=0&&s<m))return A.a(i,s)
i[s]=h}j=i}s=c2.b==="e"?1:0
s=l*2+s
m=r?1:2
j.$flags&2&&A.d(j)
if(!(s>=0&&s<j.length))return A.a(j,s)
j[s]=m}if(c0&&c1.z>=0){f=c1.z
b9=b6.b
e=b9.cs(c2,c3,f*6,c5)
c0=c1.e
c0.toString
s=c1.r
s.toString
d=c1.x
c=c1.f
b=c1.w
a=c1.y
for(m=c0.length,a0=s.length,a1=d.length,a2=0;a2<f;++a2){a3=a2*2
a4=c4+a2*6
a5=c+a3
if(!(a5<m))return A.a(c0,a5)
a6=c0[a5];++a5
if(!(a5<m))return A.a(c0,a5)
a7=c0[a5]
a5=b+a3
if(!(a5<a0))return A.a(s,a5)
a8=s[a5];++a5
if(!(a5<a0))return A.a(s,a5)
a9=s[a5]
a5=a+a3
if(!(a5<a1))return A.a(d,a5)
b0=d[a5];++a5
if(!(a5<a1))return A.a(d,a5)
b1=d[a5]
if(!isFinite(a6)||!isFinite(a7)||!isFinite(a8)||!isFinite(a9)||!isFinite(b0)||!isFinite(b1))b9.n(c2,b7)
e.$flags&2&&A.d(e)
a5=e.length
if(!(a4>=0&&a4<a5))return A.a(e,a4)
e[a4]=a6
b2=a4+1
if(!(b2<a5))return A.a(e,b2)
e[b2]=a7
b2=a4+2
if(!(b2<a5))return A.a(e,b2)
e[b2]=a8
b2=a4+3
if(!(b2<a5))return A.a(e,b2)
e[b2]=a9
b2=a4+4
if(!(b2<a5))return A.a(e,b2)
e[b2]=b0
b2=a4+5
if(!(b2<a5))return A.a(e,b2)
e[b2]=b1}return e}if(q instanceof A.aJ&&p instanceof A.aJ&&o instanceof A.aJ){f=q.c
if(f!==p.c||f!==o.c)b6.b.n(c2,b8)
b9=b6.b
e=b9.cs(c2,c3,f*6,c5)
b3=q.a
b4=p.a
d=o.a
c=q.b
b=p.b
a=o.b
for(c0=b3.length,s=b4.length,m=d.length,a2=0;a2<f;++a2){a3=a2*2
a4=c4+a2*6
a0=c+a3
if(!(a0<c0))return A.a(b3,a0)
a6=b3[a0];++a0
if(!(a0<c0))return A.a(b3,a0)
a7=b3[a0]
a0=b+a3
if(!(a0<s))return A.a(b4,a0)
a8=b4[a0];++a0
if(!(a0<s))return A.a(b4,a0)
a9=b4[a0]
a0=a+a3
if(!(a0<m))return A.a(d,a0)
b0=d[a0];++a0
if(!(a0<m))return A.a(d,a0)
b1=d[a0]
if(!isFinite(a6)||!isFinite(a7)||!isFinite(a8)||!isFinite(a9)||!isFinite(b0)||!isFinite(b1))b9.n(c2,b7)
e.$flags&2&&A.d(e)
a0=e.length
if(!(a4>=0&&a4<a0))return A.a(e,a4)
e[a4]=a6
a1=a4+1
if(!(a1<a0))return A.a(e,a1)
e[a1]=a7
a1=a4+2
if(!(a1<a0))return A.a(e,a1)
e[a1]=a8
a1=a4+3
if(!(a1<a0))return A.a(e,a1)
e[a1]=a9
a1=a4+4
if(!(a1<a0))return A.a(e,a1)
e[a1]=b0
a1=a4+5
if(!(a1<a0))return A.a(e,a1)
e[a1]=b1}return e}c0=!0
if(b9.b(q))if(b9.b(p))if(b9.b(o)){b9=J.B(q)
b9=b9.gm(q)!==J.ah(p)||b9.gm(q)!==J.ah(o)}else b9=c0
else b9=c0
else b9=c0
if(b9)b6.b.n(c2,b8)
b9=J.B(q)
c0=b6.b
e=c0.cs(c2,c3,b9.gm(q)*6,c5)
b5=new A.iT(c0,c2,e)
for(a2=0;a2<b9.gm(q);++a2){a4=c4+a2*6
b5.$2(b9.h(q,a2),a4)
b5.$2(J.a1(p,a2),a4+2)
b5.$2(J.a1(o,a2),a4+4)}return e},
$S:19}
A.iT.prototype={
$2(a,b){var s,r,q,p,o,n,m=this
if(!t.j.b(a)||J.ah(a)!==2)m.a.n(m.b,"Expected 2D path point")
s=m.c
r=m.a
q=J.B(a)
p=m.b
o=r.bW(q.h(a,0),p)
s.$flags&2&&A.d(s)
n=s.length
if(!(b>=0&&b<n))return A.a(s,b)
s[b]=o
o=b+1
p=r.bW(q.h(a,1),p)
if(!(o<n))return A.a(s,o)
s[o]=p},
$S:33}
A.iR.prototype={
$0(){return!this.a.c},
$S:10}
A.iU.prototype={
$1(a){return this.a.bW(a,this.b)},
$S:17}
A.iQ.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j=this,i=t.u
for(s=J.bo(i.a(a)),r=j.a,q=j.c,p=j.b,o=j.d,n=t.t,m=t.o,l=t.j;s.u();){k=s.gD()
if(!p.j(0,k))continue
r.aq(1,q)
if(k instanceof A.L)B.a.j(o,k)
if(k instanceof A.M){k=k.a
j.$1(l.b(k)?i.a(k):A.h([n.a(k)],m))}}},
$S:11}
A.iV.prototype={
$0(){return this.a.bL(this.b,this.c,3,B.A,!0)},
$S:20}
A.iN.prototype={
$1(a){return t.kx.a(a).a},
$S:38}
A.iO.prototype={
$1(a){t.t.a(a)
return!(a instanceof A.M)||a.gkz()},
$S:3}
A.iX.prototype={
$1(a){var s,r,q,p,o
t.u.a(a)
for(s=this.a,r=0;r<a.length;++r){q=a[r]
if(q instanceof A.L){p=q.a
while(p instanceof A.L)p=p.a
B.a.k(a,r,p)
q=p}o=s.b
if(o===s)A.k(A.u(""))
o.$1(q)}},
$S:11}
A.iW.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.t.a(a)
if(!h.a.j(0,a))return
A:{s=a instanceof A.M
r=s?a:null
if(s){s=h.b
r.er(s.a7())
q=t.p
p=r.b
o=t.j.b(p)
n=t.R
m=0
for(;;){if(!(m<(o?p.length:1)))break
if(o){n.a(p)
if(!(m<p.length))return A.a(p,m)
l=p[m]}else{q.a(p)
l=p}if(l instanceof A.ap){k=s.b
if(k===s)A.k(A.u(""))
l.er(k)}else if(l instanceof A.M){k=s.b
if(k===s)A.k(A.u(""))
k.$1(l)}++m}break A}s=a instanceof A.aQ
j=s?a:null
if(s){h.c.$1(j.a)
break A}s=a instanceof A.b0
i=s?a:null
if(s)h.c.$1(i.a.a)}},
$S:40}
A.iM.prototype={
$5(a,b,c,d,e){var s,r,q,p,o,n,m=this
if(t.j.b(a)){s=J.B(a)
r=m.b*4
s=s.gm(a)<r||(s.gm(a)-r&1)===1}else s=!0
if(s)m.a.n(b,"Invalid gradient stops")
s=m.a
r=J.B(a)
q=s.cs(b,c,r.gm(a),e)
for(p=0;p<r.gm(a);++p){o=d+p
n=s.aI(r.h(a,p),b,p)
q.$flags&2&&A.d(q)
if(!(o>=0&&o<q.length))return A.a(q,o)
q[o]=n}A.o2(q,d,m.b)
return q},
$S:19}
A.iH.prototype={
$0(){var s,r=this.b,q=r.go,p=this.c*4
if(q==null||q.length<p){s=Math.max(64,p)
q=r.go=new Float32Array(s)}else B.e.aw(q,0,p,0)
return this.a.a=q},
$S:21}
A.iY.prototype={
$1(a){return!J.p(a,0)},
$S:9}
A.j3.prototype={
dK(a,b,c,d,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
t.ez.a(d)
t.ja.a(a0)
s=t.P
if(s.b(a)){r=a.h(0,"x")
if(typeof r=="string"&&r.length!==0){if(a1){q=$.mF()
q=q.b.test(r)}else q=!1
if(q)return
for(q=d.length,p=c,o=0;o<q;++o){n=d[o]
p=A.o(n)?new A.e(p,n):new A.e(p,A.E(n))}if(e.jo(a,r,b,p,a0==null?new A.b4(t.gF):a0))return}for(q=a.gao(),q=q.gG(q),m=e.a.b.e===B.p,l=t.j,k=t.jv;q.u();){j=q.gD()
if(j!=="k")i=m&&d.length===0&&B.a9.aj(0,j)
else i=!0
if(i)continue
h=a.h(0,j)
if(!s.b(h))i=!l.b(h)||k.b(h)
else i=!1
if(i)continue
B.a.j(d,j)
e.dK(h,b,c,d,a0,j==="ks"&&J.p(a.h(0,"ty"),"sh"))
if(0>=d.length)return A.a(d,-1)
d.pop()}}else{q=t.j
if(q.b(a)&&!t.jv.b(a)){g=e.a.b.e===B.p&&d.length===1&&B.a.gal(d)==="ef"
for(m=J.B(a),l=t.jv,f=0;f<m.gm(a);++f){h=m.h(a,f)
if(g&&s.b(h)&&A.o(h.h(0,"ty"))&&A.o1(h)==null)continue
if(!s.b(h))k=!q.b(h)||l.b(h)
else k=!1
if(k)continue
B.a.j(d,f)
e.fZ(h,b,c,d,a0)
if(0>=d.length)return A.a(d,-1)
d.pop()}}}},
jR(a,b,c,d){return this.dK(a,b,c,d,null,!1)},
fZ(a,b,c,d,e){return this.dK(a,b,c,d,e,!1)},
jo(a,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=null
t.P.a(a)
t.in.a(a3)
if(!a3.j(0,a))c.a.n(a2,"Cyclic expression reference")
try{i=$.oO()
if(i.b.test(a0)){a.J(0,"x")
return!0}s=new A.e(a2,"x")
r=$.oM().hs(a0)
if(r==null)c.a.n(s,"Unsupported expression syntax")
q=a1
p=null
i=$.mG()
h=r.b
if(1>=h.length)return A.a(h,1)
h=h[1]
h.toString
h=i.h1(0,h)
h=new A.dd(h.a,h.b,h.c)
i=t.j
g=t.lu
f=c.a
while(h.u()){e=h.d
o=e==null?g.a(e):e
d=o.b
if(1>=d.length)return A.a(d,1)
d=d[1]
d.toString
n=d
d=$.oN()
m=d.b.test(n)?B.z.bR('"'+n+'"',b):n
p=c.dG(q,"nm",A.E(m))
if(p==null)f.n(s,"Missing/ambiguous content reference")
q=i.a(i.b(p.h(0,"it"))?p.h(0,"it"):B.a2)}l=null
i=r.b
if(2>=i.length)return A.a(i,2)
switch(i[2]){case"transform.scale":i=c.dG(q,"ty","tr")
l=i==null?b:i.h(0,"s")
break
case"transform.rotation":i=c.dG(q,"ty","tr")
l=i==null?b:i.h(0,"r")
break
default:i=p
l=i==null?b:i.h(0,"o")
break}k=l
j=f.az(0,k,s)
if(j===a){a.J(0,"x")
return!0}c.fZ(j,a1,s,A.h([],t.G),a3)
a.l(0)
a.ai(0,j)
return!1}finally{a3.J(0,a)}},
dG(a,b,c){var s,r,q,p
for(s=J.bo(a),r=t.P,q=null;s.u();){p=s.gD()
if(!r.b(p)||!J.p(p.h(0,b),c))continue
if(q!=null)return null
q=p}return q}}
A.k2.prototype={
es(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(a instanceof A.ca)return h.a.dn(a,b)
m=h.a
s=m.az(0,a,b)
l=h.d
k=l.h(0,s)
if(k!=null)return k
j=s.h(0,"x")
r=typeof j=="string"?$.mF().hs(j):null
if(r==null){m=m.dn(s,b)
l.k(0,s,m)
return m}q=new A.e(b,"x")
m.Z(s,b,B.a8)
if(s.h(0,"a")!=null&&!J.p(s.h(0,"a"),0)&&!J.p(s.h(0,"a"),1))m.n(new A.e(b,"a"),"Invalid animated flag")
i=h.e
if(!i.j(0,s))m.n(q,"Cyclic path reference")
try{p=null
o=null
n=h.jC(r,q)
p=n.a
o=n.b
m=h.es(p,o)
l.k(0,s,m)
return m}finally{i.J(0,s)}},
jC(a,b){var s,r,q,p,o,n,m,l,k,j=this,i=a.b
if(1>=i.length)return A.a(i,1)
s=i[1]
s.toString
r=j.fg(j.b,s,j.c,b,"layer")
q=r.a
if(!J.p(q.h(0,"ty"),4))j.a.n(b,"VectorPath reference needs a shape layer")
p=q.h(0,"shapes")
o=new A.e(r.b,"shapes")
s=$.mG()
if(2>=i.length)return A.a(i,2)
i=i[2]
i.toString
i=s.h1(0,i)
i=new A.dd(i.a,i.b,i.c)
s=t.lu
while(i.u()){n=i.d
m=(n==null?s.a(n):n).b
if(1>=m.length)return A.a(m,1)
m=m[1]
m.toString
l=j.fg(p,m,o,b,"content")
q=l.a
o=l.b
p=J.p(q.h(0,"ty"),"gr")?q.h(0,"it"):null
if(p!=null)o=new A.e(o,"it")}k=q.h(0,"ks")
if(!J.p(q.h(0,"ty"),"sh")||!t.P.b(k))j.a.n(b,"VectorPath reference needs a B\xe9zier path")
return new A.D(k,new A.e(o,"ks"))},
fg(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(t.j.b(a)){for(s=J.B(a),r=t.P,q=this.a,p="Ambiguous "+e+" reference: "+b,o=null,n=0,m=0;m<s.gm(a);++m){l=s.h(a,m)
if(r.b(l)&&J.p(l.h(0,"nm"),b)){if(o!=null)q.n(d,p)
n=m
o=l}}if(o!=null)return new A.D(o,new A.e(c,n))}this.a.n(d,"Missing "+e+" reference: "+b)}}
A.j4.prototype={
ku(a){var s,r,q,p,o,n,m=this,l=m.dx,k=l.length,j=k-1
if(0>=k)return A.a(l,0)
if(!(a<l[0])){if(!(j>=0))return A.a(l,j)
s=a>=l[j]}else s=!0
if(s)return-1
r=m.fx
if(r<j&&a>=l[r]&&a<l[r+1])return r
s=r+1
q=!1
if(s<j)if(a>=l[s]){q=r+2
if(!(q<k))return A.a(l,q)
q=a<l[q]}if(q)return m.fx=s
p=j-1
for(o=0;o<=p;){n=o+p>>>1
if(!(n<k))return A.a(l,n)
if(a<l[n])p=n-1
else{o=n+1
if(!(o<k))return A.a(l,o)
if(!(a>=l[o]))return m.fx=n}}return-1},
ci(b1,b2,b3,b4,b5,b6,b7,b8,b9,c0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=this,a9=b1*6,b0=b9.b
if(!(b1>=0&&b1<b0.length))return A.a(b0,b1)
if(b0[b1]===b9.c)return a9
s=b9.a
b0=a8.b
if(!(b1<b0.length))return A.a(b0,b1)
r=b0[b1]
if(r<0){q=b8
p=b7
o=b6
n=b5
m=b4
l=b3}else{k=a8.ci(r,b2,b3,b4,b5,b6,b7,b8,b9,c0)
b0=s.length
if(!(k>=0&&k<b0))return A.a(s,k)
l=s[k]
j=k+1
if(!(j<b0))return A.a(s,j)
m=s[j]
j=k+2
if(!(j<b0))return A.a(s,j)
n=s[j]
j=k+3
if(!(j<b0))return A.a(s,j)
o=s[j]
j=k+4
if(!(j<b0))return A.a(s,j)
p=s[j]
j=k+5
if(!(j<b0))return A.a(s,j)
q=s[j]}b0=a8.c
if(!(b1<b0.length))return A.a(b0,b1)
i=b0[b1]
if((i&1)!==0){b0=a8.e
j=a9+4
h=a9+5
g=a9+1
f=a9+2
e=a9+3
d=s.$flags|0
c=b0.length
if((i&4)!==0){if(!(j>=0&&j<c))return A.a(b0,j)
b=b0[j]
if(!(h>=0&&h<c))return A.a(b0,h)
a=b0[h]
d&2&&A.d(s)
b0=s.length
if(!(a9>=0&&a9<b0))return A.a(s,a9)
s[a9]=l
if(!(g>=0&&g<b0))return A.a(s,g)
s[g]=m
if(!(f>=0&&f<b0))return A.a(s,f)
s[f]=n
if(!(e>=0&&e<b0))return A.a(s,e)
s[e]=o
if(!(j<b0))return A.a(s,j)
s[j]=p+l*b+n*a
if(!(h<b0))return A.a(s,h)
s[h]=q+m*b+o*a}else{if(!(a9>=0&&a9<c))return A.a(b0,a9)
a0=b0[a9]
if(!(g>=0&&g<c))return A.a(b0,g)
a1=b0[g]
if(!(f>=0&&f<c))return A.a(b0,f)
a2=b0[f]
if(!(e>=0&&e<c))return A.a(b0,e)
a3=b0[e]
if(!(j>=0&&j<c))return A.a(b0,j)
a4=b0[j]
if(!(h>=0&&h<c))return A.a(b0,h)
a5=b0[h]
d&2&&A.d(s)
b0=s.length
if(!(a9<b0))return A.a(s,a9)
s[a9]=l*a0+n*a1
if(!(g<b0))return A.a(s,g)
s[g]=m*a0+o*a1
if(!(f<b0))return A.a(s,f)
s[f]=l*a2+n*a3
if(!(e<b0))return A.a(s,e)
s[e]=m*a2+o*a3
if(!(j<b0))return A.a(s,j)
s[j]=l*a4+n*a5+p
if(!(h<b0))return A.a(s,h)
s[h]=m*a4+o*a5+q}}else{b0=a8.d
if(!(b1<b0.length))return A.a(b0,b1)
a6=b0[b1]
if(a6===0)a7=b2
else{b0=a8.r
j=a6*2
h=b0.length
if(!(j<h))return A.a(b0,j)
g=b0[j];++j
if(!(j<h))return A.a(b0,j)
a7=b2*g+b0[j]}b0=a8.f
if(!(b1<b0.length))return A.a(b0,b1)
b0=b0[b1]
b0.toString
A.bx(b0,a7,l,m,n,o,p,q,c0)
b0=c0[0]
s.$flags&2&&A.d(s)
j=s.length
if(!(a9>=0&&a9<j))return A.a(s,a9)
s[a9]=b0
b0=a9+1
h=c0[1]
if(!(b0<j))return A.a(s,b0)
s[b0]=h
h=a9+2
b0=c0[2]
if(!(h<j))return A.a(s,h)
s[h]=b0
b0=a9+3
h=c0[3]
if(!(b0<j))return A.a(s,b0)
s[b0]=h
h=a9+4
b0=c0[4]
if(!(h<j))return A.a(s,h)
s[h]=b0
b0=a9+5
h=c0[5]
if(!(b0<j))return A.a(s,b0)
s[b0]=h}b0=b9.b
j=b9.c
b0.$flags&2&&A.d(b0)
if(!(b1<b0.length))return A.a(b0,b1)
b0[b1]=j
return a9}}
A.j6.prototype={
$2(a,b){var s,r
if(Math.abs(a-1)<1e-12&&Math.abs(b)<1e-12)return 0
s=this.a
r=s.length/2|0
if(r>=65535)return-1
B.a.j(s,a)
B.a.j(s,b)
return r},
$S:42}
A.j7.prototype={
$8(a,b,c,d,e,f,g,h){var s,r,q,p=this,o=Math.abs(c-1)<1e-12
if(o&&Math.abs(d)<1e-12&&Math.abs(e)<1e-12&&Math.abs(f-1)<1e-12&&Math.abs(g)<1e-12&&Math.abs(h)<1e-12)return a
s=o&&Math.abs(d)<1e-12&&Math.abs(e)<1e-12&&Math.abs(f-1)<1e-12
o=p.a
r=o.length
B.a.j(o,a)
q=b?3:1
if(s)q|=4
B.a.j(p.b,q)
B.a.j(p.c,0)
o=p.d
B.a.j(o,c)
B.a.j(o,d)
B.a.j(o,e)
B.a.j(o,f)
B.a.j(o,g)
B.a.j(o,h)
B.a.j(p.e,null)
return r},
$S:43}
A.j5.prototype={
$3(a,b,c){var s=this,r=s.a,q=r.length
B.a.j(r,a)
r=(b.y&2)!==0?4:0
B.a.j(s.b,r)
B.a.j(s.c,c)
r=s.d
B.a.j(r,1)
B.a.j(r,0)
B.a.j(r,0)
B.a.j(r,1)
B.a.j(r,0)
B.a.j(r,0)
B.a.j(s.e,b)
return q},
$S:44}
A.jd.prototype={
$2(a,b){A.bx(a,0,1,0,0,1,0,0,b)},
$S:45}
A.jc.prototype={
$5(a,b,c,d,e){var s=this.a,r=s.length
B.a.j(s,a)
s=this.b
B.a.j(s,b)
B.a.j(s,c)
B.a.j(s,d)
B.a.j(s,e)
return r},
$S:46}
A.je.prototype={
$2(a,b){B.a.k(this.a,a*4+1,b)},
$S:8}
A.j8.prototype={
$8(c8,c9,d0,d1,d2,d3,d4,d5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this,b6=b5.a,b7=b5.b,b8=b5.c,b9=b5.d,c0=b5.e,c1=b5.f,c2=new A.jb(new A.a_(t.f8),c9,b6,b7,b8,b9,c0,c1,d1),c3=b5.w,c4=b5.y,c5=b5.z,c6=new A.j9(b5.r,c3,b8,c0,b6,b7,b9,c1,d1,b5.x,c4,c5),c7=c8.x
for(s=c7.length-1,b6=b5.dy,b7=b5.fr,b8=b5.fx,b9=d4<16,c0=b5.cy,c1=b5.ay,r=b5.ch,q=b5.CW,p=b5.cx,o=d4+1,n=d4<<1,m=b5.db,l=b5.dx,k=b5.ax,j=b5.Q,i=b5.as,h=b5.at;s>=0;--s){if(!(s<c7.length))return A.a(c7,s)
g=c7[s]
f=!0
if(!g.e)if(!g.ch)f=g.b==null&&g.f==null
if(f)continue
e=c5.length
d=g.ay==null&&!g.ge6()&&g.Q===0&&g.as==null&&g.at==null
if(d&&g.f==null&&g.b!=null){f=g.a
c=f.e
b=255
if((f.y&32)===0){a=c.a==null
if(!a){f=c.q(0)
if(0>=f.length)return A.a(f,0)
b=B.c.I(B.d.C(A.aR(f[0])*255/100),0,255)
if(b===0)continue}}else a=!1
a0=j.length
f=g.c
B.a.j(j,f)
a1=g.d
B.a.j(i,a1)
B.a.j(h,a?c:null)
a2=c3.$5(0,a0,0,b,a?1:0)
a3=c2.$1(g)
a4=c5.length
a5=g.b
a5.toString
c6.$12(a5,a3,!1,1,0,0,1,0,0,1,0,d0&&g.gbX())
a5=c5.length
if(a5===a4){if(0>=a5)return A.a(c5,-1)
c5.pop()
B.a.sm(k,k.length-4)
if(0>=j.length)return A.a(j,-1)
j.pop()
if(0>=i.length)return A.a(i,-1)
i.pop()
if(0>=h.length)return A.a(h,-1)
h.pop()
continue}c4.$2(a2,a5)
if(d5){B.a.j(c1,f)
B.a.j(r,a1)
B.a.j(q,e)
B.a.j(p,c5.length)}continue}a6=g.f
if(d&&a6!=null&&g.b==null&&b9&&g.x==null&&g.w!==0&&!a6.ge9()&&g.ghu()){a7=1/g.w
a8=d2*a7
f=g.r
a9=(d3-f)*a7
b0=c0.$2(a8,a9)
if(b0>=0){a1=g.a
c=a1.e
b=255
if((a1.y&32)===0){a=c.a==null
if(!a){a1=c.q(0)
if(0>=a1.length)return A.a(a1,0)
b=B.c.I(B.d.C(A.aR(a1[0])*255/100),0,255)
if(b===0)continue}}else a=!1
a3=c2.$1(g)
b1=m.length
a1=g.c
B.a.j(l,a1)
a5=g.d
B.a.j(l,a5)
B.a.j(l,f)
B.a.j(l,a7)
f=a6.c
f===$&&A.I()
B.a.j(l,f)
f=a6.d
f===$&&A.I()
B.a.j(l,f)
B.a.j(m,a?c:null)
f=a?1:0
b2=c3.$5(5,b1,0,a3,(b<<8|n|f)>>>0)
b3=c5.length
b5.$8(a6,a3,d0&&g.gbX(),b0,a8,a9,o,!1)
f=c5.length
if(f===b3){if(0>=f)return A.a(c5,-1)
c5.pop()
B.a.sm(k,k.length-4)
B.a.sm(l,l.length-6)
if(0>=m.length)return A.a(m,-1)
m.pop()
continue}c3.$5(6,d4,0,0,0)
c4.$2(b2,c5.length)
if(d5){B.a.j(c1,a1)
B.a.j(r,a5)
B.a.j(q,e)
B.a.j(p,c5.length)}continue}}b4=b6.length
B.a.j(b6,g)
B.a.j(b7,c8)
B.a.j(b8,c9)
c3.$5(4,b4,0,0,0)
if(d5){B.a.j(c1,g.c)
B.a.j(r,g.d)
B.a.j(q,e)
B.a.j(p,c5.length)}}},
$S:47}
A.jb.prototype={
$1(b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1=this,b2=b1.a,b3=b2.h(0,b4)
if(b3!=null)return b3
if(!b4.ge7()){s=b1.b
b2.k(0,b4,s)
return s}r=b1.b
s=r!==-1
if(s){q=b1.c
if(!(r>=0&&r<q.length))return A.a(q,r)
p=(q[r]&2)!==0}else p=!0
if(b4.gbX()&&p){o=A.h([],t.E)
for(n=b4;n!=null;n=n.db)B.a.j(o,n)
if(s){m=r*6
s=b1.d
q=s.length
if(!(m>=0&&m<q))return A.a(s,m)
l=s[m]
k=m+1
if(!(k<q))return A.a(s,k)
j=s[k]
k=m+2
if(!(k<q))return A.a(s,k)
i=s[k]
k=m+3
if(!(k<q))return A.a(s,k)
h=s[k]
k=m+4
if(!(k<q))return A.a(s,k)
g=s[k]
k=m+5
if(!(k<q))return A.a(s,k)
f=s[k]}else{l=1
j=0
i=0
h=1
g=0
f=0}for(e=o.length-1,s=b1.e;e>=0;--e){if(!(e<o.length))return A.a(o,e)
d=o[e].a
if((d.y&8)===0){A.bx(d,0,l,j,i,h,g,f,s)
l=s[0]
j=s[1]
i=s[2]
h=s[3]
g=s[4]
f=s[5]}}s=b1.f.$8(-1,!0,l,j,i,h,g,f)
b2.k(0,b4,s)
return s}s=b4.db
r=s==null?r:b1.$1(s)
d=b4.a
s=d.y
if((s&8)!==0){b2.k(0,b4,r)
return r}if((s&1)!==0){s=b1.e
b1.r.$2(d,s)
q=r!==-1
if(q){k=b1.c
if(r>>>0!==r||r>=k.length)return A.a(k,r)
c=(k[r]&2)!==0}else c=!0
if(c&&q){m=r*6
q=b1.d
k=q.length
if(!(m>=0&&m<k))return A.a(q,m)
b=q[m]
a=m+1
if(!(a<k))return A.a(q,a)
a0=q[a]
a=m+2
if(!(a<k))return A.a(q,a)
a1=q[a]
a=m+3
if(!(a<k))return A.a(q,a)
a2=q[a]
a=m+4
if(!(a<k))return A.a(q,a)
a3=q[a]
a=m+5
if(!(a<k))return A.a(q,a)
a4=q[a]
a5=s[0]
a6=s[1]
a7=s[2]
a8=s[3]
a9=s[4]
b0=s[5]
s=b1.f.$8(-1,!0,b*a5+a1*a6,a0*a5+a2*a6,b*a7+a1*a8,a0*a7+a2*a8,b*a9+a1*b0+a3,a0*a9+a2*b0+a4)
b2.k(0,b4,s)
return s}s=b1.f.$8(r,c,s[0],s[1],s[2],s[3],s[4],s[5])
b2.k(0,b4,s)
return s}s=b1.w.$3(r,d,b1.x)
b2.k(0,b4,s)
return s},
$S:48}
A.j9.prototype={
$12(a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5={},a6=a9.c,a7=a6.y,a8=-1
if((a7&32)===0){s=a6.e
if(s.a!=null){s=s.q(0)
if(0>=s.length)return A.a(s,0)
r=A.aR(s[0])
if(r<=0)return
q=b8*(r/100)
p=b9}else{o=a4.a
n=o.length
B.a.j(o,s)
a8=a4.b.$5(1,n,0,b9,0)
p=b9+1
q=b8}}else{p=b9
q=b8}a5.a=b0
a5.b=b1
a5.c=b2
a5.d=b3
a5.e=b4
a5.f=b5
a5.r=b6
a5.w=b7
m=c0&&(a7&1)!==0
if((a7&8)===0)if((a7&1)!==0){a7=a4.c
if(b1){A.bx(a6,0,b2,b3,b4,b5,b6,b7,a7)
a5.c=a7[0]
a5.d=a7[1]
a5.e=a7[2]
a5.f=a7[3]
a5.r=a7[4]
a5.w=a7[5]}else{a4.d.$2(a6,a7)
a5.c=a7[0]
a5.d=a7[1]
a5.e=a7[2]
a5.f=a7[3]
a5.r=a7[4]
a5.w=a7[5]
a5.b=!0}}else{if(b1){a7=b0!==-1
if(a7){s=a4.e
if(!(b0>=0&&b0<s.length))return A.a(s,b0)
l=(s[b0]&2)!==0}else l=!0
a7=l&&a7
s=a4.r
if(a7){k=b0*6
a7=a4.f
o=a7.length
if(!(k>=0&&k<o))return A.a(a7,k)
j=a7[k]
i=k+1
if(!(i<o))return A.a(a7,i)
h=a7[i]
i=k+2
if(!(i<o))return A.a(a7,i)
g=a7[i]
i=k+3
if(!(i<o))return A.a(a7,i)
f=a7[i]
i=k+4
if(!(i<o))return A.a(a7,i)
e=a7[i]
i=k+5
if(!(i<o))return A.a(a7,i)
d=s.$8(-1,!0,j*b2+g*b3,h*b2+f*b3,j*b4+g*b5,h*b4+f*b5,j*b6+g*b7+e,h*b6+f*b7+a7[i])
a5.a=d
a7=d}else{d=s.$8(b0,l,b2,b3,b4,b5,b6,b7)
a5.a=d
a7=d}a5.b=!1
a5.c=1
a5.e=a5.d=0
a5.f=1
a5.w=a5.r=0}else a7=b0
a5.a=a4.w.$3(a7,a6,a4.x)}a5.x=-2
c=new A.ja(a5,a4.e,a4.f,a4.r)
b=a9.gc4()
for(a=b.length-1,a7=a4.y,s=a4.b,o=q*255;a>=0;--a){if(!(a<b.length))return A.a(b,a)
a0=b[a]
if(a0 instanceof A.M)a4.$12(a0,a5.a,a5.b,a5.c,a5.d,a5.e,a5.f,a5.r,a5.w,q,p,m)
else if(a0 instanceof A.ap){a1=B.c.I(B.d.W(o),0,255)
if(a1===0)continue
a2=a7.length
B.a.j(a7,a0)
a3=c.$0()
s.$5(3,a2,a3,a1,m?1:0)}}if(a8!==-1){s.$5(2,b9,0,0,0)
a4.z.$2(a8,a4.Q.length)}},
$S:49}
A.ja.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.a,d=e.x
if(d!==-2)return d
if(!e.b)return e.x=e.a
d=e.a
s=d!==-1
if(s){r=f.b
if(!(d>=0&&d<r.length))return A.a(r,d)
q=(r[d]&2)!==0}else q=!0
if(q&&s){p=d*6
d=f.c
s=d.length
if(!(p>=0&&p<s))return A.a(d,p)
o=d[p]
r=p+1
if(!(r<s))return A.a(d,r)
n=d[r]
r=p+2
if(!(r<s))return A.a(d,r)
m=d[r]
r=p+3
if(!(r<s))return A.a(d,r)
l=d[r]
r=p+4
if(!(r<s))return A.a(d,r)
k=d[r]
r=p+5
if(!(r<s))return A.a(d,r)
j=d[r]
r=e.c
d=e.d
s=e.e
i=e.f
h=e.r
g=e.w
return e.x=f.d.$8(-1,!0,o*r+m*d,n*r+l*d,o*s+m*i,n*s+l*i,o*h+m*g+k,n*h+l*g+j)}return e.x=f.d.$8(d,q,e.c,e.d,e.e,e.f,e.r,e.w)},
$S:1}
A.cK.prototype={
af(a,b,c){var s
A.rP(c,t.K,"T","_copy")
s=c.a(this.e.hC(c.a(a),c.i("0()").a(b)))
return s},
K(a){var s=t.A
s.a(a)
if(a.a!=null)return a
return this.af(a,new A.jt(a),s)},
c1(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null,d=f.c
if(d!=null){s=d.h(0,new A.D(b,B.B))
r=d.h(0,new A.D(b,B.w))
q=d.h(0,new A.D(b,B.L))
p=d.h(0,new A.D(b,B.r))
o=s==null
if(!o||r!=null||q!=null||p!=null){n=f.K(a.a)
m=f.K(o?a.b:s)
l=f.K(r==null?a.c:r)
k=f.K(q==null?a.d:q)
j=f.K(p==null?a.e:p)
if(!o||a.f==null)i=e
else{i=a.f
i.toString
i=f.K(i)}if(!o||a.r==null)o=e
else{o=a.r
o.toString
o=f.K(o)}h=a.w
h=h==null?e:f.K(h)
g=a.x
return A.hd(n,m,l,k,j,i,o,h,g==null?e:f.K(g))}}return(a.y&40)===40?$.bz():f.af(a,new A.ju(f,a),t.cl)},
cX(a){var s=this,r=t.t
r.a(a)
if(a instanceof A.M)return s.cU(a)
if(a instanceof A.L)return s.af(a,new A.jm(s,a),r)
if(a instanceof A.b0)return s.af(a,new A.jn(s,a),r)
if(a instanceof A.aQ)return s.af(a,new A.jo(s,a),r)
if(a instanceof A.bl)return s.af(a,new A.jp(s,a),r)
if(a instanceof A.am)return s.af(a,new A.jq(s,a),r)
if(a instanceof A.aE)return s.af(a,new A.jr(s,a),r)
if(a instanceof A.b_)return s.af(a,new A.js(s,a),r)
throw A.b(A.av("Unknown compiled geometry"))},
ke(a){var s=t.p
s.a(a)
if(a instanceof A.M)return this.cU(a)
if(a instanceof A.ap)return this.af(a,new A.jg(this,a),s)
throw A.b(A.av("Unknown compiled paint"))},
cU(a){return this.af(a,new A.ji(this,a),t.ct)},
hL(a,b){return this.af(a,new A.jh(this,a,b),t.iB)},
l5(a,b){return this.af(b,new A.jv(this,b),t.a9)},
k7(a){return this.af(a,new A.jf(this,a),t.oh)},
kK(a){var s=t.J
s.a(a)
return this.af(a,new A.jk(this,a),s)},
ef(a){var s=t.C
s.a(a)
return this.af(a,new A.jj(this,a),s)},
bE(a){return this.af(a,new A.jl(this,a),t.c)}}
A.jt.prototype={
$0(){var s=this.a
return new A.F(s.a,s.b,s.c,s.f)},
$S:20}
A.ju.prototype={
$0(){var s,r,q=null,p=this.a,o=this.b,n=p.K(o.a),m=p.K(o.b),l=p.K(o.c),k=p.K(o.d),j=p.K(o.e),i=o.f
i=i==null?q:p.K(i)
s=o.r
s=s==null?q:p.K(s)
r=o.w
r=r==null?q:p.K(r)
o=o.x
return A.hd(n,m,l,k,j,i,s,r,o==null?q:p.K(o))},
$S:55}
A.jm.prototype={
$0(){return new A.L(this.a.cX(this.b.a))},
$S:56}
A.jn.prototype={
$0(){var s=this.b
return new A.b0(this.a.l5(0,s.a),s.b)},
$S:57}
A.jo.prototype={
$0(){var s=this.b,r=s.a,q=A.Z(r),p=q.i("X<1,G>")
r=A.a4(new A.X(r,q.i("G(1)").a(this.a.gc5()),p),p.i("ae.E"))
r.$flags=1
return A.nu(r,s.b)},
$S:58}
A.jp.prototype={
$0(){var s=this.a,r=this.b
return new A.bl(t.eq.a(s.cX(r.b)),s.K(r.c))},
$S:59}
A.jq.prototype={
$0(){var s=this.b
return new A.am(this.a.K(s.c),s.d,s.e,s.f)},
$S:60}
A.jr.prototype={
$0(){var s=this.b,r=this.a
return new A.aE(s.b,s.c,r.K(s.d),r.K(s.e),r.K(s.f))},
$S:61}
A.js.prototype={
$0(){var s,r=this.b,q=this.a,p=q.K(r.d),o=q.K(r.e),n=q.K(r.f),m=q.K(r.r),l=q.K(r.w),k=r.x
k=k==null?null:q.K(k)
s=r.y
q=s==null?null:q.K(s)
return new A.b_(r.b,r.c,p,o,n,m,l,k,q)},
$S:62}
A.jg.prototype={
$0(){var s,r,q,p,o=null,n=this.b,m=n.gaT(),l=this.a,k=A.Z(m),j=k.i("X<1,G>")
m=A.a4(new A.X(m,k.i("G(1)").a(l.gc5()),j),j.i("ae.E"))
m.$flags=1
k=l.c
j=k==null
s=j?o:k.h(0,new A.D(n,B.n))
if(s==null){s=n.e
s=s==null?o:s.kX(l.b,n.b)}s=l.K(s==null?n.b:s)
r=j?o:k.h(0,new A.D(n,B.r))
r=l.K(r==null?n.c:r)
k=j?o:k.h(0,new A.D(n,B.D))
k=l.K(k==null?n.d:k)
j=n.f
q=n.w
q=q==null?o:l.hL(q,n)
p=n.x
l=p==null?o:l.k7(p)
return A.ma(m,s,r,k,(j&1)!==0,(j&2)!==0,j>>>2&3,j>>>4&3,n.r,n.e,l,q)},
$S:63}
A.ji.prototype={
$0(){var s,r,q,p=this.b,o=this.a,n=J.p3(p.gaT(),o.gc5(),t.t)
n=A.a4(n,n.$ti.i("ae.E"))
n.$flags=1
s=p.ghl()
r=A.Z(s)
q=r.i("X<1,bg>")
s=A.a4(new A.X(s,r.i("bg(1)").a(o.gkd()),q),q.i("ae.E"))
s.$flags=1
p=o.c1(p.c,p)
return new A.M(A.jK(n),A.jJ(s),p)},
$S:64}
A.jh.prototype={
$0(){var s,r,q,p,o=this.b,n=this.a,m=n.c
m=m==null?null:m.h(0,new A.D(this.c,B.x))
m=n.K(m==null?o.c:m)
s=n.K(o.d)
r=n.K(o.e)
q=o.f
q=q==null?null:n.K(q)
p=o.r
n=p==null?null:n.K(p)
return A.m6(o.a,m,s,r,o.w,q,n)},
$S:65}
A.jv.prototype={
$0(){var s=this.b,r=s.a,q=this.a,p=A.Z(r),o=p.i("X<1,G>")
r=A.a4(new A.X(r,p.i("G(1)").a(q.gc5()),o),o.i("ae.E"))
return A.nB(r,q.K(s.b),q.K(s.c),q.K(s.d),s.e)},
$S:66}
A.jf.prototype={
$0(){var s=this.b,r=s.a,q=this.a,p=A.Z(r),o=p.i("X<1,F>")
r=A.a4(new A.X(r,p.i("F(1)").a(q.gl2()),o),o.i("ae.E"))
return A.m4(r,q.K(s.b))},
$S:67}
A.jk.prototype={
$0(){var s=this.a,r=this.b,q=r.a,p=s.K(q.c),o=s.K(r.c),n=r.e
s=n==null?null:s.K(n)
return A.qk(new A.am(p,q.d,q.e,q.f),r.b,o,r.d,s)},
$S:68}
A.jj.prototype={
$0(){var s,r,q,p,o,n=null,m=this.a,l=this.b,k=m.c1(l.a,l),j=l.b
j=j==null?n:m.cU(j)
s=l.f
s=s==null?n:m.bE(s)
r=l.x
r=r==null?n:m.K(r)
q=l.z
if(q==null)q=n
else{p=A.Z(q)
o=p.i("X<1,aw>")
q=A.a4(new A.X(q,p.i("aw(1)").a(m.gkJ()),o),o.i("ae.E"))}p=l.at
p=p==null?n:new A.h_(m.K(p.a),m.K(l.at.b))
o=l.as
o=o==null?n:new A.h1(o.a,o.b,o.c)
r=A.m7(k,j,l.c,l.d,l.e,l.Q,s,p,o,q,l.y,l.r,l.w,r,l.ax)
k=l.db
r.db=k==null?n:m.ef(k)
r.cx=l.cx
r.CW=l.CW
r.ch=l.ch
return r},
$S:69}
A.jl.prototype={
$0(){var s,r,q,p=this.b,o=this.a,n=o.a,m=A.eD(n==null?p.b:n,B.t)
n=p.c
n===$&&A.I()
m.c=n
n=p.d
n===$&&A.I()
m.d=n
n=p.e
n===$&&A.I()
m.e=n
n=p.f
n===$&&A.I()
m.f=n
n=p.r
n===$&&A.I()
m.r=n
m.y=p.y
m.z=p.z
m.Q=p.Q
m.ax=p.ax
n=m.x
p=p.x
s=A.Z(p)
B.a.ai(n,new A.X(p,s.i("ab(1)").a(o.gkH()),s.i("X<1,ab>")))
for(r=0;r<p.length;++r){q=p[r].ay
if(q!=null){if(!(r<n.length))return A.a(n,r)
n[r].ay=o.ef(q)}}return m},
$S:70}
A.jw.prototype={
kv(){var s,r,q,p,o
for(s=this.b,r=s.length,q=s.$flags|0,p=0,o=1;o<r;++o){if(s[o]!==0)p=o
q&2&&A.d(s)
s[o]=p}return s},
b7(a,b){var s,r,q,p=this,o=p.c
if(a<o)a=o
if(a>=b)return
s=p.b
if(a+1===b){s.$flags&2&&A.d(s)
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a]=1}else B.aJ.aw(s,a,b,1)
if(a===p.c){r=s.length
for(;;){if(b<r){if(!(b>=0))return A.a(s,b)
q=s[b]!==0}else q=!1
if(!q)break;++b}p.c=b}},
hh(a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this
if(a4.c>=a9)return
s=new A.k1(a4,a6,a7)
for(r=a5.x,q=r.length,p=a7>0,o=a4.a,n=o<0,m=Math.abs(a6)<4294967296,l=Math.abs(o)<4294967296,k=0;k<r.length;r.length===q||(0,A.aa)(r),++k){j=r[k]
if(a4.c>=a9)return
if(j.CW)s.em(j.a,a8,a9,!0)
if(!j.e)i=j.b==null&&j.f==null
else i=!0
if(i)continue
h=s.cz(p?j.c:j.d)
g=s.cz(p?j.d:j.c)
f=Math.max(a8,h)
e=Math.min(a9,g)
if(f>=e)continue
if(f>a8)a4.b7(f,f+1)
if(e<a9)a4.b7(e,e+1)
if(a4.c>=e)continue
i=j.a
if(j.CW)s.N(i.e,f,e)
else s.hE(i,f,e)
if(a4.c>=e)continue
d=j.z
if(d!=null)for(i=d.length,c=0;c<d.length;d.length===i||(0,A.aa)(d),++c){b=d[c]
if(b.b==="n")continue
s.b6(b.a,f,e)
s.N(b.c,f,e)
s.N(b.e,f,e)}a=j.at
if(a!=null){s.N(a.a,f,e)
s.N(a.b,f,e)}a0=j.b
if(a0!=null){s.sjQ(null)
s.eu(a0,f,e)}a1=j.f
if(a1==null||a4.c>=e)continue
i=j.x
if(i!=null)s.N(i,f,e)
else{i=j.w
a2=!1
if(Math.abs(i)===1){a3=j.r
if(Math.abs(a3)<4294967296)a3=a3===(a3<0?Math.ceil(a3):Math.floor(a3))
else a3=!1
if(a3){if(l)a2=o===(n?Math.ceil(o):Math.floor(o))
else a2=!1
a2=a2&&m}}if(a2)a4.hh(a1,a6+a7*B.d.C(j.r),a7*B.d.C(i),f,e)
else a4.b7(f,e)}}}}
A.k1.prototype={
cz(a){var s,r,q,p=this,o=p.a,n=o.a,m=o.b.length
o=p.c>0
s=p.b
r=B.d.I(o?a+s-n:s-a-n,-1,m)
q=o?Math.max(0,B.d.bO(r)):Math.min(m,B.d.b3(r)+1)
for(;;){if(!(q>0&&p.fv(q-1,a)))break;--q}for(;;){if(!(q<m&&!p.fv(q,a)))break;++q}return q},
fv(a,b){var s=this.b,r=this.a.a
return this.c>0?r+a-s>=b:s-(r+a)<b},
N(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=a==null?null:a.b
if(g==null||h.a.c>=c)return
s=g.a
r=s.a
q=g.e
if(!(q>=0&&q<r.length))return A.a(r,q)
p=h.cz(r[q])
for(r=g.b-1,o=h.a,n=g.w,m=0;m<r;m=l,p=i){l=m+1
k=s.a
j=q+l
if(!(j<k.length))return A.a(k,j)
i=h.cz(k[j])
k=s.c
j=n+m
if(!(j>=0&&j<k.length))return A.a(k,j)
if((k[j]&1)!==0){if(i>=b&&i<c)o.b7(i,i+1)}else o.b7(Math.max(b,Math.min(p,i)),Math.min(c,Math.max(p,i)+1))
if(o.c>=c)return}},
em(a,b,c,d){var s=this,r=a.y
if((r&16)!==0)return
if(!d)s.N(a.e,b,c)
if((r&1)!==0)return
s.N(a.b,b,c)
s.N(a.f,b,c)
s.N(a.r,b,c)
s.N(a.c,b,c)
s.N(a.d,b,c)
s.N(a.a,b,c)
s.N(a.w,b,c)
s.N(a.x,b,c)},
hE(a,b,c){return this.em(a,b,c,!1)},
eu(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.a
if(c.c>=a0||a.gL())return
d.hE(a.c,b,a0)
s=a.b
r=t.p
q=t.j
p=q.b(s)
o=t.R
n=t.t
m=t.u
l=0
for(;;){if(!(l<(p?s.length:1)))break
A:{if(c.c>=a0)return
if(p){o.a(s)
if(!(l<s.length))return A.a(s,l)
k=s[l]}else{r.a(s)
k=s}if(k instanceof A.M)d.eu(k,b,a0)
else if(k.gL())break A
else if(k instanceof A.ap){d.N(k.b,b,a0)
d.N(k.c,b,a0)
d.N(k.d,b,a0)
j=k.w
if(j!=null){d.N(j.c,b,a0)
d.N(j.d,b,a0)
d.N(j.e,b,a0)
d.N(j.f,b,a0)
d.N(j.r,b,a0)}i=k.x
if(i!=null){d.N(i.b,b,a0)
for(h=i.a,g=h.length,f=0;f<h.length;h.length===g||(0,A.aa)(h),++f)d.N(h[f],b,a0)}e=0
for(;;){h=k.a
g=q.b(h)
if(!(e<(g?h.length:1)))break
if(g){m.a(h)
if(!(e<h.length))return A.a(h,e)
h=h[e]}else n.a(h)
d.b6(h,b,a0);++e}}else c.b7(b,a0)}++l}},
b6(a,b,c){var s,r,q,p,o,n,m=this,l=m.a
if(l.c>=c||a.gan())return
A:{if(a instanceof A.L){m.b6(a.a,b,c)
break A}if(a instanceof A.M){m.em(a.c,b,c,!0)
l=t.t
s=t.j
r=t.u
q=0
for(;;){p=a.a
if(!(q<(s.b(p)?J.ah(p):1)))break
p=a.a
m.b6(s.b(p)?J.a1(r.a(p),q):l.a(p),b,c);++q}break A}if(a instanceof A.aQ){for(l=B.a.gG(a.a);l.u();)m.b6(l.gD(),b,c)
break A}if(a instanceof A.b0){o=a.a
l=m.d
if(!(l==null?m.d=new A.b4(t.lH):l).j(0,o))return
m.N(o.b,b,c)
m.N(o.c,b,c)
m.N(o.d,b,c)
for(l=o.a,s=l.length,n=0;n<l.length;l.length===s||(0,A.aa)(l),++n)m.b6(l[n],b,c)
break A}if(a instanceof A.bl){m.N(a.c,b,c)
m.b6(a.b,b,c)
break A}if(a instanceof A.am){m.N(a.c,b,c)
break A}if(a instanceof A.aE){m.N(a.d,b,c)
m.N(a.e,b,c)
m.N(a.f,b,c)
break A}if(a instanceof A.b_){m.N(a.d,b,c)
m.N(a.e,b,c)
m.N(a.f,b,c)
m.N(a.r,b,c)
m.N(a.w,b,c)
m.N(a.x,b,c)
m.N(a.y,b,c)
break A}l.b7(b,c)}},
sjQ(a){this.d=t.et.a(a)}}
A.bV.prototype={
ge8(){var s,r=!1
if(this.w){s=this.f
if(s!=null)if(s.a!=null){r=s.q(0)
if(0>=r.length)return A.a(r,0)
r=r[0]!==0}else r=!0}return r},
kx(a,b,c){var s,r,q,p,o=this.f
if(o==null)o=null
else{o=o.q(a)
if(0>=o.length)return A.a(o,0)
o=o[0]}s=(o==null?0:o)*0.01
if(s===0)return null
if(s<=-1)r=-0.99
else r=s>=1?0.99:s
o=Math.atan2(c,b)
q=this.r
if(q==null)q=null
else{q=q.q(a)
if(0>=q.length)return A.a(q,0)
q=q[0]}p=o+(q==null?0:q)*3.141592653589793/180
return new A.D(Math.cos(p)*r,Math.sin(p)*r)}}
A.L.prototype={
gL(){return this.a.gL()},
gan(){return this.a.gan()},
av(a){return this.a.av(a)},
$iG:1}
A.b0.prototype={
gL(){return this.a.gL()},
gan(){return this.a.gL()},
av(a){var s=this.a.a,r=this.b
if(!(r<s.length))return A.a(s,r)
return s[r].av(a)},
$iG:1}
A.bv.prototype={
gL(){var s,r=this,q=r.f
if(q===$){s=r.b.a!=null&&r.c.a!=null&&r.d.a!=null&&B.a.b2(r.a,new A.kf())
r.f!==$&&A.aH()
q=r.f=s}return q}}
A.kf.prototype={
$1(a){return t.t.a(a).gan()},
$S:3}
A.dh.prototype={
gL(){var s,r=this,q=r.e
if(q===$){s=r.b.a!=null&&B.a.b2(r.a,new A.j0())
r.e!==$&&A.aH()
q=r.e=s}return q}}
A.j0.prototype={
$1(a){return t.A.a(a).a!=null},
$S:107}
A.h6.prototype={
k6(a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this.e.h(0,a1),b=c.a,a=c.b,a0=c.c
for(s=t.N,r=this.b,q=this.d,p=t.z,o=a2.e,n=b;n<a;++n){if(!(n>=0&&n<r.length))return A.a(r,n)
m=r[n]
l=m.a
k=l.b
j=o.h(0,l.a)
if(j==null)continue
i=A.a4(q,p)
h=m.b.a
g=h[1]
f=A.Z(g)
e=new A.cF(g,a0,null,f.i("cF<1>"))
e.i_(g,a0,null,f.c)
B.a.ai(i,e)
d=A.fw(i,!1,s)
d.$flags=3
i=h[3]
B.a.j(r,new A.D(new A.D(j,k),new A.dp([h[0],d,k,i])))}},
fA(a,b,c,d,e){var s,r
t.bF.a(c)
s=t.f.b(d)?d.h(0,"sid"):null
r=typeof s=="string"?s:null
B.a.j(this.b,new A.D(new A.D(a,b),new A.dp([e,c,b,r])))},
b9(a,b,c,d){return this.fA(a,b,c,d,null)},
c1(a,b){var s=this,r=t.f.b(b)?b:B.aH,q=A.cB(s.d,t.N)
s.b9(a,B.B,q,r.h(0,"p"))
s.b9(a,B.L,q,r.h(0,"r"))
s.b9(a,B.w,q,r.h(0,"s"))
s.b9(a,B.r,q,r.h(0,"o"))},
hA(a,b){var s,r,q,p,o,n,m=this
t.P.a(b)
s=A.a4(m.d,t.z)
if(!J.p(b.h(0,"ty"),1))s.push(typeof b.h(0,"nm")=="string"?A.E(b.h(0,"nm")):"")
r=A.cB(s,t.N)
if(a.w==null){s=a.e
if(s==null)q=a.b.a
else{s=s.b
q=s==null?null:s.a}s=b.h(0,"c")
if(q==null)p=null
else{p=q.length
if(0>=p)return A.a(q,0)
o=A.c1(q[0])
if(1>=p)return A.a(q,1)
n=A.c1(q[1])
if(2>=p)return A.a(q,2)
n=(o<<16|n<<8|A.c1(q[2]))>>>0
p=n}m.fA(a,B.n,r,s,p)}else m.b9(a,B.x,r,J.a1(b.h(0,"g"),"k"))
if(!J.p(b.h(0,"ty"),1))m.b9(a,B.r,r,b.h(0,"o"))
if((a.f&1)!==0)m.b9(a,B.D,r,b.h(0,"w"))},
jn(a,b){var s,r,q,p,o,n,m,l,k,j=new A.D(a,b),i=this.c,h=i.h(0,j)
if(h!=null)return h
s=A.h([],t.kk)
for(r=this.b,q=r.length,p=a.a.a,o=a.c,n=a.b,m=0;m<r.length;r.length===q||(0,A.aa)(r),++m){l=r[m]
k=l.b.a
if(k[2]!==b)continue
switch(p){case 0:k=k[3]===B.a.gal(n)
break
case 1:k=A.qt(n,k[1])
break
case 2:k=k[0]==o
break
case 3:k=!0
break
default:k=null}if(k)B.a.j(s,l.a)}if(s.length>4096)return s
if(i.a>=32)i.J(0,new A.aj(i,A.m(i).i("aj<1>")).ga_(0))
i.k(0,j,s)
return s},
h7(a,b){var s,r,q=b==null?null:b.a
if(q==null)q=B.t
s=this.jg(a.b.b)
r=this.a
r===$&&A.I()
return new A.cK(a,q,s,new A.a_(t.g)).bE(r)},
jg(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=null
t.gN.a(a1)
s=A.A(t.j7,t.A)
for(r=a1.length,q=t.r,p=0;p<r;++p){o=a1[p]
n=o.b
for(m=this.jn(o.a,n),l=m.length,k=o.d,j=o.c===B.K,i=n===B.x,h=n.a,g=a0,f=0;f<m.length;m.length===l||(0,A.aa)(m),++f){e=m[f]
if(i){d=q.a(e.a).w
d.toString
c=s.h(0,e)
if(c==null)c=d.c
s.k(0,e,A.r3(c,d.a,k))}else if(j){if(g==null){g=A.o8(o)
d=g}else d=g
s.k(0,e,d)}else{b=e.a
A:{if(b instanceof A.ab){d=b.a
break A}if(b instanceof A.M){d=b.c
break A}d=a0
break A}a=s.h(0,e)
if(a==null){switch(h){case 1:d=b instanceof A.ap?b.c:d.e
break
case 4:d=d.f==null?d.b:A.k(A.a2("Relative translation needs a combined position track",a0))
break
case 3:d=d.d
break
case 5:d=d.c
break
default:d=A.k(A.a2("Unsupported relative property: "+n.E(0),a0))}a=d}s.k(0,e,A.o3(a,new A.jW(k,o)))}}}return s}}
A.jW.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k
for(s=this.a,r=s.length,q=a.$flags|0,p=a.length,o=this.b.c===B.a3,n=0;n<r;++n){m=s[n]
l=b+n
if(o){if(!(l>=0&&l<p))return A.a(a,l)
k=a[l]+m}else{if(!(l>=0&&l<p))return A.a(a,l)
k=a[l]*m}q&2&&A.d(a)
if(!(l>=0&&l<p))return A.a(a,l)
a[l]=k
if(!isFinite(a[l]))throw A.b(A.a2("Relative value exceeds float32 range",null))}},
$S:22}
A.kD.prototype={
$1(a){var s,r,q,p,o,n,m=this
if(m.a){s=m.b.d
if(!(a<s.length))return A.a(s,a)
s=A.j(s[a])
s=A.h([B.c.O(s,16)/255,(B.c.O(s,8)&255)/255,(s&255)/255],t.n)}else{s=m.d
r=t.n
q=m.b.d
if(m.c){p=a*2
o=q.length
if(!(p<o))return A.a(q,p)
n=q[p];++p
if(!(p<o))return A.a(q,p)
r=A.h([n*s,q[p]*s],r)
s=r}else{if(!(a<q.length))return A.a(q,a)
s=A.h([q[a]*s],r)}}return s},
$S:73}
A.kw.prototype={
$2(a,b){var s,r,q,p
for(s=this.a,r=this.b,q=0;q<s;++q){p=b+4*q+1
B.e.T(a,p,p+3,r,3*q)}},
$S:22}
A.bl.prototype={
gL(){return this.b.gL()&&this.c.a!=null},
bP(a){return this.b.bP(a)},
bQ(a,b){this.b.bQ(a,b)
return!0},
jP(b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this
if(b5.f!=null)s=b5.b.gL()&&b5.c.a!=null||b5.w===b6
else s=!1
if(s){s=b5.f
s.toString
return s}b5.w=b6
r=b5.b
s=r instanceof A.am
if(s){q=r.c.q(b6)
b5.x=r.d
b5.y=r.f}else if(r instanceof A.aE){p=r.d.q(b6)
o=r.e.q(b6)
n=p.length
if(0>=n)return A.a(p,0)
m=p[0]
if(1>=n)return A.a(p,1)
l=p[1]
n=o.length
if(0>=n)return A.a(o,0)
k=o[0]/2
if(1>=n)return A.a(o,1)
j=o[1]/2
q=b5.d
if(q==null)q=b5.d=new Float32Array(24)
n=m+k
q.$flags&2&&A.d(q)
i=q.length
if(6>=i)return A.a(q,6)
q[6]=n
q[0]=n
n=m-k
if(18>=i)return A.a(q,18)
q[18]=n
q[12]=n
n=l-j
if(19>=i)return A.a(q,19)
q[19]=n
q[1]=n
n=l+j
q[13]=n
q[7]=n
b5.y=r.c}else q=b5.jx(t.cf.a(r),b6)
n=b5.c.q(b6)
if(0>=n.length)return A.a(n,0)
h=n[0]
if(h<=0||q.length<12){if(s&&r.c.a==null){b5.f=null
return q}return b5.f=q}g=b5.e
if(g==null||g.length<q.length*2){g=new Float32Array(q.length*2)
b5.e=g}for(s=q.length,n=s-6,f=0,e=0;e<s;e=c){d=e===0
c=e+6
b=c===s
if(!b5.x)i=d||b
else i=!1
a=!0
if(!i){i=e+2
if(!(i<s))return A.a(q,i)
if(q[i]===0){i=e+3
if(!(i<s))return A.a(q,i)
if(q[i]===0){i=e+4
if(!(i<s))return A.a(q,i)
if(q[i]===0){i=e+5
if(!(i<s))return A.a(q,i)
i=q[i]!==0}else i=a}else i=a}else i=a}else i=a
if(i){a0=f+6
B.e.T(g,f,a0,q,e)
f=a0
continue}m=q[e]
i=e+1
if(!(i<s))return A.a(q,i)
l=q[i]
for(i=e-6,a1=0;a1<2;++a1){a=a1===0
if(a)a2=d?n:i
else a2=b?0:c
if(!(a2>=0&&a2<s))return A.a(q,a2)
a3=q[a2]-m
a4=a2+1
if(!(a4<s))return A.a(q,a4)
a5=q[a4]-l
a6=Math.sqrt(a3*a3+a5*a5)
a7=a6===0?0:Math.min(0.5,h/a6)
a8=a3*a7
a9=a5*a7
g.$flags&2&&A.d(g)
a4=g.length
if(!(f>=0&&f<a4))return A.a(g,f)
g[f]=m+a8
b0=f+1
if(!(b0<a4))return A.a(g,b0)
g[b0]=l+a9
b0=f+2
b1=f+3
b2=f+4
b3=f+5
if(!(b3<a4))return A.a(g,b3)
g[b3]=0
if(!(b2<a4))return A.a(g,b2)
g[b2]=0
if(!(b1<a4))return A.a(g,b1)
g[b1]=0
if(!(b0<a4))return A.a(g,b0)
g[b0]=0
b4=f+(a?4:2)
if(!(b4<a4))return A.a(g,b4)
g[b4]=-a8*0.5519
b0=b4+1
if(!(b0<a4))return A.a(g,b0)
g[b0]=-a9*0.5519
f+=6}}return b5.f=f===g.length?g:A.mW(g,0,f)},
jx(a,b){var s,r,q,p,o={},n=a.d.q(b)
if(0>=n.length)return A.a(n,0)
s=B.d.I(n[0],1,1024)
r=a.b?B.d.bO(s)*2:B.d.b3(s)
q=this.d
if(q==null||q.length<(r+1)*6)q=this.d=new Float32Array((r+1)*6)
o.a=0
n=new A.k0(o,q)
a.f3(b,n,n,new A.jZ(o,q,n),new A.k_())
o=o.a-=6
n=o+2
p=q.length
if(!(n>=0&&n<p))return A.a(q,n)
n=q[n]
q.$flags&2&&A.d(q)
if(2>=p)return A.a(q,2)
q[2]=n
n=o+3
if(!(n>=0&&n<p))return A.a(q,n)
n=q[n]
if(3>=p)return A.a(q,3)
q[3]=n
return A.mW(q,0,o)},
kw(a,b,c){var s,r,q=this,p=q.b
if(p instanceof A.aE){s=p.f.q(a)
if(0>=s.length)return A.a(s,0)
s=s[0]>0}else s=!1
if(s){A.hi(p,a,b,c)
return}r=q.jP(a)
p=q.x
A.ok(r,r.length/6|0,p,p,q.y,b,c,null,!1)}}
A.k0.prototype={
$2(a,b){var s,r,q,p,o,n=this.b,m=this.a,l=m.a
n.$flags&2&&A.d(n)
s=n.length
if(!(l>=0&&l<s))return A.a(n,l)
n[l]=a
r=l+1
if(!(r<s))return A.a(n,r)
n[r]=b
r=l+2
q=l+3
p=l+4
o=l+5
if(!(o<s))return A.a(n,o)
n[o]=0
if(!(p<s))return A.a(n,p)
n[p]=0
if(!(q<s))return A.a(n,q)
n[q]=0
if(!(r<s))return A.a(n,r)
n[r]=0
m.a=l+6},
$S:23}
A.jZ.prototype={
$8(a,b,c,d,e,f,g,h){var s,r=this.b,q=this.a,p=q.a,o=p-2
r.$flags&2&&A.d(r)
s=r.length
if(!(o>=0&&o<s))return A.a(r,o)
r[o]=a-g;--p
if(!(p>=0&&p<s))return A.a(r,p)
r[p]=b-h
this.c.$2(e,f)
q=q.a
p=q-4
if(!(p>=0&&p<s))return A.a(r,p)
r[p]=c-e
q-=3
if(!(q>=0&&q<s))return A.a(r,q)
r[q]=d-f},
$S:16}
A.k_.prototype={
$0(){},
$S:0}
A.aA.prototype={
gfe(){var s=this.z
if(s==null){s=new Float64Array(16)
s[10]=1
s[15]=1
this.z=s}return s},
dd(a){var s,r,q,p=this,o=p.at
if(o!==a)o=(p.y&1)!==0&&!isNaN(o)
else o=!0
if(o)return
p.at=a
s=p.a.q(a)
o=p.f
r=o==null
q=r||p.r==null?p.b.q(a):null
if(r)o=null
else{o=o.q(a)
if(0>=o.length)return A.a(o,0)
o=o[0]}if(o==null){if(0>=q.length)return A.a(q,0)
o=q[0]}r=s.length
if(0>=r)return A.a(s,0)
p.Q=o-s[0]
o=p.r
if(o==null)o=null
else{o=o.q(a)
if(0>=o.length)return A.a(o,0)
o=o[0]}if(o==null){if(1>=q.length)return A.a(q,1)
o=q[1]}if(1>=r)return A.a(s,1)
p.as=o-s[1]},
eg(a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=this,a4=null,a5=a3.at
if(a5!==a6)a5=(a3.y&1)!==0&&!isNaN(a5)
else a5=!0
if(a5)return a3.gfe()
a3.at=a6
s=a3.gfe()
r=a3.a.q(a6)
q=a3.b.q(a6)
p=a3.c.q(a6)
a5=a3.d.q(a6)
if(0>=a5.length)return A.a(a5,0)
o=a5[0]
a5=Math.abs(o)<0.00001
n=a5?1:Math.cos(o*3.141592653589793/180)
m=a5?0:Math.sin(o*3.141592653589793/180)
a5=p.length
if(0>=a5)return A.a(p,0)
l=p[0]/100
if(1>=a5)return A.a(p,1)
k=p[1]/100
s.$flags&2&&A.d(s)
s[0]=n*l
s[1]=m*l
s[4]=-m*k
s[5]=n*k
a5=a3.w
if(a5==null)j=a4
else{a5=a5.q(a6)
if(0>=a5.length)return A.a(a5,0)
a5=a5[0]
j=a5}if(j==null)j=0
if(j!==0){a5=a3.x
if(a5==null)a5=a4
else{a5=a5.q(a6)
if(0>=a5.length)return A.a(a5,0)
a5=a5[0]}i=(90-(a5==null?0:a5))*3.141592653589793/180
h=Math.cos(i)
g=Math.sin(i)
f=Math.tan(j*3.141592653589793/180)
a5=f*h
e=a5*g
d=1+e
c=-f*g*g
b=a5*h
a=1-e
s[0]=(n*d-m*c)*l
s[1]=(m*d+n*c)*l
s[4]=(n*b-m*a)*k
s[5]=(m*b+n*a)*k}a5=a3.f
if(a5==null)a5=a4
else{a5=a5.q(a6)
if(0>=a5.length)return A.a(a5,0)
a5=a5[0]}if(a5==null){if(0>=q.length)return A.a(q,0)
a5=q[0]}e=s[0]
a0=r.length
if(0>=a0)return A.a(r,0)
a1=r[0]
a2=s[4]
if(1>=a0)return A.a(r,1)
s[12]=a5-e*a1-a2*r[1]
a2=a3.r
if(a2==null)a5=a4
else{a5=a2.q(a6)
if(0>=a5.length)return A.a(a5,0)
a5=a5[0]}if(a5==null){if(1>=q.length)return A.a(q,1)
a5=q[1]}s[13]=a5-s[1]*r[0]-s[5]*r[1]
return s},
en(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.y
if((b&8)!==0)return a
if((b&2)!==0){c.dd(a0)
b=c.Q
if(Math.abs(b)<0.00001&&Math.abs(c.as)<0.00001)b=a
else{s=c.as
s=new A.aZ(a.a+b,a.b+s,a.c+b,a.d+s)
b=s}return b}r=c.eg(a0)
q=r[0]
p=r[1]
o=r[4]
n=r[5]
b=a.a
s=a.c
m=(b+s)*0.5
l=a.b
k=a.d
j=(l+k)*0.5
i=(s-b)*0.5
h=(k-l)*0.5
g=q*m+o*j+r[12]
f=p*m+n*j+r[13]
e=Math.abs(q)*i+Math.abs(o)*h
d=Math.abs(p)*i+Math.abs(n)*h
return new A.aZ(g-e,f-d,g+e,f+d)},
l3(a,b,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.y
if((c&8)!==0){a3.$flags&2&&A.d(a3)
a3[0]=a
a3[1]=b
a3[2]=a0
a3[3]=a1
return}if((c&2)!==0){d.dd(a2)
c=d.Q
s=Math.abs(c)<0.00001&&Math.abs(d.as)<0.00001
r=a3.$flags|0
if(s){r&2&&A.d(a3)
a3[0]=a
a3[1]=b
a3[2]=a0
a3[3]=a1}else{r&2&&A.d(a3)
a3[0]=a+c
s=d.as
a3[1]=b+s
a3[2]=a0+c
a3[3]=a1+s}return}q=d.eg(a2)
p=q[0]
o=q[1]
n=q[4]
m=q[5]
l=(a+a0)*0.5
k=(b+a1)*0.5
j=(a0-a)*0.5
i=(a1-b)*0.5
h=p*l+n*k+q[12]
g=o*l+m*k+q[13]
f=Math.abs(p)*j+Math.abs(n)*i
e=Math.abs(o)*j+Math.abs(m)*i
a3.$flags&2&&A.d(a3)
a3[0]=h-f
a3[1]=g-e
a3[2]=h+f
a3[3]=g+e}}
A.aw.prototype={
gL(){var s,r,q=this,p=q.f
if(p===$){s=!1
if(q.a.c.a!=null)if(q.c.a!=null){r=q.e
r=r==null?null:r.a!=null
r=r!==!1
s=r}p=q.f=s}return p},
gcw(){if(!this.d){var s=this.b
s=s==="a"||s==="i"||s==="f"}else s=!1
return s}}
A.h1.prototype={
dQ(a){var s=this.c
return 255-A.aK((255-(B.c.fM(s,a)&255))*(s>>>24))}}
A.h_.prototype={}
A.ab.prototype={
ged(){var s,r,q=this,p=null,o=q.dx
if(o===$){s=!1
if((q.a.y&16)!==0){r=q.x
r=r==null?p:r.a!=null
if(r!==!1){r=q.b
r=r==null?p:r.gL()
if(r!==!1){r=q.at
if(r==null)r=p
else r=r.a.a!=null&&r.b.a!=null
if(r!==!1){r=q.db
r=r==null?p:r.ged()
if(r!==!1){r=q.z
r=r==null?p:B.a.b2(r,new A.jQ())
r=r!==!1}else r=s}else r=s}else r=s
s=r}}q.dx!==$&&A.aH()
o=q.dx=s}return o},
gL(){var s,r,q=this,p=q.dy
if(p===$){if(q.ged()){s=q.f
s=s==null?null:s.gL()
r=s!==!1}else r=!1
q.dy!==$&&A.aH()
p=q.dy=r}return p},
hf(a){var s,r=this,q=r.x
if(q!=null){q=q.q(a)
if(0>=q.length)return A.a(q,0)
q=q[0]
s=r.f.r
s===$&&A.I()
s=q*s
q=s}else q=(a-r.r)/r.w
return q},
bZ(a,b,c,d){var s,r,q,p,o,n=this
if(!n.e)s=n.b==null&&n.f==null
else s=!0
if(s)return!0
if(a>=b)return!0
s=n.d
if(!(a>=s)){r=n.c
q=c?b<r:b<=r}else q=!0
if(q)return!0
if(a>=n.c)p=c?b<s:b<=s
else p=!1
if(!p)return!1
if(!n.ged())return!1
s=n.f
if(s!=null){r=n.x
if(r!=null)return r.a!=null
r=n.w
if(r>0){o=n.r
return s.bZ((a-o)/r,(b-o)/r,c,d)}o=n.r
return s.bZ((b-o)/r,(a-o)/r,d,c)}return!0},
ge6(){var s,r=this,q=r.fr
if(q===$){s=r.z
s=s==null?null:B.a.aX(s,new A.jO())
r.fr!==$&&A.aH()
q=r.fr=s===!0}return q},
gkA(){var s,r=this,q=r.fx
if(q===$){s=r.z
s=s==null?null:B.a.b2(s,new A.jP())
r.fx!==$&&A.aH()
q=r.fx=s===!0}return q},
gbX(){var s,r,q=this,p=q.go
if(p===$){if((q.a.y&1)!==0){s=q.db
s=s==null?null:s.gbX()
r=s!==!1}else r=!1
q.go!==$&&A.aH()
p=q.go=r}return p},
ghu(){var s,r,q=this,p=q.id
if(p===$){if((q.a.y&4)!==0){s=q.db
s=s==null?null:s.ghu()
r=s!==!1}else r=!1
q.id!==$&&A.aH()
p=q.id=r}return p},
ge7(){var s,r,q=this,p=q.k1
if(p===$){if((q.a.y&8)!==0){s=q.db
s=s==null?null:s.ge7()
r=s===!0}else r=!0
q.k1!==$&&A.aH()
p=q.k1=r}return p},
aL(a){var s,r,q,p,o,n,m,l,k=this,j=null
if(!k.cT(a))return j
if(k.f==null&&k.gL()&&!isNaN(k.k4))return k.k3
if(k.k4===a)return k.k3
k.k4=a
s=k.b
r=s==null?j:s.dU(a)
s=k.f
if(s!=null)r=A.dC(r,s.aL(k.hf(a)))
if(r==null)return k.k3=null
s=k.z
if(s!=null)if(!(s.length===1&&B.a.gal(s).gcw())){s=k.z
s.toString
s=B.a.b2(s,new A.jR())}else s=!0
else s=!1
if(s){for(q=j,p=0;s=k.z,p<s.length;++p){o=s[p]
if(!o.d){s=o.b
s=s==="a"||s==="i"||s==="f"}else s=!1
if(s){s=o.a.av(a)
if(s==null)n=j
else{m=o.e
if(m==null)m=j
else{m=m.q(a)
if(0>=m.length)return A.a(m,0)
m=m[0]}if(m==null)m=0
m=Math.max(0,m)
n=new A.aZ(s.a-m,s.b-m,s.c+m,s.d+m)}if(n!=null)q=A.dC(q,n)}}if(q!=null){r=r.cR(q)
if(r.gS(0))return k.k3=null}}for(l=k;l!=null;l=l.db)r=l.a.en(r,a)
return k.k3=r},
cT(a){var s,r=this
if(!r.e)s=(r.b!=null||r.f!=null)&&a>=r.c&&a<r.d
else s=!1
return s},
hy(a,b){var s=this.a.e.q(a)
if(0>=s.length)return A.a(s,0)
return B.c.I(B.d.C(b*A.aR(s[0])/100),0,255)},
c3(a){var s,r=this.z,q=!1
if(r!=null){s=r.length
if(s===1){if(0>=s)return A.a(r,0)
q=r[0].gcw()}}if(q){if(0>=r.length)return A.a(r,0)
q=r[0].c.q(a)
if(0>=q.length)return A.a(q,0)
return B.c.I(B.d.W(A.nQ(q[0])*255/100),0,255)}return 255},
hm(a,b){return B.d.W(this.hy(a,b)*this.c3(a)/255)},
iX(a){var s,r,q,p=this.z
if(p==null||p.length===0)return!1
s=p.length
if(s===1){if(0>=s)return A.a(p,0)
s=p[0].gcw()}else s=!1
if(s)return!1
for(r=0;r<p.length;++r){q=p[r]
if(q.b==="n")continue
s=q.c.q(a)
if(0>=s.length)return A.a(s,0)
if(A.aR(s[0])<100)return!0}return!1}}
A.jQ.prototype={
$1(a){return t.J.a(a).gL()},
$S:4}
A.jO.prototype={
$1(a){return t.J.a(a).b!=="n"},
$S:4}
A.jP.prototype={
$1(a){t.J.a(a)
return a.b==="n"||a.gL()},
$S:4}
A.jR.prototype={
$1(a){t.J.a(a)
return a.b==="a"&&!a.d},
$S:4}
A.jI.prototype={}
A.M.prototype={
gaN(){var s=this.a
return t.j.b(s)?J.ah(s):1},
gaT(){var s=this.a
return t.j.b(s)?t.u.a(s):A.h([t.t.a(s)],t.o)},
gdV(){var s=this.b
return t.j.b(s)?s.length:1},
kf(a){var s=this.b
if(t.j.b(s)){t.R.a(s)
if(!(a<s.length))return A.a(s,a)
s=s[a]}else t.p.a(s)
return s},
ghl(){var s=this.b
return t.j.b(s)?t.R.a(s):A.h([t.p.a(s)],t.Q)},
er(a){var s,r,q,p,o
t.oI.a(a)
s=this.a
if(t.j.b(s)){t.u.a(s)
for(r=J.B(s),q=0;q<r.gm(s);++q){p=r.h(s,q)
if(p instanceof A.L){o=p.a
while(o instanceof A.L)o=o.a
r.k(s,q,o)
p=o}a.$1(p)}}else{t.t.a(s)
if(s instanceof A.L){o=s.a
while(o instanceof A.L)o=o.a
this.a=o
p=o}else p=s
a.$1(p)}},
bq(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=e.gaN()
for(s=t.t,r=t.j,q=t.u,p=!1,o=!1,n=!0,m=!0,l=0;l<d;++l){k=e.a
j=r.b(k)?J.a1(q.a(k),l):s.a(k)
if(!p)if(j instanceof A.M){if((j.d&1)===0)j.bq()
k=(j.d&2)!==0}else k=!0
else k=!1
if(k)p=!0
if(!o&&A.cS(j))o=!0
if(n&&!j.gL())n=!1
if(m&&!j.gan())m=!1}i=n&&(e.c.y&16)!==0
if(i){h=e.gdV()
s=e.b
q=t.p
r=r.b(s)
k=t.R
l=0
for(;;){if(!(l<h)){i=!0
break}if(r){k.a(s)
if(!(l<s.length))return A.a(s,l)
g=s[l]}else{q.a(s)
g=s}if(!g.gL()){i=!1
break}++l}}f=p?3:1
if(o)f|=4
if(i)f|=8
if(m&&(e.c.y&1)!==0)f|=16
e.d|=f},
gkz(){if((this.d&1)===0)this.bq()
return(this.d&2)!==0},
gL(){if((this.d&1)===0)this.bq()
return(this.d&8)!==0},
gan(){if((this.d&1)===0)this.bq()
return(this.d&16)!==0},
gc4(){var s=this.e
return s==null?this.e=this.f1():s},
f1(){var s,r,q,p,o,n,m,l=this,k=l.gdV()
if(k===0)return B.a1
if(k===1){s=l.kf(0)
return s instanceof A.M&&(s.c.y&40)===40?s.gc4():l.ghl()}r=t.R.a(l.b)
for(q=r.length,p=null,o=0;o<k;++o){if(!(o<q))return A.a(r,o)
n=r[o]
if(n instanceof A.M&&(n.c.y&40)===40){if(p==null)p=B.a.d_(r,0,o)
m=n.e
B.a.ai(p,m==null?n.e=n.f1():m)}else if(p!=null)B.a.j(p,n)}return p==null?r:p},
gez(){var s,r,q=this,p=q.d
if((p&32)!==0)return q.f
q.d=p|32
s=q.gc4()
if(s.length!==1)return q.f=null
r=B.a.gal(s)
A:{if(r instanceof A.ap){p=r
break A}if(r instanceof A.M){p=r.gez()
break A}p=null
break A}return q.f=p},
eW(){var s=this.r
return s==null?this.r=new A.jI():s},
av(a){var s,r,q,p,o,n,m,l=this,k=l.eW()
if(l.gan()&&!isNaN(k.f))return k.d
if(k.f===a)return k.d
k.f=a
s=l.gaN()
for(r=t.t,q=t.j,p=t.u,o=null,n=0;n<s;++n){m=l.a
o=A.dC(o,(q.b(m)?J.a1(p.a(m),n):r.a(m)).av(a))}if(o==null)return k.d=null
return k.d=l.c.en(o,a)},
dU(a){var s,r,q,p,o,n,m,l,k,j=this,i=j.eW()
if(j.gL()&&!isNaN(i.r))return i.e
if(i.r===a)return i.e
i.r=a
s=j.c
r=s.e.q(a)
if(0>=r.length)return A.a(r,0)
if(A.aR(r[0])<=0)return i.e=null
q=j.gdV()
for(r=j.b,p=t.p,o=t.j.b(r),n=t.R,m=null,l=0;l<q;++l){if(o){n.a(r)
if(!(l<r.length))return A.a(r,l)
k=r[l]}else{p.a(r)
k=r}m=A.dC(m,k.dU(a))}if(m==null)return i.e=null
return i.e=s.en(m,a)},
$ibg:1,
$iG:1}
A.aQ.prototype={
gL(){var s,r=this,q=r.d
if(q===$){s=B.a.b2(r.a,new A.jU())
r.d!==$&&A.aH()
r.d=s
q=s}return q},
gan(){var s,r=this,q=r.e
if(q===$){s=B.a.b2(r.a,new A.jT())
r.e!==$&&A.aH()
r.e=s
q=s}return q},
av(a){var s,r,q,p,o,n,m,l=this
if(l.gan()&&!isNaN(l.x))return l.w
if(l.x===a)return l.w
l.x=a
s=l.a
r=s.length
if(r===0)return l.w=null
if(r===1){q=l.b
if(q===3||q===4)s=null
else{if(0>=r)return A.a(s,0)
s=s[0].av(a)}return l.w=s}q=l.b
if(q===3){if(0>=r)return A.a(s,0)
return l.w=s[0].av(a)}if(q===4){if(0>=r)return A.a(s,0)
p=s[0].av(a)
if(p==null)return l.w=null
for(o=1;o<s.length;++o){n=s[o].av(a)
if(n==null)return l.w=null
p=p.cR(n)
if(p.a>=p.c||p.b>=p.d)return l.w=null}return l.w=p}for(m=null,o=0;o<s.length;++o)m=A.dC(m,s[o].av(a))
return l.w=m},
$iG:1}
A.jU.prototype={
$1(a){return t.t.a(a).gL()},
$S:3}
A.jT.prototype={
$1(a){return t.t.a(a).gan()},
$S:3}
A.jH.prototype={}
A.bh.prototype={
gan(){return this.gL()},
l9(a,b){var s,r,q=this.a
if(q!=null){s=q.c
if(s!=null)r=this.gL()&&!isNaN(q.d)||q.d===a
else r=!1
if(r){r=s.a
b.$flags&2&&A.d(b)
b[0]=r
b[1]=s.b
b[2]=s.c
b[3]=s.d
return!0}}this.bQ(a,b)
return!0},
av(a){var s=this,r=s.a
if(r==null)r=s.a=new A.jH()
if(s.gL()&&!isNaN(r.d))return r.c
if(r.d===a)return r.c
r.d=a
return r.c=s.bP(a)},
$iG:1}
A.iC.prototype={}
A.am.prototype={
gL(){return this.c.a!=null},
bP(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this.c.q(a),f=g.length
if(f===0)return B.bj
if(0>=f)return A.a(g,0)
s=g[0]
if(1>=f)return A.a(g,1)
r=g[1]
for(q=r,p=s,o=0;o<f;o+=6){n=g[o]
m=o+1
if(!(m<f))return A.a(g,m)
l=g[m]
m=o+2
if(!(m<f))return A.a(g,m)
k=n+g[m]
m=o+3
if(!(m<f))return A.a(g,m)
j=l+g[m]
m=o+4
if(!(m<f))return A.a(g,m)
i=n+g[m]
m=o+5
if(!(m<f))return A.a(g,m)
h=l+g[m]
if(n<s)s=n
if(n>p)p=n
if(l<r)r=l
if(l>q)q=l
if(k<s)s=k
if(k>p)p=k
if(j<r)r=j
if(j>q)q=j
if(i<s)s=i
if(i>p)p=i
if(h<r)r=h
if(h>q)q=h}return new A.aZ(s,r,p,q)},
bQ(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this.c,f=g.q(a),e=g.ghN(),d=this.b
if(d==null)d=this.b=new A.iC()
if(d.a===e){g=d.b
b.$flags&2&&A.d(b)
b[0]=g
b[1]=d.c
b[2]=d.d
b[3]=d.e
return!0}g=f.length
if(g===0){b.$flags&2&&A.d(b)
b[3]=0
b[2]=0
b[1]=0
b[0]=0
return!0}if(0>=g)return A.a(f,0)
s=f[0]
if(1>=g)return A.a(f,1)
r=f[1]
for(q=r,p=s,o=0;o<g;o+=6){n=f[o]
m=o+1
if(!(m<g))return A.a(f,m)
l=f[m]
m=o+2
if(!(m<g))return A.a(f,m)
k=n+f[m]
m=o+3
if(!(m<g))return A.a(f,m)
j=l+f[m]
m=o+4
if(!(m<g))return A.a(f,m)
i=n+f[m]
m=o+5
if(!(m<g))return A.a(f,m)
h=l+f[m]
if(n<s)s=n
if(n>p)p=n
if(l<r)r=l
if(l>q)q=l
if(k<s)s=k
if(k>p)p=k
if(j<r)r=j
if(j>q)q=j
if(i<s)s=i
if(i>p)p=i
if(h<r)r=h
if(h>q)q=h}b.$flags&2&&A.d(b)
if(0>=4)return A.a(b,0)
b[0]=s
d.b=s
b.$flags&2&&A.d(b)
if(1>=4)return A.a(b,1)
b[1]=r
d.c=r
b.$flags&2&&A.d(b)
if(2>=4)return A.a(b,2)
b[2]=p
d.d=p
b.$flags&2&&A.d(b)
if(3>=4)return A.a(b,3)
b[3]=q
d.e=q
d.a=e
return!0}}
A.aE.prototype={
gL(){return this.d.a!=null&&this.e.a!=null&&this.f.a!=null},
bP(a){var s,r,q,p=this.d.q(a),o=this.e.q(a),n=o.length
if(0>=n)return A.a(o,0)
s=Math.abs(o[0]*0.5)
if(1>=n)return A.a(o,1)
r=Math.abs(o[1]*0.5)
n=p.length
if(0>=n)return A.a(p,0)
q=p[0]
if(1>=n)return A.a(p,1)
n=p[1]
return new A.aZ(q-s,n-r,q+s,n+r)},
bQ(a,b){var s,r,q,p=this.d.q(a),o=this.e.q(a),n=o.length
if(0>=n)return A.a(o,0)
s=Math.abs(o[0]*0.5)
if(1>=n)return A.a(o,1)
r=Math.abs(o[1]*0.5)
n=p.length
if(0>=n)return A.a(p,0)
q=p[0]
b.$flags&2&&A.d(b)
b[0]=q-s
if(1>=n)return A.a(p,1)
b[1]=p[1]-r
b[2]=p[0]+s
b[3]=p[1]+r
return!0}}
A.b_.prototype={
gL(){var s,r=this,q=!1
if(r.d.a!=null)if(r.e.a!=null)if(r.f.a!=null)if(r.r.a!=null)if(r.w.a!=null){s=r.x
s=s==null?null:s.a!=null
if(s!==!1){q=r.y
q=q==null?null:q.a!=null
q=q!==!1}}return q},
bP(a){var s,r,q,p=this,o=p.e.q(a),n=p.r.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]
s=p.w.q(a)
if(0>=s.length)return A.a(s,0)
r=Math.abs(n)*(1+Math.abs(s[0]*0.01)*0.5)
if(p.b){n=p.x
if(n==null)n=null
else{n=n.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]}if(n==null)n=0
s=p.y
if(s==null)s=null
else{s=s.q(a)
if(0>=s.length)return A.a(s,0)
s=s[0]}if(s==null)s=0
q=Math.abs(n)*(1+Math.abs(s)*0.01*0.5)
if(q>r)r=q}n=o.length
if(0>=n)return A.a(o,0)
s=o[0]
if(1>=n)return A.a(o,1)
n=o[1]
return new A.aZ(s-r,n-r,s+r,n+r)},
bQ(a,b){var s,r,q,p=this,o=p.e.q(a),n=p.r.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]
s=p.w.q(a)
if(0>=s.length)return A.a(s,0)
r=Math.abs(n)*(1+Math.abs(s[0]*0.01)*0.5)
if(p.b){n=p.x
if(n==null)n=null
else{n=n.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]}if(n==null)n=0
s=p.y
if(s==null)s=null
else{s=s.q(a)
if(0>=s.length)return A.a(s,0)
s=s[0]}if(s==null)s=0
q=Math.abs(n)*(1+Math.abs(s)*0.01*0.5)
if(q>r)r=q}n=o.length
if(0>=n)return A.a(o,0)
s=o[0]
b.$flags&2&&A.d(b)
b[0]=s-r
if(1>=n)return A.a(o,1)
b[1]=o[1]-r
b[2]=o[0]+r
b[3]=o[1]+r
return!0},
f3(d6,d7,d8,d9,e0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4=this,d5=t.gJ
d5.a(d7)
d5.a(d8)
t.n0.a(d9)
t.O.a(e0)
s=d4.e.q(d6)
d5=s.length
if(0>=d5)return A.a(s,0)
r=s[0]
if(1>=d5)return A.a(s,1)
q=s[1]
d5=d4.f.q(d6)
if(0>=d5.length)return A.a(d5,0)
p=d5[0]
d5=d4.r.q(d6)
if(0>=d5.length)return A.a(d5,0)
o=d5[0]
d5=d4.w.q(d6)
if(0>=d5.length)return A.a(d5,0)
n=d5[0]
d5=d4.d.q(d6)
if(0>=d5.length)return A.a(d5,0)
m=d5[0]
if(isFinite(m))l=B.d.I(m,1,1024)
else l=m>0?1024:1
if(d4.b){d5=d4.x
if(d5==null)k=null
else{d5=d5.q(d6)
if(0>=d5.length)return A.a(d5,0)
d5=d5[0]
k=d5}if(k==null)k=0
d5=d4.y
if(d5==null)j=null
else{d5=d5.q(d6)
if(0>=d5.length)return A.a(d5,0)
d5=d5[0]
j=d5}if(j==null)j=0
i=(p-90)*3.141592653589793/180
h=6.283185307179586/l
if(d4.c)h*=-1
g=h/2
f=l-Math.floor(l)
e=f<0.0001||f>0.9999?0:f
d5=e===0
d=!d5
if(d)i+=g*(1-e)
c=j/100
b=n/100
a=Math.sin(i)
a0=Math.cos(i)
if(d){a1=k+e*(o-k)
a2=r+a1*a0
a3=q+a1*a
d7.$2(a2,a3)
i+=h*e/2}else{a2=r+o*a0
a3=q+o*a
d7.$2(a2,a3)
i+=g
a1=0}a4=d5?o:a1
a5=B.d.bO(l)*2
for(d5=Math.abs(c)<=0.0001,a6=a1!==0,a7=a5-2,a8=h*e/2,a9=a5-1,b0=Math.abs(b)<=0.0001,b1=!1,b2=0;b2<a5;++b2,a4=b3,a0=b6,a=b5,a3=b8,a2=b7){b3=b1?o:k
b4=a6&&b2===a7?a8:g
if(a6&&b2===a9)b3=a1
b5=Math.sin(i)
b6=Math.cos(i)
b7=r+b3*b6
b8=q+b3*b5
if(d5&&b0)d8.$2(b7,b8)
else{b9=A.kz(a,a0,a4)
c0=A.kz(b5,b6,b3)
c1=b1?c:b
c2=b1?b:c
c3=b1?k:o
c4=b1?o:k
c5=c3*c1*0.47829
c6=c5*b9.a
c7=c5*b9.b
c5=c4*c2*0.47829
c8=c5*c0.a
c9=c5*c0.b
if(d)if(b2===0){c6*=e
c7*=e}else if(b2===a9){c8*=e
c9*=e}d9.$8(a2-c6,a3-c7,b7+c8,b8+c9,b7,b8,a2,a3)}i+=b4
b1=!b1}e0.$0()}else{d0=B.d.b3(l)
i=(p-90)*3.141592653589793/180
h=6.283185307179586/d0
if(d4.c)h*=-1
d1=n/100
a=Math.sin(i)
a0=Math.cos(i)
a2=r+o*a0
a3=q+o*a
d7.$2(a2,a3)
i+=h
for(d5=Math.abs(d1)>0.0001,d=o*d1*0.25,b2=0;b2<d0;++b2,a3=b8,a2=b7,a0=b6,a=b5){b5=Math.sin(i)
b6=Math.cos(i)
b7=r+o*b6
b8=q+o*b5
if(d5){d2=A.kz(a,a0,o)
d3=A.kz(b5,b6,o)
d9.$8(a2-d*d2.a,a3-d*d2.b,b7+d*d3.a,b8+d*d3.b,b7,b8,a2,a3)}else d8.$2(b7,b8)
i+=h}e0.$0()}}}
A.ap.prototype={
gaN(){var s=this.a
return t.j.b(s)?s.length:1},
cY(a){var s=this.a
if(t.j.b(s)){t.u.a(s)
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]}else t.t.a(s)
return s},
gaT(){var s=this.a
return t.j.b(s)?t.u.a(s):A.h([t.t.a(s)],t.o)},
er(a){var s,r,q,p,o
t.oI.a(a)
s=this.a
if(t.j.b(s)){t.u.a(s)
for(r=s.length,q=0;q<r;++q){p=s[q]
if(p instanceof A.L){o=p.a
while(o instanceof A.L)o=o.a
B.a.k(s,q,o)
p=o}a.$1(p)}}else{t.t.a(s)
if(s instanceof A.L){o=s.a
while(o instanceof A.L)o=o.a
this.a=o
p=o}else p=s
a.$1(p)}},
dh(){var s,r,q,p,o,n,m,l,k,j=this,i=j.gaN()
for(s=t.t,r=t.j,q=t.u,p=!0,o=!1,n=0;n<i;++n){m=j.a
if(r.b(m)){q.a(m)
if(!(n<m.length))return A.a(m,n)
l=m[n]}else{s.a(m)
l=m}if(p&&!l.gan())p=!1
if(!o&&A.cS(l))o=!0}k=p?192:64
if(o)k|=256
s=!1
if(p)if((j.f&1)===0||j.d.a!=null){s=j.x
s=s==null?null:s.gL()
s=s!==!1}if(s)k|=512
j.f=(j.f|k)>>>0},
gdA(){if((this.f&64)===0)this.dh()
return(this.f&128)!==0},
gea(){if((this.f&64)===0)this.dh()
return(this.f&512)!==0},
gfP(){var s=this,r=s.f
if((r&1024)!==0)return s.z
s.f=(r|1024)>>>0
return s.z=s.f4(0)},
dg(){var s,r=this
r.f=(r.f|2048)>>>0
if(r.x!=null||r.gaN()!==1)return
s=r.cY(0)
while(s instanceof A.L)s=s.a
if((r.f&1)!==0){if(s instanceof A.am&&!s.gL()&&!s.f)r.Q=s
return}if(s instanceof A.am){if(s.gL()||!s.f)r.Q=s}else if((s instanceof A.aE||s instanceof A.b_)&&s.gL())r.Q=s},
geB(){var s,r=this.f
if((r&1)!==0)return null
if((r&2048)===0)this.dg()
s=this.Q
return s!=null&&s.gL()?s:null},
gkg(){var s,r=this.f
if((r&1)!==0)return null
if((r&2048)===0)this.dg()
s=this.Q
return s instanceof A.am&&!s.gL()?s:null},
gjV(){var s,r=this.f
if((r&1)===0)return null
if((r&2048)===0)this.dg()
s=this.Q
return s instanceof A.am?s:null},
f4(a){var s,r,q,p,o,n,m=this.gaN()
for(s=t.t,r=t.j,q=t.u,p=null,o=0;o<m;++o){n=this.a
if(r.b(n)){q.a(n)
if(!(o<n.length))return A.a(n,o)
n=n[o]}else s.a(n)
p=A.dC(p,n.av(a))}return p},
gL(){var s,r,q,p=this,o=null,n=!1
if(p.gdA())if(p.b.a!=null)if(p.c.a!=null)if(p.d.a!=null){s=p.w
if(s==null)s=o
else{r=!1
if(s.c.a!=null)if(s.d.a!=null)if(s.e.a!=null)if(s.w){q=s.f
q=q==null?o:q.a!=null
if(q!==!1){s=s.r
s=s==null?o:s.a!=null
s=s!==!1}else s=r}else s=!0
else s=r
else s=r
else s=r}if(s!==!1){n=p.x
n=n==null?o:n.gL()
n=n!==!1}}return n},
dU(a){var s,r,q,p,o=this,n=o.c.q(a)
if(0>=n.length)return A.a(n,0)
if(A.aR(n[0])<=0)return null
if((o.f&1)!==0){n=o.d.q(a)
if(0>=n.length)return A.a(n,0)
s=n[0]
if(s<=0)return null
r=(o.f>>>4&3)===1?Math.max(1.42,o.r):1.42
q=s*0.5*r+1}else q=0
p=o.gdA()?o.gfP():o.f4(a)
if(p==null)return null
return q===0?p:p.kB(q)},
c2(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a.c.q(a1)
if(0>=a0.length)return A.a(a0,0)
if(A.aR(a0[0])<=0)return!1
if((a.f&1)!==0){a0=a.d.q(a1)
if(0>=a0.length)return A.a(a0,0)
s=a0[0]
if(s<=0)return!1
r=(a.f>>>4&3)===1?Math.max(1.42,a.r):1.42
q=s*0.5*r+1}else q=0
if(a.gdA()){p=a.gfP()
if(p==null)return!1
a0=p.a
a2.$flags&2&&A.d(a2)
a2[0]=a0-q
a2[1]=p.b-q
a2[2]=p.c+q
a2[3]=p.d+q
return!0}o=a.gaN()
if(o===1){if(!A.co(a.cY(0),a1,a2,a3))return!1
if(q!==0){a0=a2[0]
a2.$flags&2&&A.d(a2)
a2[0]=a0-q
a2[1]=a2[1]-q
a2[2]=a2[2]+q
a2[3]=a2[3]+q}return!0}for(a0=t.t,n=t.j,m=t.u,l=!1,k=0,j=0,i=0,h=0,g=0;g<o;++g){f=a.a
if(n.b(f)){m.a(f)
if(!(g<f.length))return A.a(f,g)
f=f[g]}else a0.a(f)
if(!A.co(f,a1,a2,a3))continue
e=a2[0]
d=a2[1]
c=a2[2]
b=a2[3]
if(!l){h=b
i=c
j=d
k=e
l=!0}else{if(e<k)k=e
if(d<j)j=d
if(c>i)i=c
if(b>h)h=b}}if(!l)return!1
a2.$flags&2&&A.d(a2)
if(0>=4)return A.a(a2,0)
a2[0]=k-q
if(1>=4)return A.a(a2,1)
a2[1]=j-q
if(2>=4)return A.a(a2,2)
a2[2]=i+q
if(3>=4)return A.a(a2,3)
a2[3]=h+q
return!0},
$ibg:1}
A.hb.prototype={}
A.ha.prototype={}
A.k6.prototype={
ap(a){var s
this.CW.y+=a
s=this.f
B.a.k(s,0,s[0]+a)
if(s[0]>2e5)throw A.b(B.b)},
p(){var s,r,q=this,p=q.a,o=q.b,n=q.d
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r!==32&&r!==9&&r!==10&&r!==13)break;++n}q.d=n},
H(a){var s,r=this,q=r.d
if(q<r.b){s=r.a
if(!(q>=0&&q<s.length))return A.a(s,q)
s=s[q]!==a}else s=!0
if(s)throw A.b(B.b)
r.d=q+1},
fN(){var s,r,q,p=this,o=p.a,n=p.b,m=p.d
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]!==34}else s=!0
if(s)throw A.b(B.b);++m
for(s=o.length;m<n;){r=m+1
if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
if(q===34){p.d=r
return}if(q===92){if(r>=n)throw A.b(B.b)
m=r+1}else{if(q<32)throw A.b(B.b)
m=r}}throw A.b(B.b)},
a9(){var s,r=this.a,q=this.d
if(q<this.b){if(!(q>=0&&q<r.length))return A.a(r,q)
s=r[q]!==34}else s=!0
if(s)throw A.b(B.b)
return q+1},
a8(a){var s,r,q,p=this.a,o=this.b
for(s=p.length,r=a;r<o;){if(!(r>=0&&r<s))return A.a(p,r)
q=p[r]
if(q===34){this.d=r+1
return r}if(q===92||q<32)throw A.b(B.b);++r}throw A.b(B.b)},
aV(a,b,c,d,e){var s,r,q,p=!1
if(b-a===3){s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]===c){q=a+1
if(!(q<r))return A.a(s,q)
if(s[q]===d){p=a+2
if(!(p<r))return A.a(s,p)
p=s[p]===e}}}return p},
ag(a,b,c){var s,r,q,p,o=c.length
if(b-a!==o)return!1
s=this.a
for(r=s.length,q=0;q<o;++q){p=a+q
if(!(p>=0&&p<r))return A.a(s,p)
if(s[p]!==c.charCodeAt(q))return!1}return!0},
ba(){var s,r,q,p=this,o=p.d,n=o+4,m=p.b,l=!1
if(n<=m){s=p.a
r=s.length
if(!(o>=0&&o<r))return A.a(s,o)
if(s[o]===116){q=o+1
if(!(q<r))return A.a(s,q)
if(s[q]===114){q=o+2
if(!(q<r))return A.a(s,q)
if(s[q]===117){l=o+3
if(!(l<r))return A.a(s,l)
l=s[l]===101}}}}if(l){p.d=n
return!0}l=o+5
s=!1
if(l<=m){m=p.a
r=m.length
if(!(o>=0&&o<r))return A.a(m,o)
if(m[o]===102){q=o+1
if(!(q<r))return A.a(m,q)
if(m[q]===97){q=o+2
if(!(q<r))return A.a(m,q)
if(m[q]===108){o+=3
if(!(o<r))return A.a(m,o)
if(m[o]===115){if(!(n>=0&&n<r))return A.a(m,n)
o=m[n]===101}else o=s}else o=s}else o=s}else o=s}else o=s
if(o){p.d=l
return!1}throw A.b(B.b)},
ar(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=s.length
if(!(o>=0&&o<r))return A.a(s,o)
if(s[o]===110){q=o+1
if(!(q<r))return A.a(s,q)
if(s[q]===117){q=o+2
if(!(q<r))return A.a(s,q)
if(s[q]===108){o+=3
if(!(o<r))return A.a(s,o)
o=s[o]===108}else o=m}else o=m}else o=m}else o=m
if(o){p.d=n
return!0}return!1},
ah(a){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.a,f=h.b,e=h.d
if(e>=f)throw A.b(B.b)
s=g.length
if(!(e>=0&&e<s))return A.a(g,e)
r=g[e]===45
if(r){q=e+1
if(q>=f)throw A.b(B.b)}else q=e
if(!(q<s))return A.a(g,q)
p=g[q]
if(p<48||p>57)throw A.b(B.b)
o=0
n=0
if(p===48){++q
if(q<f){if(!(q<s))return A.a(g,q)
m=g[q]
m=m>=48&&m<=57}else m=!1
if(m)throw A.b(B.b)}else while(q<f){if(!(q<s))return A.a(g,q)
l=g[q]-48
if(l<0||l>9)break
if(n<15)o=o*10+l;++n;++q}if(q<f){if(!(q<s))return A.a(g,q)
m=g[q]===46}else m=!1
k=0
if(m){if(a)throw A.b(B.b);++q
if(q<f){if(!(q<s))return A.a(g,q)
m=g[q]
m=m<48||m>57}else m=!0
if(m)throw A.b(B.b)
while(q<f){if(!(q<s))return A.a(g,q)
l=g[q]-48
if(l<0||l>9)break
if(n<15){o=o*10+l;++k}++n;++q}a=!1}if(q<f){if(!(q<s))return A.a(g,q)
m=g[q]
m=m===101||m===69}else m=!1
if(m){if(a)throw A.b(B.b);++q
if(q<f){if(!(q<s))return A.a(g,q)
m=g[q]
m=m===43||m===45}else m=!1
if(m)++q
if(q<f){if(!(q<s))return A.a(g,q)
m=g[q]
m=m<48||m>57}else m=!0
if(m)throw A.b(B.b)
for(;;){if(q<f){if(!(q<s))return A.a(g,q)
m=g[q]
m=m>=48&&m<=57}else m=!1
if(!m)break;++q}j=A.fD(A.cb(g,e,q))
if(j==null||!isFinite(j))throw A.b(B.b)
h.d=q
return j}if(n>15){j=A.fD(A.cb(g,e,q))
if(j==null||!isFinite(j))throw A.b(B.b)
h.d=q
return j}h.d=q
if(k===0)i=o
else{if(!(k<16))return A.a(B.v,k)
i=o/B.v[k]}return r?-i:i},
Y(){return this.ah(!1)},
fC(){var s=this.Y()
if(Math.abs(s)>34028234663852886e22)throw A.b(B.b)
return s},
ju(){var s,r,q,p=this,o=p.a,n=p.b,m=p.d
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]===45}else s=!1
if(s)++m
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]
s=s<48||s>57}else s=!0
if(s)throw A.b(B.b)
s=o.length
for(;;){r=m<n
if(r){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q>=48&&q<=57}else q=!1
if(!q)break;++m}if(r){if(!(m>=0&&m<s))return A.a(o,m)
r=o[m]===46}else r=!1
if(r){++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
r=o[m]
r=r<48||r>57}else r=!0
if(r)throw A.b(B.b)
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
r=o[m]
r=r>=48&&r<=57}else r=!1
if(!r)break;++m}}if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
r=o[m]
r=r===101||r===69}else r=!1
if(r){++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
r=o[m]
r=r===43||r===45}else r=!1
if(r)++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
r=o[m]
r=r<48||r>57}else r=!0
if(r)throw A.b(B.b)
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
r=o[m]
r=r>=48&&r<=57}else r=!1
if(!r)break;++m}}p.d=m},
B(){var s,r,q,p,o,n=this,m=n.d,l=n.b
if(m>=l)throw A.b(B.b)
s=n.a
r=s.length
if(!(m>=0&&m<r))return A.a(s,m)
q=s[m]
if(q===34){n.fN()
return}if(q>=48&&q<=57||q===45){n.ju()
return}if(q===116){n.ba()
return}if(q===102){n.ba()
return}if(q===110){if(!n.ar())throw A.b(B.b)
return}if(q===91){if(++n.e>256)throw A.b(B.b)
n.d=m+1
n.p()
m=n.d
if(m<l){if(!(m>=0&&m<r))return A.a(s,m)
p=s[m]===93}else p=!1
if(p){n.d=m+1;--n.e
return}for(;;){n.B()
n.p()
m=n.d
if(m>=l)throw A.b(B.b)
if(!(m>=0&&m<r))return A.a(s,m)
o=s[m]
if(o===44){n.d=m+1
n.p()
continue}if(o===93){n.d=m+1;--n.e
return}throw A.b(B.b)}}if(q===123){if(++n.e>256)throw A.b(B.b);++n.d
n.p()
m=n.d
if(m<l){if(!(m>=0&&m<r))return A.a(s,m)
p=s[m]===125}else p=!1
if(p){n.d=m+1;--n.e
return}for(;;){n.fN()
n.p()
n.H(58)
n.p()
n.B()
n.p()
m=n.d
if(m>=l)throw A.b(B.b)
if(!(m>=0&&m<r))return A.a(s,m)
o=s[m]
if(o===44){n.d=m+1
n.p()
continue}if(o===125){n.d=m+1;--n.e
return}throw A.b(B.b)}}throw A.b(B.b)},
f_(){var s,r=this,q=r.a,p=r.d
if(!(p>=0&&p<q.length))return A.a(q,p)
s=q[p]
if(s===110){if(!r.ar())throw A.b(B.b)
return}if(s===91){r.d=p+1
r.p()
r.H(93)
return}if(s===123){r.d=p+1
r.p()
r.H(125)
return}if(s===34){r.d=p+1
r.H(34)
return}throw A.b(B.b)},
f0(){var s,r,q=this
if(q.ar())return
s=q.a
r=q.d
if(!(r>=0&&r<s.length))return A.a(s,r)
if(s[r]===102){q.ba()
return}if(q.Y()!==0)throw A.b(B.b)},
jZ(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=null,a0=b.b,a1=!1
if(a0>=3){s=b.a
r=s.length
if(0>=r)return A.a(s,0)
if(s[0]===239){if(1>=r)return A.a(s,1)
if(s[1]===187){if(2>=r)return A.a(s,2)
a1=s[2]===191}}}if(a1)b.d=3
b.p()
b.H(123)
b.p()
a1=b.d
if(a1<a0){s=b.a
if(!(a1>=0&&a1<s.length))return A.a(s,a1)
a1=s[a1]!==125}else a1=!1
q=a
p=a
o=a
n=a
m=a
l=-1
k=-1
j=-1
if(a1)for(a1=b.a,s=a1.length;;){i=b.a9()
h=b.a8(i)
b.p()
b.H(58)
b.p()
r=h-i
g=r===1
if(g){if(!(i>=0&&i<s))return A.a(a1,i)
f=a1[i]===119}else f=!1
if(f)q=b.Y()
else{if(g){if(!(i>=0&&i<s))return A.a(a1,i)
f=a1[i]===104}else f=!1
if(f)p=b.Y()
else{r=r===2
f=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===105){f=i+1
if(!(f<s))return A.a(a1,f)
f=a1[f]===112}}if(f)o=b.Y()
else{f=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===111){f=i+1
if(!(f<s))return A.a(a1,f)
f=a1[f]===112}}if(f)n=b.Y()
else{f=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===102){f=i+1
if(!(f<s))return A.a(a1,f)
f=a1[f]===114}}if(f)m=b.Y()
else if(b.aV(i,h,100,100,100))b.f0()
else if(b.ag(i,h,"layers")){j=b.d
b.B()}else if(b.ag(i,h,"assets")){l=b.d
b.B()}else if(b.ag(i,h,"comps")){k=b.d
b.B()}else if(b.ag(i,h,"fonts")||b.ag(i,h,"chars")||b.ag(i,h,"slots")||b.ag(i,h,"props"))b.f_()
else{if(g){if(!(i>=0&&i<s))return A.a(a1,i)
g=a1[i]===118}else g=!1
if(!g){g=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===110){r=i+1
if(!(r<s))return A.a(a1,r)
r=a1[r]===109}else r=g}else r=g
r=r||b.aV(i,h,116,103,115)||b.ag(i,h,"markers")||b.ag(i,h,"meta")||b.ag(i,h,"metadata")||b.ag(i,h,"fitz")}else r=!0
if(r)b.B()
else throw A.b(B.b)}}}}}b.p()
r=b.d
if(r>=a0)throw A.b(B.b)
if(!(r>=0&&r<s))return A.a(a1,r)
e=a1[r]
if(e===44){b.d=r+1
b.p()
continue}if(e===125){b.d=r+1
break}throw A.b(B.b)}else b.H(125)
b.p()
if(b.d!==a0)throw A.b(B.b)
if(q==null||p==null||o==null||n==null||m==null)throw A.b(B.b)
if(j<0)throw A.b(B.b)
d=n-o
if(q<=0||p<=0||m<0.001||m>1e4||d<=0||d>36e3)throw A.b(B.b)
if(l>=0)b.fa(l)
if(k>=0)b.fa(k)
c=A.eD(b.c,B.t)
b.eO(c,q,p,o,n,m,j)
return c},
fa(a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this
a.d=a0
a.H(91)
a.p()
s=a.d
r=a.b
if(s<r){q=a.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===93}else q=!1
if(q){a.d=s+1
return}for(s=a.ax,q=a.a,p=q.length;;){a.H(123)
a.p()
o=a.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
o=q[o]!==125}else o=!1
n=null
m=-1
l=0
k=0
j=0
i=!1
h=!1
g=!1
if(o)for(;;){f=a.a9()
e=a.a8(f)
a.p()
a.H(58)
a.p()
o=e-f===2
d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===105){d=f+1
if(!(d<p))return A.a(q,d)
d=q[d]===100}}if(d){c=a.a9()
n=A.cb(q,c,a.a8(c))}else if(a.ag(f,e,"layers")){m=a.d
a.B()}else{d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===105){d=f+1
if(!(d<p))return A.a(q,d)
d=q[d]===112}}if(d){l=a.Y()
i=!0}else{d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===111){d=f+1
if(!(d<p))return A.a(q,d)
d=q[d]===112}}if(d){k=a.Y()
h=!0}else{d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===102){o=f+1
if(!(o<p))return A.a(q,o)
o=q[o]===114}else o=d}else o=d
if(o){j=a.Y()
g=!0}else a.B()}}}a.p()
o=a.d
if(!(o>=0&&o<p))return A.a(q,o)
b=q[o]
if(b===44){a.d=o+1
a.p()
continue}if(b===125){a.d=o+1
break}throw A.b(B.b)}else a.H(125)
if(n==null)throw A.b(B.b)
s.k(0,n,new A.ha(m,l,k,j,i,h,g))
a.p()
o=a.d
if(!(o>=0&&o<p))return A.a(q,o)
b=q[o]
if(b===44){a.d=o+1
a.p()
continue}if(b===93){a.d=o+1
return}throw A.b(B.b)}},
eO(a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=b.CW
b.CW=a0
a0.c=a1
a0.d=a2
a0.e=a3
a0.f=a4
a0.r=a5
s=t.S
r=t.C
q=A.A(s,r)
p=A.A(r,s)
b.d=a6
b.H(91)
b.p()
s=b.d
if(s<b.b){r=b.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==93}else s=!1
if(s)for(s=b.a,r=s.length,o=0;;){b.ap(1)
b.io(b.d,o,q,p);++o
b.p()
n=b.d
if(!(n>=0&&n<r))return A.a(s,n)
m=s[n]
if(m===44){b.d=n+1
b.p()
continue}if(m===93){b.d=n+1
break}throw A.b(B.b)}else b.H(93)
l=a0.x
for(k=0;s=l.length,k<s;++k){j=l[k]
if(j.y!==0){if(k===0)throw A.b(B.b)
r=k-1
if(!(r>=0))return A.a(l,r)
i=l[r]
if(i.y!==0)throw A.b(B.b)
j.ay=i
i.ch=!0
b.ap(4)}}if(p.a!==0){h=new A.a_(t.f8)
for(s=new A.aW(p,p.$ti.i("aW<1,2>")).gG(0);s.u();){g=s.d
f=q.h(0,g.b)
if(f==null)throw A.b(B.b)
g.a.db=f
f.CW=!0
r=h.h(0,f)
e=(r==null?0:r)+1
h.k(0,f,e)
if(e>1)a0.ax=!0}for(s=l.length,k=0;k<s;++k){j=l[k]
d=j.db
c=d==null?null:d.db
while(c!=null){if(d===c||c===j)throw A.b(B.b)
d=d==null?null:d.db
r=c.db
c=r==null?null:r.db}}}a0.fz()
a0.de()
b.CW=a},
io(c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3=this,c4=null
t.fC.a(c7)
t.ac.a(c8)
c3.d=c5
c3.H(123)
c3.p()
s=c3.CW
r=s.e
r===$&&A.I()
s=s.f
s===$&&A.I()
q=c3.d
if(q<c3.b){p=c3.a
if(!(q>=0&&q<p.length))return A.a(p,q)
q=p[q]!==125}else q=!1
o=c4
n=c4
m=c4
l=0
k=0
j=!1
i=0
h=1
g=c4
f=c4
e=c4
d=-1
c=-1
b=-1
if(q)for(q=c3.a,p=q.length,a=s,a0=r;;){a1=c3.a9()
a2=c3.a8(a1)
c3.p()
c3.H(58)
c3.p()
s=a2-a1
r=s===2
a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===121}}if(a3){a4=c3.ah(!0)
a5=B.d.C(a4)
if(a5!==a4)A.k(B.b)
o=a5}else if(c3.aV(a1,a2,105,110,100)){a4=c3.ah(!0)
a5=B.d.C(a4)
if(a5!==a4)A.k(B.b)
n=a5}else if(c3.ag(a1,a2,"parent")){a4=c3.ah(!0)
a5=B.d.C(a4)
if(a5!==a4)A.k(B.b)
m=a5}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===107){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===115}}if(a3){d=c3.d
c3.B()}else if(c3.ag(a1,a2,"shapes")){c=c3.d
c3.B()}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===105){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===112}}if(a3)a0=c3.Y()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===111){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===112}}if(a3)a=c3.Y()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===116}}if(a3)i=c3.Y()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===114}}if(a3)h=c3.Y()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===98){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===109}}if(a3){a4=c3.ah(!0)
a5=B.d.C(a4)
if(a5!==a4)A.k(B.b)
if(a5<0||a5>16)throw A.b(B.b)
l=a5}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===116}}if(a3){a4=c3.ah(!0)
a5=B.d.C(a4)
if(a5!==a4)A.k(B.b)
if(a5<0||a5>4)throw A.b(B.b)
k=a5}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===104){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===100}}if(a3)j=c3.ba()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===109}}if(a3){if(!c3.ar()){b=c3.d
c3.B()}}else{s=s===1
if(s){if(!(a1>=0&&a1<p))return A.a(q,a1)
a3=q[a1]===119}else a3=!1
if(a3)g=c3.Y()
else{if(s){if(!(a1>=0&&a1<p))return A.a(q,a1)
s=q[a1]===104}else s=!1
if(s)f=c3.Y()
else if(c3.ag(a1,a2,"refId")){a6=c3.a9()
e=A.cb(q,a6,c3.a8(a6))}else{if(!c3.aV(a1,a2,100,100,100)){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===97){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===111}}}else s=!0
if(s)c3.f0()
else if(c3.ag(a1,a2,"hasMask")){s=c3.d
if(!(s>=0&&s<p))return A.a(q,s)
if(q[s]===116)throw A.b(B.b)
c3.B()}else{s=!0
if(!c3.ag(a1,a2,"masksProperties")){a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===101){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===102}}if(!a3){a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===121}}if(!a3)if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===112}else s=!1}else s=!1}}if(s)c3.f_()
else{s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===110){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===109}}a3=!0
if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===100}}if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===99){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===108}}if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===108){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===110}}if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===99){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===116}}s=s||c3.aV(a1,a2,104,105,120)}else s=a3}else s=a3}else s=a3}else s=a3
if(s)c3.B()
else throw A.b(B.b)}}}}}}}}}}}}}}c3.p()
s=c3.d
if(!(s>=0&&s<p))return A.a(q,s)
a7=q[s]
if(a7===44){c3.d=s+1
c3.p()
continue}if(a7===125){c3.d=s+1
break}throw A.b(B.b)}else{c3.H(125)
a=s
a0=r}a8=c3.d
if(h<=0)throw A.b(B.b)
s=o===0
if(!s&&o!==3&&o!==4)throw A.b(B.b)
a9=d>=0?c3.eR(d):$.bz()
b0=c4
if(o===4){if(c<0)throw A.b(B.b)
b1=c3.eQ(c,0)}else{if(s){if(e==null)throw A.b(B.b)
b2=c3.ax.h(0,e)
if(b2==null||b2.a<0)throw A.b(B.b)
s=c3.ch
if(s.aj(0,e))throw A.b(B.b)
if(g==null){r=c3.CW.c
r===$&&A.I()
b3=r}else b3=g
if(f==null){r=c3.CW.d
r===$&&A.I()
b4=r}else b4=f
b5=b2.e?b2.b:0
if(b2.f)b6=b2.c
else{r=c3.CW
q=r.f
q===$&&A.I()
r=r.e
r===$&&A.I()
b6=b5+(q-r)}if(b6>b5)b7=b6
else{r=c3.CW
q=r.f
q===$&&A.I()
r=r.e
r===$&&A.I()
b7=b5+(q-r)}if(b2.r)b8=b2.d
else{r=c3.CW.r
r===$&&A.I()
b8=r}if(b8<0.001||b8>1e4)throw A.b(B.b)
b9=new A.dq([e,b3,b4,b5,b7])
r=c3.ay
c0=r.h(0,b9)
if(c0==null){s.j(0,e)
c0=A.eD(c3.c,B.t)
q=c3.CW.r
q===$&&A.I()
c3.eO(c0,b3,b4,b5,b7,q,b2.a)
s.J(0,e)
r.k(0,b9,c0)
r=c3.CW
r.y=r.y+c0.y
b0=c0}else{c3.ap(c0.y)
b0=new A.cK(c4,c4,c4,new A.a_(t.g)).bE(c0)}s=c3.CW
s.z=B.G.cV(s.z,b0.z)}b1=c4}c1=A.m7(a9,b1,a0,a,j,l,b0,c4,c4,c4,k,i,h,b>=0?c3.X(b,1):c4,!1)
B.a.j(c3.CW.x,c1)
c2=n==null?c6:n
if(c7.a2(c2))throw A.b(B.b)
c7.k(0,c2,c1)
if(m!=null)c8.k(0,c1,m)
c3.d=a8},
eR(b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=this,b1=null
b0.d=b2
b0.H(123)
b0.p()
s=b0.d
if(s<b0.b){r=b0.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=-1
p=-1
o=-1
n=-1
m=-1
l=-1
k=-1
if(s)for(s=b0.a,r=s.length;;){j=b0.a9()
i=b0.a8(j)
b0.p()
b0.H(58)
b0.p()
h=i-j
g=h===1
if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===97}else f=!1
if(f){q=b0.d
b0.B()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===112}else f=!1
if(f){p=b0.d
b0.B()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===115}else f=!1
if(f){o=b0.d
b0.B()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===114}else f=!1
if(f){n=b0.d
b0.B()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
g=s[j]===111}else g=!1
if(g){m=b0.d
b0.B()}else{h=h===2
g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===115){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===107}}if(g){l=b0.d
b0.B()}else{g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===115){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===97}}if(g){k=b0.d
b0.B()}else{g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===116){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===121}}f=!0
if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===110){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===109}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===109){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===110}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===105){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===120}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===104){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===100}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===98){h=j+1
if(!(h<r))return A.a(s,h)
h=s[h]===109}else h=g}else h=g
h=h||b0.aV(j,i,99,105,120)}else h=f}else h=f}else h=f}else h=f}else h=f
if(h)b0.B()
else throw A.b(B.b)}}}}}}}b0.p()
h=b0.d
if(!(h>=0&&h<r))return A.a(s,h)
e=s[h]
if(e===44){b0.d=h+1
b0.p()
continue}if(e===125){b0.d=h+1
break}throw A.b(B.b)}else b0.H(125)
d=l<0?$.U():b0.X(l,1)
c=k<0?$.U():b0.X(k,1)
b=$.b9()
a=b1
a0=b1
if(p>=0){a1=b0.jM(p)
if(a1!=null){a=a1.a
a0=a1.b
a2=b}else a2=b0.bl(p,2,!0)}else a2=b
a3=q<0?b:b0.bl(q,2,!0)
a4=o<0?$.cs():b0.iu(o,2,100)
a5=n<0?$.U():b0.X(n,1)
a6=m<0?$.aU():b0.X(m,1)
s=$.U()
a7=d===s?b1:d
a8=c===s?b1:c
if(a3===b&&a2===b&&a4===$.cs()&&a5===s&&a6===$.aU()&&a==null&&a0==null&&a7==null&&a8==null)return $.bz()
a9=A.hd(a3,a2,a4,a5,a6,a,a0,a7,a8)
return(a9.y&40)===40?$.bz():a9},
jM(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null
g.d=a
s=g.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]!==123)return f
g.d=a+1
g.p()
q=g.d
if(q<g.b){if(!(q>=0&&q<r))return A.a(s,q)
q=s[q]!==125}else q=!1
p=!1
o=-1
n=-1
if(q)for(;;){m=g.a9()
l=g.a8(m)
g.p()
g.H(58)
g.p()
q=l-m
k=q===1
if(k){if(!(m>=0&&m<r))return A.a(s,m)
j=s[m]===115}else j=!1
if(j){q=g.d
if(!(q>=0&&q<r))return A.a(s,q)
if(s[q]===116)p=g.ba()
else return f}else{if(k){if(!(m>=0&&m<r))return A.a(s,m)
j=s[m]===120}else j=!1
if(j){o=g.d
g.B()}else{if(k){if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]===121}else k=!1
if(k){n=g.d
g.B()}else{k=!1
if(q===2){if(!(m>=0&&m<r))return A.a(s,m)
if(s[m]===105){q=m+1
if(!(q<r))return A.a(s,q)
q=s[q]===120}else q=k}else q=k
if(q)g.B()
else return f}}}g.p()
q=g.d
if(!(q>=0&&q<r))return A.a(s,q)
i=s[q]
if(i===44){g.d=q+1
g.p()
continue}if(i===125){g.d=q+1
break}throw A.b(B.b)}if(!p)return f
h=o<0?$.U():g.X(o,1)
return new A.D(h,n<0?$.U():g.X(n,1))},
eQ(a,b){var s,r,q,p,o,n,m,l=this,k={}
if(b>64)throw A.b(B.b)
l.d=a
l.H(91)
l.p()
s=A.h([],t.o)
r=A.h([],t.Q)
k.a=null
q=l.d
if(q<l.b){p=l.a
if(!(q>=0&&q<p.length))return A.a(p,q)
q=p[q]!==93}else q=!1
if(q)for(q=l.a,p=q.length;;){l.ap(1)
l.d=l.iq(l.d,b,s,r,new A.ka(k),new A.kb(k))
l.p()
o=l.d
if(!(o>=0&&o<p))return A.a(q,o)
n=q[o]
if(n===44){l.d=o+1
l.p()
continue}if(n===93){l.d=o+1
break}throw A.b(B.b)}else l.H(93)
q=k.a
if(q==null)q=$.bz()
m=new A.M(A.jK(s),A.jJ(r),q)
if(b===0)A.nq(m)
return m},
iq(f4,f5,f6,f7,f8,f9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2=this,f3=null
t.u.a(f6)
t.R.a(f7)
t.d8.a(f8)
t.g9.a(f9)
f2.d=f4
f2.H(123)
f2.p()
s=f2.d
r=f2.b
if(s<r){q=f2.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]!==125}else s=!1
p=-1
o=-1
n=!1
m=0
l=1
k=1
j=1
i=4
h=1
g=1
f=1
e=1
d=-1
c=-1
b=-1
a=-1
a0=-1
a1=-1
a2=-1
a3=-1
a4=-1
a5=-1
a6=-1
a7=-1
a8=-1
a9=-1
b0=-1
b1=-1
b2=-1
b3=-1
if(s)for(s=f2.a,q=s.length;;){b4=f2.a9()
b5=f2.a8(b4)
f2.p()
f2.H(58)
f2.p()
b6=b5-b4
b7=b6===2
b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===116){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===121}}if(b8){p=f2.a9()
o=f2.a8(p)}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===104){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===100}}if(b8)n=f2.ba()
else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===98){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===109}}if(b8){b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
if(c0<0||c0>16)throw A.b(B.b)}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===107){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===115}}if(b8){d=f2.d
f2.B()}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===116}}if(b8){c=f2.d
f2.B()}else{b6=b6===1
if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===99}else b8=!1
if(b8){b=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===111}else b8=!1
if(b8){a=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===119}else b8=!1
if(b8){a0=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===112}else b8=!1
if(b8){a1=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===115}else b8=!1
if(b8){a2=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===114}else b8=!1
if(b8){b6=f2.d
if(!(b6>=0&&b6<q))return A.a(s,b6)
if(s[b6]===123){f2.B()
a3=b6}else{b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
l=c0}}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===101}else b8=!1
if(b8){a4=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===103}else b8=!1
if(b8){a5=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===104}else b8=!1
if(b8){a6=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===97}else b8=!1
if(b8){a7=f2.d
f2.B()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===100}else b8=!1
if(b8){b6=f2.d
if(!(b6>=0&&b6<q))return A.a(s,b6)
if(s[b6]===91){f2.B()
a8=b6}else{b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
m=c0}}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===108){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===99}}if(b8){b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
k=c0}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===108){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===106}}if(b8){b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
j=c0}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===108}}if(b8)i=f2.Y()
else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===116}else b8=!1
if(b8){b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
h=c0}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b6=s[b4]===109}else b6=!1
if(b6){b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
g=c0}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===109}}if(b6){b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
f=c0}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===121}}if(b6){b9=f2.ah(!0)
c0=B.d.C(b9)
if(c0!==b9)A.k(B.b)
e=c0}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===112){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===116}}if(b6){a9=f2.d
f2.B()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===111){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===114}}if(b6){b0=f2.d
f2.B()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===111){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===115}}if(b6){b1=f2.d
f2.B()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===114}}if(b6){b2=f2.d
f2.B()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===115}}if(b6){b3=f2.d
f2.B()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===110){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===109}}b8=!0
if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===110}}if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===120}}if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===110){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===112}}if(!b6)if(!f2.aV(b4,b5,99,105,120))if(!f2.aV(b4,b5,105,110,100)){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===108}}b6=b6||f2.aV(b4,b5,115,107,0)}else b6=b8
else b6=b8
else b6=b8}else b6=b8}else b6=b8}else b6=b8
if(b6)f2.B()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===107}}if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===97}}}else b6=!0
if(b6)f2.B()
else throw A.b(B.b)}}}}}}}}}}}}}}}}}}}}}}}}}}}}}f2.p()
b6=f2.d
if(!(b6>=0&&b6<q))return A.a(s,b6)
c1=s[b6]
if(c1===44){f2.d=b6+1
f2.p()
continue}if(c1===125){f2.d=b6+1
break}throw A.b(B.b)}else f2.H(125)
c2=f2.d
if(p<0||o-p!==2)throw A.b(B.b)
s=f2.a
q=s.length
if(!(p>=0&&p<q))return A.a(s,p)
c3=s[p]
b6=p+1
if(!(b6<q))return A.a(s,b6)
c4=s[b6]
b6=c3===116
if(b6&&c4===114){if(f8.$0())throw A.b(B.b)
f2.p()
b6=f2.d
if(b6<r){if(!(b6>=0&&b6<q))return A.a(s,b6)
s=s[b6]!==93}else s=!0
if(s)throw A.b(B.b)
f9.$1(f2.eR(f4))
return c2}s=c3===103
if(s&&c4===114){if(c<0)throw A.b(B.b)
c5=f2.eQ(c,f5+1)
if(!n){B.a.j(f6,c5)
B.a.j(f7,c5)}return c2}r=c3===115
if(r&&c4===104){if(d<0)throw A.b(B.b)
c6=f2.il(d,m===3)
if(!n)B.a.j(f6,new A.L(c6))
return c2}if(!(c3===102&&c4===108))q=r&&c4===116
else q=!0
if(q){if(r)f2.CW.z=!0
if(k<1||k>3||j<1||j>3)throw A.b(B.b)
c7=b<0?$.lw():f2.is(b,3,!0)
c8=a<0?$.aU():f2.X(a,1)
c9=!r&&a0<0||a0<0?$.cZ():f2.X(a0,1)
d0=r&&a8>=0?f2.eP(a8):f3
if(!n){f2.ap(f6.length+2)
B.a.j(f7,A.ma(f6,c7,c8,c9,r,l===2,k,j,i,f3,d0,f3))}else f2.ap(2)
return c2}if(s)s=c4===102||c4===115
else s=!1
if(s){d1=c4===115
if(d1)f2.CW.z=!0
if(k<1||k>3||j<1||j>3)throw A.b(B.b)
if(a5<0)throw A.b(B.b)
d2=f2.im(h,a5,a2,a4,a6,a7)
c8=a<0?$.aU():f2.X(a,1)
c9=!d1&&a0<0||a0<0?$.cZ():f2.X(a0,1)
d0=d1&&a8>=0?f2.eP(a8):f3
if(!n){f2.ap(f6.length+2)
B.a.j(f7,A.ma(f6,$.lw(),c8,c9,d1,l===2,k,j,i,f3,d0,d2))}else f2.ap(2)
return c2}if(!(c3===114&&c4===99))s=c3===101&&c4===108
else s=!0
if(s){d3=c3===101
d4=a1<0?$.b9():f2.bl(a1,2,!0)
d5=a2<0?$.b9():f2.X(a2,2)
d6=d3||a3<0?$.U():f2.X(a3,1)
if(!n){f2.ap(8)
B.a.j(f6,new A.L(new A.aE(d3,m===3,d4,d5,d6)))}return c2}if(r&&c4===114){d7=e!==2
if(a9<0){s=f2.CW
r=s.dx
d8=(r==null?s.dx=A.k3():r).eb(5)}else d8=f2.X(a9,1)
d4=a1<0?$.b9():f2.bl(a1,2,!0)
d9=a3<0?$.U():f2.X(a3,1)
e0=b0<0?$.U():f2.X(b0,1)
e1=b1<0?$.U():f2.X(b1,1)
e2=d7&&b2>=0?f2.X(b2,1):f3
e3=d7&&b3>=0?f2.X(b3,1):f3
if(!n){f2.ap(12)
B.a.j(f6,new A.L(new A.b_(d7,m===3,d8,d4,d9,e0,e1,e2,e3)))}return c2}if(b6&&c4===109){if(g!==1&&g!==2)throw A.b(B.b)
e4=a2<0?$.U():f2.X(a2,1)
e5=a4<0?$.aU():f2.X(a4,1)
e6=a<0?$.U():f2.X(a,1)
if(!n&&f6.length!==0){e7=A.h([],t.lQ)
new A.kc(f2,e7).$1(f6)
if(e7.length!==0){s=A.h([],t.o)
for(r=e7.length,e8=0;q=e7.length,e8<q;e7.length===r||(0,A.aa)(e7),++e8)s.push(e7[e8].a)
e9=A.nB(s,e4,e5,e6,g===2)
for(c0=0;c0<q;++c0)e7[c0].a=new A.b0(e9,c0)}}f2.ap(1)
return c2}if(c3===109&&c4===109){if(f<1||f>5)throw A.b(B.b)
if(!n&&f6.length!==0){f2.ap(f6.length+1)
f0=A.h([],t.o)
for(c0=0;c0<f6.length;++c0){f1=f6[c0]
if(f1 instanceof A.M){if((f1.d&1)===0)f1.bq()
s=(f1.d&2)!==0}else s=!0
if(s)B.a.j(f0,f1)}B.a.l(f6)
s=f0.length
if(s===1){if(f!==3){if(0>=s)return A.a(f0,0)
B.a.j(f6,f0[0])}}else if(s>1)B.a.j(f6,new A.L(A.nu(f0,f)))}else{if(n)B.a.l(f6)
f2.ap(1)}return c2}throw A.b(B.b)},
eP(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this
c.d=a
c.H(91)
c.p()
s=c.d
r=c.b
if(s<r){q=c.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===93}else q=!1
if(q){c.d=s+1
return null}p=A.h([],t.d)
for(s=c.a,q=s.length,o=null;;){c.H(123)
c.p()
n=c.d
if(n<r){if(!(n>=0&&n<q))return A.a(s,n)
n=s[n]!==125}else n=!1
m=-1
l=-1
if(n)for(;;){k=c.a9()
j=c.a8(k)
c.p()
c.H(58)
c.p()
n=j-k
i=n===1
if(i){if(!(k>=0&&k<q))return A.a(s,k)
h=s[k]===110}else h=!1
if(h){g=c.a9()
if(c.a8(g)-g!==1)throw A.b(B.b)
if(!(g>=0&&g<q))return A.a(s,g)
m=s[g]}else{if(i){if(!(k>=0&&k<q))return A.a(s,k)
i=s[k]===118}else i=!1
if(i){l=c.d
c.B()}else{i=!1
if(n===2){if(!(k>=0&&k<q))return A.a(s,k)
if(s[k]===110){n=k+1
if(!(n<q))return A.a(s,n)
n=s[n]===109}else n=i}else n=i
if(n)c.B()
else throw A.b(B.b)}}c.p()
n=c.d
if(!(n>=0&&n<q))return A.a(s,n)
f=s[n]
if(f===44){c.d=n+1
c.p()
continue}if(f===125){c.d=n+1
break}throw A.b(B.b)}else c.H(125)
e=c.d
d=l<0?$.U():c.X(l,1)
c.d=e
if(m===111){if(o!=null)throw A.b(B.b)
o=d}else if(m===((p.length&1)===0?100:103))B.a.j(p,d)
else throw A.b(B.b)
c.p()
n=c.d
if(!(n>=0&&n<q))return A.a(s,n)
f=s[n]
if(f===44){c.d=n+1
c.p()
continue}if(f===93){c.d=n+1
break}throw A.b(B.b)}s=p.length
if(s===0)return null
if((s&1)===1)B.a.j(p,B.a.ga5(p))
return A.m4(p,o==null?$.U():o)},
im(a,b,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this
if(a!==1&&a!==2)throw A.b(B.b)
c.d=b
c.H(123)
c.p()
s=c.d
if(s<c.b){r=c.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=null
p=-1
if(s)for(s=c.a,r=s.length;;){o=c.a9()
n=c.a8(o)
c.p()
c.H(58)
c.p()
m=n-o===1
if(m){if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]===112}else l=!1
if(l){k=c.ah(!0)
j=B.d.C(k)
if(j!==k)A.k(B.b)
q=j}else{if(m){if(!(o>=0&&o<r))return A.a(s,o)
m=s[o]===107}else m=!1
if(m){p=c.d
c.B()}else throw A.b(B.b)}c.p()
m=c.d
if(!(m>=0&&m<r))return A.a(s,m)
i=s[m]
if(i===44){c.d=m+1
c.p()
continue}if(i===125){c.d=m+1
break}throw A.b(B.b)}else c.H(125)
if(q==null||q<=0||p<0)throw A.b(B.b)
h=c.it(p,-1,q)
g=a0<0?$.b9():c.bl(a0,2,!0)
f=a1<0?$.b9():c.bl(a1,2,!0)
e=a2<0?null:c.X(a2,1)
d=a3<0?null:c.X(a3,1)
return A.m6(q,h,g,f,a===2,e,d)},
il(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a={}
a.a=!0
a.b=a.c=!1
a.d=null
s=this.iv(a0,0,new A.k8(a),!0,new A.k9(a))
r=A.h([],t.I)
q=s.b
if(a.b&&q!=null){p=a.d
p.toString
o=q.b
n=A.aX(o,!1,!1,t.y)
m=a.a
for(l=p.length,k=0;k<o;++k){j=k*2
i=j<l
h=i?p[j]:0
if(i){++j
if(!(j<l))return A.a(p,j)
g=p[j]}else g=0
B.a.k(n,k,h===0?m:h===1)
m=g===0?n[k]:g===1}f=this.CW.db
for(j=o-1,i=q.w,e=f.d,k=0;k<o;++k){d=k*2
if(d<l){++d
if(!(d<l))return A.a(p,d)
g=p[d]}else g=0
d=i+k
c=B.c.R(d,1024)
if(!(c>=0&&c<e.length))return A.a(e,c)
b=e[c]
d-=c*1024
if(!(d>=0&&d<1024))return A.a(b,d)
d=b[d]
b=n[k]
if((d&1)!==0)d=b
else d=g!==0?g===1:B.a.h(n,Math.min(k+1,j))
B.a.j(r,new A.D(b,d))}}this.ap(B.c.R(s.gbD(),6))
p=!a.c||a.a
return new A.am(s,p,r.length===0?B.aB:r,a1)},
bm(a,b,c,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
t.W.a(a3)
t.e.a(c)
d.d=a
d.H(123)
d.p()
s=d.d
r=d.b
if(s<r){q=d.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]!==125}else s=!1
p=null
o=-1
if(s)for(s=d.a,q=s.length;;){n=d.a9()
m=d.a8(n)
d.p()
d.H(58)
d.p()
l=m-n
k=l===1
if(k){if(!(n>=0&&n<q))return A.a(s,n)
j=s[n]===97}else j=!1
if(j){i=d.ah(!0)
h=B.d.C(i)
if(h!==i)A.k(B.b)
if(h!==0&&h!==1)throw A.b(B.b)
p=h}else{if(k){if(!(n>=0&&n<q))return A.a(s,n)
j=s[n]===107}else j=!1
if(j){o=d.d
d.B()}else{if(k){if(!(n>=0&&n<q))return A.a(s,n)
j=s[n]===120}else j=!1
if(j){l=d.d
if(!(l>=0&&l<q))return A.a(s,l)
if(s[l]===34){g=d.a9()
if(d.a8(g)!==g)throw A.b(B.b)}else if(!d.ar())throw A.b(B.b)}else{j=!1
if(l===2){if(!(n>=0&&n<q))return A.a(s,n)
if(s[n]===105){l=n+1
if(!(l<q))return A.a(s,l)
l=s[l]===120}else l=j}else l=j
if(!l)if(k){if(!(n>=0&&n<q))return A.a(s,n)
l=s[n]===108}else l=!1
else l=!0
if(l)d.B()
else throw A.b(B.b)}}}d.p()
l=d.d
if(!(l>=0&&l<q))return A.a(s,l)
f=s[l]
if(f===44){d.d=l+1
d.p()
continue}if(f===125){d.d=l+1
break}throw A.b(B.b)}else d.H(125)
if(o<0)throw A.b(B.b)
d.d=o
s=d.a
q=s.length
if(!(o<q))return A.a(s,o)
e=!1
if(s[o]===91){d.d=o+1
d.p()
l=d.d
if(l<r){if(!(l>=0&&l<q))return A.a(s,l)
s=s[l]===123}else s=!1
if(s)e=p===1||d.j4(l)
else if(p===1)throw A.b(B.b)}else if(p===1)throw A.b(B.b)
if(!e)return d.ir(o,b,a0,a1,a2,a3,a5)
return d.ik(o,b,c,a0,a1,a2,a3,a4,a5)},
X(a,b){return this.bm(a,b,null,!1,0,!1,null,!1,0)},
is(a,b,c){return this.bm(a,b,null,c,0,!1,null,!1,0)},
bl(a,b,c){return this.bm(a,b,null,!1,0,!1,null,c,0)},
it(a,b,c){return this.bm(a,b,null,!1,c,!1,null,!1,0)},
iv(a,b,c,d,e){return this.bm(a,b,c,!1,0,d,e,!1,0)},
iu(a,b,c){return this.bm(a,b,null,!1,0,!1,null,!1,c)},
j4(a){var s,r,q,p,o,n,m=this,l=m.d
m.d=a+1
m.p()
s=m.d
r=m.b
if(s<r){q=m.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]===125}else s=!1
if(s){m.d=l
return!1}for(s=m.a,q=s.length;m.d<r;){p=m.a9()
o=m.a8(p)
m.p()
m.H(58)
m.p()
if(o-p===1){if(!(p>=0&&p<q))return A.a(s,p)
n=s[p]===116}else n=!1
if(n){s=m.ar()
m.d=l
return!s}m.B()
m.p()
n=m.d
if(n>=r)break
if(!(n>=0&&n<q))return A.a(s,n)
if(s[n]===44){m.d=n+1
m.p()
continue}break}m.d=l
return!1},
ir(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k=this,j=null
t.W.a(f)
k.d=a
if(e){s=k.cd(a,j,0,-1,-1,!1,0,f)
r=new Float32Array(s)
B.e.A(r,0,s,k.w)
return new A.F(r,j,!1,c)}if(d>0){s=k.ce(a,d,j,0)
r=new Float32Array(s)
B.e.A(r,0,s,k.w)
return new A.F(r,j,!1,c)}q=k.CW
p=q.dx
if(p==null)p=q.dx=A.k3()
q=k.a
if(!(a>=0&&a<q.length))return A.a(q,a)
if(q[a]===91){o=k.bI()
if(o<b)throw A.b(B.b)
if(b===1){q=k.w
if(0>=q.length)return A.a(q,0)
return p.bx(q[0],c)}if(b===2){if(o>2){q=k.x
if(2>=q.length)return A.a(q,2)
q=q[2]!==g}else q=!1
if(q)throw A.b(B.b)
q=k.w
n=q.length
if(0>=n)return A.a(q,0)
m=q[0]
if(1>=n)return A.a(q,1)
return p.cO(m,q[1],c)}q=k.w
n=q.length
if(0>=n)return A.a(q,0)
m=q[0]
if(1>=n)return A.a(q,1)
l=q[1]
if(2>=n)return A.a(q,2)
return p.cP(m,l,q[2],c)}else{if(b!==1)throw A.b(B.b)
return p.bx(k.fC(),c)}},
bI(){var s,r,q,p,o,n,m,l,k,j=this
j.H(91)
j.p()
s=j.d
if(s<j.b){r=j.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]===93}else r=!1
if(r){j.d=s+1
return 0}for(s=j.a,r=s.length,q=0;;){p=j.Y()
if(Math.abs(p)>34028234663852886e22)throw A.b(B.b)
o=j.w
n=o.length
if(q>=n){m=new Float32Array(n*2)
B.e.A(m,0,q,o)
j.w=m}o=j.x
n=o.length
if(q>=n){l=new Float64Array(n*2)
B.l.A(l,0,q,o)
j.x=l
o=l}n=j.w
n.$flags&2&&A.d(n)
if(!(q<n.length))return A.a(n,q)
n[q]=p
o.$flags&2&&A.d(o)
if(!(q<o.length))return A.a(o,q)
o[q]=p;++q
j.p()
o=j.d
if(!(o>=0&&o<r))return A.a(s,o)
k=s[o]
if(k===44){j.d=o+1
j.p()
continue}if(k===93){j.d=o+1
return q}throw A.b(B.b)}},
cd(a,a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this
t.W.a(a6)
b.d=a
s=b.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]===91
if(q){b.d=a+1
b.p()}b.H(123)
b.p()
p=b.d
if(p<b.b){if(!(p>=0&&p<r))return A.a(s,p)
p=s[p]!==125}else p=!1
o=null
n=-1
m=-1
l=-1
if(p)for(;;){k=b.a9()
j=b.a8(k)
b.p()
b.H(58)
b.p()
p=j-k===1
if(p){if(!(k>=0&&k<r))return A.a(s,k)
i=s[k]===99}else i=!1
if(i)o=b.ba()
else{if(p){if(!(k>=0&&k<r))return A.a(s,k)
i=s[k]===118}else i=!1
if(i){n=b.d
b.B()}else{if(p){if(!(k>=0&&k<r))return A.a(s,k)
i=s[k]===105}else i=!1
if(i){m=b.d
b.B()}else{if(p){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]===111}else p=!1
if(p){l=b.d
b.B()}else throw A.b(B.b)}}}b.p()
p=b.d
if(!(p>=0&&p<r))return A.a(s,p)
h=s[p]
if(h===44){b.d=p+1
b.p()
continue}if(h===125){b.d=p+1
break}throw A.b(B.b)}else b.H(125)
if(q){b.p()
b.H(93)}if(o==null||n<0||m<0||l<0)throw A.b(B.b)
if(a6!=null)a6.$4(a3,a4,a5,o)
g=b.ds(n,a0,a1,0,a2)
f=g*6
if(a2>=0&&f!==a2)throw A.b(B.b)
e=a0==null?b.w:a0
d=b.ds(m,e,a1,2,f)
c=b.ds(l,e,a1,4,f)
if(d!==g||c!==g)throw A.b(B.b)
return f},
ds(a,b,c,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
d.d=a
d.H(91)
d.p()
s=d.d
if(s<d.b){r=d.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]===93}else r=!1
if(r){d.d=s+1
return 0}s=b==null
q=s?d.w:b
p=a1>=0?B.c.R(a1,6):-1
for(r=d.a,o=r.length,n=p>=0,m=0;;){d.H(91)
d.p()
l=d.Y()
if(Math.abs(l)>34028234663852886e22)A.k(B.b)
d.p()
d.H(44)
d.p()
k=d.Y()
if(Math.abs(k)>34028234663852886e22)A.k(B.b)
d.p()
d.H(93)
if(n&&m>=p)throw A.b(B.b)
j=c+m*6+a0
if(s&&j+6>q.length){i=q.length
h=i*2
for(g=j+6;h<g;)h*=2
f=new Float32Array(h)
B.e.A(f,0,i,q)
d.w=f
q=f}q.$flags&2&&A.d(q)
i=q.length
if(!(j>=0&&j<i))return A.a(q,j)
q[j]=l
g=j+1
if(!(g<i))return A.a(q,g)
q[g]=k;++m
d.p()
g=d.d
if(!(g>=0&&g<o))return A.a(r,g)
e=r[g]
if(e===44){d.d=g+1
d.p()
continue}if(e===93){d.d=g+1
return m}throw A.b(B.b)}},
ce(a,b,c,d){var s,r,q=this
q.d=a
s=q.bI()
r=b*4
if(s<r||(s-r&1)===1)throw A.b(B.b)
A.o2(q.w,0,b)
if(c!=null)B.e.A(c,d,d+s,q.w)
return s},
d6(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k=this
k.d=a
s=e==null?k.w:e
r=k.a
if(!(a>=0&&a<r.length))return A.a(r,a)
if(r[a]===91){q=k.bI()
if(q<b)throw A.b(B.b)
r=!1
if(b===2)if(q>2){r=k.x
if(2>=r.length)return A.a(r,2)
r=r[2]!==c}if(r)throw A.b(B.b)
for(r=k.w,p=r.length,o=s.$flags|0,n=0;n<b;++n){m=f+n
if(!(n<p))return A.a(r,n)
l=r[n]
o&2&&A.d(s)
if(!(m>=0&&m<s.length))return A.a(s,m)
s[m]=l}return b}else{if(b!==1)throw A.b(B.b)
r=k.fC()
s.$flags&2&&A.d(s)
if(!(f>=0&&f<s.length))return A.a(s,f)
s[f]=r
return 1}},
fB(a,b){var s,r,q,p,o,n,m,l=this
l.d=a
s=l.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]===91){l.d=a+1
l.p()
q=l.d
if(q<l.b){if(!(q>=0&&q<r))return A.a(s,q)
q=s[q]===93}else q=!1
if(q)throw A.b(B.b)
for(p=0;;p=n){o=l.Y()
if(p>=8)throw A.b(B.b)
n=p+1
b.$flags&2&&A.d(b)
if(!(p<8))return A.a(b,p)
b[p]=o
l.p()
q=l.d
if(!(q>=0&&q<r))return A.a(s,q)
m=s[q]
if(m===44){l.d=q+1
l.p()
continue}if(m===93){l.d=q+1
return n}throw A.b(B.b)}}else{s=l.Y()
b.$flags&2&&A.d(b)
b[0]=s
return 1}},
ik(h9,i0,i1,i2,i3,i4,i5,i6,i7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6=this,h7=null,h8={}
t.W.a(i5)
t.e.a(i1)
h6.d=h9
h6.H(91)
h6.p()
s=h6.d
r=h6.b
if(s<r){q=h6.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]===93}else s=!1
if(s)throw A.b(B.b)
h8.a=0
for(s=h6.a,q=s.length;;){p=h8.a
o=h6.r
n=o.length
if(p>=n){m=new Int32Array(n*2)
B.f.A(m,0,p,o)
h6.r=m
p=m}else p=o
o=h8.a++
n=h6.d
p.$flags&2&&A.d(p)
if(!(o<p.length))return A.a(p,o)
p[o]=n
h6.B()
h6.p()
n=h6.d
if(!(n>=0&&n<q))return A.a(s,n)
l=s[n]
if(l===44){h6.d=n+1
h6.p()
continue}if(l===93){h6.d=n+1
break}throw A.b(B.b)}for(k=0,j=0;p=h8.a,j<p;++j){p=h6.r
if(!(j<p.length))return A.a(p,j)
h6.d=p[j]
h6.H(123)
h6.p()
p=h6.d
if(p<r){if(!(p>=0&&p<q))return A.a(s,p)
p=s[p]!==125}else p=!1
i=!1
h=!1
if(p)for(;;){g=h6.a9()
f=h6.a8(g)
h6.p()
h6.H(58)
h6.p()
p=f-g===1
if(p){if(!(g>=0&&g<q))return A.a(s,g)
o=s[g]===101}else o=!1
if(o){if(!h6.ar()){h6.B()
i=!0}}else{if(p){if(!(g>=0&&g<q))return A.a(s,g)
p=s[g]===104}else p=!1
if(p){if(!h6.ar())h=h6.Y()===1}else h6.B()}h6.p()
p=h6.d
if(!(p>=0&&p<q))return A.a(s,p)
l=s[p]
if(l===44){h6.d=p+1
h6.p()
continue}if(l===125){h6.d=p+1
break}throw A.b(B.b)}if(i){if(j===h8.a-1&&!h)throw A.b(B.b);++k}}o=h6.CW
e=o.fr
if(e==null||e.length<p){n=Math.max(16,p)
e=o.fr=new Float64Array(n)}d=o.fx
c=p*3
if(d==null||d.length<c){p=Math.max(48,c)
d=o.fx=new Int32Array(p)}h8.b=null
b=A.bu()
a=A.bu()
a0=A.bu()
a1=A.bu()
a2=h8.a
a3=new A.k7(h8,h6)
for(p=d.$flags|0,o=i3>0,n=e.$flags|0,a4=e.length,a5=i0===2,a6=!a5,a7=h6.c.d,a8=h6.as,a9=h6.Q,b0=h6.z,b1=h6.y,b2=t.S,b3=t.K,b4=!1,b5=0,b6=!1,b7=!0,b8=0,b9=0,j=0;j<h8.a;++j){c0=h6.r
if(!(j<c0.length))return A.a(c0,j)
h6.d=c0[j]
h6.H(123)
h6.p()
c0=h6.d
if(c0<r){if(!(c0>=0&&c0<q))return A.a(s,c0)
c0=s[c0]!==125}else c0=!1
c1=h7
c2=-1
c3=-1
c4=-1
c5=-1
c6=-1
c7=-1
c8=!1
if(c0)for(;;){g=h6.a9()
f=h6.a8(g)
h6.p()
h6.H(58)
h6.p()
c0=f-g
c9=c0===1
if(c9){if(!(g>=0&&g<q))return A.a(s,g)
d0=s[g]===116}else d0=!1
if(d0)c1=h6.Y()
else{if(c9){if(!(g>=0&&g<q))return A.a(s,g)
d0=s[g]===115}else d0=!1
if(d0){if(!h6.ar()){c2=h6.d
h6.B()}}else{if(c9){if(!(g>=0&&g<q))return A.a(s,g)
d0=s[g]===101}else d0=!1
if(d0){if(!h6.ar()){c3=h6.d
h6.B()}}else{if(c9){if(!(g>=0&&g<q))return A.a(s,g)
d0=s[g]===104}else d0=!1
if(d0){if(!h6.ar())c8=h6.Y()===1}else{if(c9){if(!(g>=0&&g<q))return A.a(s,g)
d0=s[g]===111}else d0=!1
if(d0){if(!h6.ar()){c4=h6.d
h6.B()}}else{if(c9){if(!(g>=0&&g<q))return A.a(s,g)
d0=s[g]===105}else d0=!1
if(d0){if(!h6.ar()){c5=h6.d
h6.B()}}else{c0=c0===2
d0=!1
if(c0){if(!(g>=0&&g<q))return A.a(s,g)
if(s[g]===116){d0=g+1
if(!(d0<q))return A.a(s,d0)
d0=s[d0]===111}}if(d0){if(!h6.ar()){c6=h6.d
h6.B()}}else{d0=!1
if(c0){if(!(g>=0&&g<q))return A.a(s,g)
if(s[g]===116){c0=g+1
if(!(c0<q))return A.a(s,c0)
c0=s[c0]===105}else c0=d0}else c0=d0
if(c0){if(!h6.ar()){c7=h6.d
h6.B()}}else{if(c9){if(!(g>=0&&g<q))return A.a(s,g)
c0=s[g]===110}else c0=!1
if(c0)h6.B()
else throw A.b(B.b)}}}}}}}}h6.p()
c0=h6.d
if(!(c0>=0&&c0<q))return A.a(s,c0)
l=s[c0]
if(l===44){h6.d=c0+1
h6.p()
continue}if(l===125){h6.d=c0+1
break}throw A.b(B.b)}if(c1==null)throw A.b(B.b)
c0=j===0
if(!c0){c9=j-1
if(!(c9>=0&&c9<a4))return A.a(e,c9)
c9=c1<=e[c9]}else c9=!1
if(c9)throw A.b(B.b)
n&2&&A.d(e)
if(!(j<a4))return A.a(e,j)
e[j]=c1
if(c6<0!==c7<0)throw A.b(B.b)
c9=c6>=0
if(c9){h6.d=c6
d1=h6.bI()
if(d1<2)throw A.b(B.b)
if(a6)for(d0=h6.w,d2=d0.length,d3=0;d3<d1;++d3){if(!(d3<d2))return A.a(d0,d3)
if(d0[d3]!==0)throw A.b(B.b)}d0=h6.w
d2=d0.length
if(0>=d2)return A.a(d0,0)
d4=d0[0]
if(1>=d2)return A.a(d0,1)
d5=d0[1]
if(d4!==0||d5!==0){d6=h8.b
if(d6==null)d6=a3.$0()
d0=j*4
d6.$flags&2&&A.d(d6)
d2=d6.length
if(!(d0<d2))return A.a(d6,d0)
d6[d0]=d4;++d0
if(!(d0<d2))return A.a(d6,d0)
d6[d0]=d5
b4=!0}}if(c7>=0){h6.d=c7
d1=h6.bI()
if(d1<2)throw A.b(B.b)
if(a6)for(d0=h6.w,d2=d0.length,d3=0;d3<d1;++d3){if(!(d3<d2))return A.a(d0,d3)
if(d0[d3]!==0)throw A.b(B.b)}d0=h6.w
d2=d0.length
if(0>=d2)return A.a(d0,0)
d4=d0[0]
if(1>=d2)return A.a(d0,1)
d5=d0[1]
if(d4!==0||d5!==0){d6=h8.b
if(d6==null)d6=a3.$0()
d0=j*4
d2=d0+2
d6.$flags&2&&A.d(d6)
d7=d6.length
if(!(d2<d7))return A.a(d6,d2)
d6[d2]=d4
d0+=3
if(!(d0<d7))return A.a(d6,d0)
d6[d0]=d5
b4=!0}}if(c0){if(c2<0)throw A.b(B.b)
if(i4){c0=h6.cd(c2,h7,0,-1,0,!1,h8.a,i5)
a.b=c0}else if(o){c0=h6.ce(c2,i3,h7,0)
a.b=c0}else{c0=h6.d6(c2,i0,i7,i2,h7,0)
a.b=c0}d0=h8.a
if(d0===1){d8=new Float32Array(c0)
B.e.A(d8,0,c0,h6.w)
return new A.F(d8,h7,!1,i2)}if(a7)d2=c0>=32
else d2=!1
if(d2)c0=(c0+3&4294967292)>>>0
a0.b=c0
c0=a1.b=(d0+k)*c0
d0=h6.CW
d9=d0.fy
if(d9!=null){d2=d9.length
d2=d2<c0}else d2=!0
if(d2){c0=Math.max(256,c0)
d9=d0.fy=new Float32Array(c0)}b.b=d9
c0=a.b
if(c0===a)A.k(A.u(""))
B.e.A(d9,0,c0,h6.w)
c0=a0.b
if(c0===a0)A.k(A.u(""))
d0=a.b
if(d0===a)A.k(A.u(""))
if(typeof c0!=="number")return c0.bi()
if(typeof d0!=="number")return A.O(d0)
if(c0>d0){d2=b.b
if(d2===b)A.k(A.u(""))
J.dI(d2,d0,c0,0)}}else{c0=a0.b
if(c0===a0)A.k(A.u(""))
if(typeof c0!=="number")return A.O(c0)
e0=j*c0
if(c2<0){c0=b.b
if(c0===b)A.k(A.u(""))
d0=a.b
if(d0===a)A.k(A.u(""))
if(typeof d0!=="number")return A.O(d0)
J.ly(c0,e0,e0+d0,c0,b5)}else if(i4){c0=b.b
if(c0===b)A.k(A.u(""))
d0=a.b
if(d0===a)A.k(A.u(""))
h6.cd(c2,c0,e0,d0,j,!1,h8.a,i5)}else if(o){c0=b.b
if(c0===b)A.k(A.u(""))
e1=h6.ce(c2,i3,c0,e0)
c0=a.b
if(c0===a)A.k(A.u(""))
if(e1!==c0)throw A.b(B.b)}else{c0=b.b
if(c0===b)A.k(A.u(""))
h6.d6(c2,i0,i7,i2,c0,e0)}c0=a0.b
if(c0===a0)A.k(A.u(""))
d0=a.b
if(d0===a)A.k(A.u(""))
if(typeof c0!=="number")return c0.bi()
if(typeof d0!=="number")return A.O(d0)
if(c0>d0){d2=b.b
if(d2===b)A.k(A.u(""))
J.dI(d2,e0+d0,e0+c0,0)}}e2=(c8?1:0)|8
if(c9)e2|=4
c0=a0.b
if(c0===a0)A.k(A.u(""))
if(typeof c0!=="number")return A.O(c0)
b5=j*c0
if(c3>=0){e3=a2+1
e0=a2*c0
if(i4){c0=b.b
if(c0===b)A.k(A.u(""))
c9=a.b
if(c9===a)A.k(A.u(""))
h6.cd(c3,c0,e0,c9,j,!0,h8.a,i5)}else if(o){c0=b.b
if(c0===b)A.k(A.u(""))
e1=h6.ce(c3,i3,c0,e0)
c0=a.b
if(c0===a)A.k(A.u(""))
if(e1!==c0)throw A.b(B.b)}else{c0=b.b
if(c0===b)A.k(A.u(""))
h6.d6(c3,i0,i7,i2,c0,e0)}c0=a0.b
if(c0===a0)A.k(A.u(""))
c9=a.b
if(c9===a)A.k(A.u(""))
if(typeof c0!=="number")return c0.bi()
if(typeof c9!=="number")return A.O(c9)
if(c0>c9){d0=b.b
if(d0===b)A.k(A.u(""))
J.dI(d0,e0+c9,e0+c0,0)}B.f.k(d,h8.a+j,e0)
e2=(e2|2)>>>0
b5=e0
a2=e3}else{c9=h8.a
d0=Math.min(j+1,c9-1)
B.f.k(d,c9+j,d0*c0)}c0=2*h8.a+j
p&2&&A.d(d)
c9=d.length
if(!(c0<c9))return A.a(d,c0)
d[c0]=0
if(!c8&&c4>=0&&c5>=0){e4=h6.fm(c4,b1,b0)
e5=h6.cx
e6=h6.fm(c5,a9,a8)
e7=h6.cx
e8=Math.max(Math.max(e4,e5),Math.max(e6,e7))
c0=!1
if(e8!==1){d0=a.b
if(d0===a)A.k(A.u(""))
if(e8!==d0)c0=!(a5&&e8===3)}if(c0)throw A.b(B.b)
c0=e4===1
d0=!0
if(!(!c0&&e4!==e8))if(!(e5!==1&&e5!==e8))if(!(e6!==1&&e6!==e8))d0=e7!==1&&e7!==e8
if(d0)throw A.b(B.b)
if(i6){d0=a.b
if(d0===a)A.k(A.u(""))}else{d0=a.b
if(d0===a)A.k(A.u(""))
d0=Math.min(A.kR(d0),1)}d1=Math.min(A.kR(d0),e8)
d0=h6.at
d2=d1*4
if(d0.length<d2){d0=Math.max(8,d2)
d0=new Float64Array(d0)
h6.at=d0}for(d2=e7===1,d7=e6===1,e9=e5===1,f0=0;f0<d1;++f0){d0=c0?0:f0
if(!(d0<8))return A.a(b1,d0)
f1=B.d.I(b1[d0],0,1)
d0=e9?0:f0
if(!(d0<8))return A.a(b0,d0)
f2=b0[d0]
d0=d7?0:f0
if(!(d0<8))return A.a(a9,d0)
f3=B.d.I(a9[d0],0,1)
d0=d2?0:f0
if(!(d0<8))return A.a(a8,d0)
f4=a8[d0]
f5=f0*4
d0=h6.at
d0.$flags&2&&A.d(d0)
f6=d0.length
if(!(f5<f6))return A.a(d0,f5)
d0[f5]=f1
f7=f5+1
if(!(f7<f6))return A.a(d0,f7)
d0[f7]=f2
f7=f5+2
if(!(f7<f6))return A.a(d0,f7)
d0[f7]=f3
f7=f5+3
if(!(f7<f6))return A.a(d0,f7)
d0[f7]=f4
if(f1!==f2||f3!==f4)e2=(e2&4294967287)>>>0}if((e2&8)===0){if(d1>1){c0=d0.length
f0=1
for(;;){if(!(f0<d1)){f8=!0
break}f5=f0*4
if(!(f5<c0))return A.a(d0,f5)
d2=d0[f5]
if(0>=c0)return A.a(d0,0)
d7=!0
if(d2===d0[0]){d2=f5+1
if(!(d2<c0))return A.a(d0,d2)
d2=d0[d2]
if(1>=c0)return A.a(d0,1)
if(d2===d0[1]){d2=f5+2
if(!(d2<c0))return A.a(d0,d2)
d2=d0[d2]
if(2>=c0)return A.a(d0,2)
if(d2===d0[2]){d2=f5+3
if(!(d2<c0))return A.a(d0,d2)
d2=d0[d2]
if(3>=c0)return A.a(d0,3)
d2=d2!==d0[3]}else d2=d7}else d2=d7}else d2=d7
if(d2){f8=!1
break}++f0}if(f8)d1=1}for(c0=h6.at,d0=c0.length,f0=0;f0<d1;++f0){d2=f0*4
d7=d2+1
if(!(d7<d0))return A.a(c0,d7)
f2=c0[d7]
d2+=3
if(!(d2<d0))return A.a(c0,d2)
f4=c0[d2]
if(!isFinite(f2)||Math.abs(f2)>1e15||!isFinite(f4)||Math.abs(f4)>1e15)b7=!1}c0=h6.CW
f9=c0.cy
if(f9==null){d0=new Float64Array(64)
f9=c0.cy=new A.fX(new A.dN(d0),A.A(b2,b3),new DataView(new ArrayBuffer(8)))}c0=h6.at
if(d1===1){d0=c0.length
if(0>=d0)return A.a(c0,0)
d2=c0[0]
if(1>=d0)return A.a(c0,1)
d7=c0[1]
if(2>=d0)return A.a(c0,2)
e9=c0[2]
if(3>=d0)return A.a(c0,3)
g0=f9.hv(d2,d7,e9,c0[3])}else g0=f9.h3(c0,d1*4)
c0=2*h8.a+j
if(!(c0<c9))return A.a(d,c0)
d[c0]=g0
e2=(e2|d1<<4)>>>0
if(d1>b8)b8=d1
if(g0>b9)b9=g0
b6=!0}}if(!(j<c9))return A.a(d,j)
d[j]=e2}if(!b4){h8.b=null
g1=i1==null?h7:i1.$0()
if(g1==null)g1=!0
for(s=d.length,g2=!1,j=0;r=h8.a,j<r;++j){if(!(j<s))return A.a(d,j)
q=d[j]
p&2&&A.d(d)
d[j]=(q&4294967291)>>>0
if(j<r-1&&(d[j]&1)===0){g3=!1
if(g1){q=a0.b
if(q===a0)A.k(A.u(""))
if(typeof q!=="number")return A.O(q)
g4=j*q
r+=j
if(!(r<s))return A.a(d,r)
g5=d[r]
g6=0
for(;;){r=a.b
if(r===a)A.k(A.u(""))
if(typeof r!=="number")return A.O(r)
if(!(g6<r)){g3=!0
break}r=b.b
if(r===b)A.k(A.u(""))
r=J.a1(r,g4+g6)
q=b.b
if(q===b)A.k(A.u(""))
if(r!==J.a1(q,g5+g6))break;++g6}}if(g3)d[j]=(d[j]|1)>>>0
else g2=!0}}if(!g2){for(q=2*r,j=0;j<r;++j){if(!(j<s))return A.a(d,j)
o=d[j]
p&2&&A.d(d)
d[j]=o&15
o=q+j
if(!(o<s))return A.a(d,o)
d[o]=0}b6=!1
b7=!0
b8=0
b9=0}}g7=k===0&&b8<16&&B.c.O(b9,2)<8388608
g8=h8.a
if(g7)for(s=d.length,r=2*g8,j=0;j<g8;++j){if(!(j<s))return A.a(d,j)
q=d[j]
o=r+j
if(!(o<s))return A.a(d,o)
o=B.c.O(d[o],2)
p&2&&A.d(d)
d[j]=(q&255|o<<8)>>>0}else g8*=3
g9=b6?h6.CW.cy.a:$.ht()
s=h6.CW
h0=s.db
if(h0==null)h0=s.db=A.ns(g9)
h1=h0.h5(e,h8.a)
s=b.a7()
r=a1.a7()
if(a7){q=a.a7()
if(typeof q!=="number")return q.bg()
q=q>=32}else q=!1
h2=h0.h6(s,r,q)
h3=h0.h2(d,g8)
s=h8.b
h4=s!=null?h0.h4(s,h8.a*4):-1
h5=A.lL(b.a7(),0,a1.a7())
s=h8.a
r=a.a7()
return new A.F(h7,A.hN(h0.a,g7,s,b7,h3,a7,a0.a7(),h4,h1,a1.a7(),h2,h5,r),a7,i2)},
fm(a,b,c){var s,r,q,p,o,n,m,l,k,j=this
j.d=a
j.H(123)
j.p()
s=j.d
if(s<j.b){r=j.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=-1
p=-1
if(s)for(s=j.a,r=s.length;;){o=j.a9()
n=j.a8(o)
j.p()
j.H(58)
j.p()
m=n-o===1
if(m){if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]===120}else l=!1
if(l)q=j.fB(j.d,b)
else{if(m){if(!(o>=0&&o<r))return A.a(s,o)
m=s[o]===121}else m=!1
if(m)p=j.fB(j.d,c)
else throw A.b(B.b)}j.p()
m=j.d
if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]
if(k===44){j.d=m+1
j.p()
continue}if(k===125){j.d=m+1
break}throw A.b(B.b)}if(q<=0||p<=0)throw A.b(B.b)
j.cx=p
return q}}
A.ka.prototype={
$0(){return this.a.a!=null},
$S:10}
A.kb.prototype={
$1(a){return this.a.a=a},
$S:76}
A.kc.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j=t.u
j.a(a)
for(s=J.B(a),r=t.t,q=t.o,p=t.j,o=this.b,n=this.a,m=0;m<s.gm(a);++m){l=s.h(a,m)
if(l instanceof A.L){B.a.j(o,l)
n.ap(1)}else if(l instanceof A.M){k=l.a
this.$1(p.b(k)?j.a(k):A.h([r.a(k)],q))}}},
$S:11}
A.k9.prototype={
$4(a,b,c,d){var s,r,q,p,o,n,m=this.a
if(!m.c){s=m.a=d
m.c=!0}else{s=m.a
if(d!==s)m.b=!0}if(a>=0)r=m.b||m.d!=null
else r=!1
if(r){q=m.d
if(q==null){r=c*2
p=m.d=new Uint8Array(r)
o=s?1:2
for(n=0;n<a;++n){m=n*2
if(!(m<r))return A.a(p,m)
p[m]=o}if(b){m=a*2
if(!(m>=0&&m<r))return A.a(p,m)
p[m]=o}q=p}m=b?1:0
m=a*2+m
s=d?1:2
q.$flags&2&&A.d(q)
if(!(m>=0&&m<q.length))return A.a(q,m)
q[m]=s}},
$S:77}
A.k8.prototype={
$0(){return!this.a.b},
$S:10}
A.k7.prototype={
$0(){var s,r=this.b.CW,q=r.go,p=this.a,o=p.a*4
if(q==null||q.length<o){s=Math.max(64,o)
q=r.go=new Float32Array(s)}else B.e.aw(q,0,o,0)
return p.b=q},
$S:21}
A.aJ.prototype={
gm(a){return this.c}}
A.ca.prototype={}
A.bc.prototype={}
A.c8.prototype={}
A.c9.prototype={}
A.jS.prototype={
fc(a){var s=this.at,r=a===0?0:a
s.$flags&2&&A.d(s,13)
s.setFloat64(0,r,!0)
return(s.getUint32(0,!0)*2654435761^s.getUint32(4,!0))>>>0},
iZ(a,b){var s,r,q,p,o,n
if(typeof a=="number"&&typeof b=="number"){s=(this.fc(a)*16777619^this.fc(b))>>>0
r=this.as
q=r.h(0,s)
if(q instanceof A.bc){if(J.p(q.a,a)&&J.p(q.b,b))return q
p=new A.bc(a,b)
r.k(0,s,A.h([q,p],t.b3))
return p}else if(t.c_.b(q)){for(o=0;o<q.length;++o){n=q[o]
if(J.p(n.a,a)&&J.p(n.b,b))return n}p=new A.bc(a,b)
B.a.j(q,p)
return p}p=new A.bc(a,b)
r.k(0,s,p)
return p}return new A.bc(a,b)},
F(){var s,r,q=this,p=q.a,o=q.b,n=q.d
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r!==32&&r!==9&&r!==10&&r!==13)break;++n}q.d=n},
aP(a){var s,r,q=this,p=null,o=q.d
if(o>=q.b)throw A.b(A.r("Unexpected end of JSON at "+o,p,p))
s=q.a
if(!(o>=0&&o<s.length))return A.a(s,o)
r=s[o]
if(r===123)return q.ja(a)
if(r===91)return q.j6(a)
if(r===34){if(q.c&&a==="nm"){q.dz()
return""}if(a==="ty"||a==="mode")return q.ft(!0,!0)
return q.aW(!1)}if(r===116){q.fu()
return!0}if(r===102){q.fo()
return!1}if(r===110)return q.fp()
if(r>=48&&r<=57||r===45)return q.fq()
throw A.b(A.r("Unexpected byte "+r+" at "+o,p,p))},
b_(){var s,r,q,p,o,n=this,m=null,l="JSON nesting depth exceeds 256 at ",k=n.d,j=n.b
if(k>=j)throw A.b(A.r("Unexpected end of JSON at "+k,m,m))
s=n.a
r=s.length
if(!(k>=0&&k<r))return A.a(s,k)
q=s[k]
if(q===34){n.dz()
return}if(q>=48&&q<=57||q===45){n.fq()
return}if(q===116){n.fu()
return}if(q===102){n.fo()
return}if(q===110){n.fp()
return}if(q===91){if(++n.e>256)throw A.b(A.r(l+k,m,m))
n.d=k+1
n.F()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]===93}else p=!1
if(p){n.d=k+1;--n.e
return}for(;;){n.b_()
n.F()
k=n.d
if(k>=j)throw A.b(A.r("Unterminated array at "+k,m,m))
if(!(k>=0&&k<r))return A.a(s,k)
o=s[k]
if(o===44){n.d=k+1
n.F()
continue}if(o===93){n.d=k+1;--n.e
return}throw A.b(A.r('Expected "," or "]" at '+k,m,m))}}if(q===123){if(++n.e>256)throw A.b(A.r(l+n.d,m,m));++n.d
n.F()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]===125}else p=!1
if(p){n.d=k+1;--n.e
return}for(;;){k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]!==34}else p=!0
if(p)throw A.b(A.r("Expected object key at "+k,m,m))
n.dz()
n.F()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]!==58}else p=!0
if(p)throw A.b(A.r('Expected ":" at '+k,m,m))
n.d=k+1
n.F()
n.b_()
n.F()
k=n.d
if(k>=j)throw A.b(A.r("Unterminated object at "+k,m,m))
if(!(k>=0&&k<r))return A.a(s,k)
o=s[k]
if(o===44){n.d=k+1
n.F()
continue}if(o===125){n.d=k+1;--n.e
return}throw A.b(A.r('Expected "," or "}" at '+k,m,m))}}throw A.b(A.r("Unexpected byte "+q+" at "+n.d,m,m))},
bp(a){var s,r,q,p,o,n,m,l,k=this,j=null
t.P.a(a)
for(s=k.c,r=k.b,q=k.a,p=q.length;;){o=k.d
if(o>=r)throw A.b(A.r("Unterminated object at "+o,j,j))
if(!(o>=0&&o<p))return A.a(q,o)
n=q[o]
if(n===125){k.d=o+1;--k.e
return a}if(n!==44)throw A.b(A.r('Expected "," or "}" at '+o,j,j))
k.d=o+1
k.F()
o=k.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
m=q[o]!==34}else m=!0
if(m)throw A.b(A.r("Expected object key at "+o,j,j))
l=k.aW(!0)
k.F()
o=k.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
m=q[o]!==58}else m=!0
if(m)throw A.b(A.r('Expected ":" at '+o,j,j))
k.d=o+1
k.F()
if(s)o=l==="nm"||l==="ix"||l==="np"||l==="cix"
else o=!1
if(o)k.b_()
else a.k(0,l,k.aP(l))
k.F()}},
j8(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null
for(s=f.a,r=s.length,q=f.b,p=e,o=p,n=!1,m=!1;;){l=f.d
if(l<q){if(!(l>=0&&l<r))return A.a(s,l)
k=s[l]!==34}else k=!0
if(k)throw A.b(A.r("Expected object key at "+l,e,e))
j=f.aW(!0)
f.F()
l=f.d
if(l<q){if(!(l>=0&&l<r))return A.a(s,l)
k=s[l]!==58}else k=!0
if(k)throw A.b(A.r('Expected ":" at '+l,e,e))
f.d=l+1
f.F()
l=j==="x"
i=f.aP(l||j==="y"?"_easeXY":j)
f.F()
if(l){o=i
n=!0}else{if(j!=="y"){h=A.A(t.N,t.z)
if(n)h.k(0,"x",o)
if(m)h.k(0,"y",p)
h.k(0,j,i)
return f.bp(h)}p=i
m=!0}l=f.d
if(l>=q)throw A.b(A.r("Unterminated object at "+l,e,e))
if(!(l>=0&&l<r))return A.a(s,l)
g=s[l]
if(g===44){f.d=l+1
f.F()
continue}if(g===125){f.d=l+1;--f.e
return f.iZ(o,p)}throw A.b(A.r('Expected "," or "}" at '+l,e,e))}},
fl(b9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this,b6=null,b7="Unterminated object at ",b8='Expected "," or "}" at '
for(s=b5.a,r=s.length,q=b5.b,p=b9,o=b6,n=o,m=n,l=m,k=l,j=k,i=j,h=0,g=0,f=0,e=-1,d=-1,c=-1,b=!1,a=!1,a0=!1,a1=!1;;){if(p!=null){a2=p
p=b6}else{a3=b5.d
if(a3<q){if(!(a3>=0&&a3<r))return A.a(s,a3)
a4=s[a3]!==34}else a4=!0
if(a4)throw A.b(A.r("Expected object key at "+a3,b6,b6))
a2=b5.aW(!0)}b5.F()
a3=b5.d
if(a3<q){if(!(a3>=0&&a3<r))return A.a(s,a3)
a4=s[a3]!==58}else a4=!0
if(a4)throw A.b(A.r('Expected ":" at '+a3,b6,b6))
b5.d=a3+1
b5.F()
a3=a2==="v"
a4=!1
if(a3||a2==="i"||a2==="o"){a5=b5.d
if(a5<q){if(!(a5>=0&&a5<r))return A.a(s,a5)
a4=s[a5]===91}}a6=!0
a7=!0
a8=!0
if(a4){a9=b5.d
if(++b5.e>256)throw A.b(A.r("JSON nesting depth exceeds 256 at "+a9,b6,b6))
b5.d=a9+1
b5.F()
a4=b5.d
if(a4<q){if(!(a4>=0&&a4<r))return A.a(s,a4)
a4=s[a4]===91}else a4=!1
if(a4)if(b5.fV()){--b5.e
a4=b5.y
a4.toString
b0=b5.z
b1=b5.Q
if(a3){a=a6
e=b1
h=b0
m=a4}else if(a2==="i"){a0=a7
d=b1
g=b0
n=a4}else{a1=a8
c=b1
f=b0
o=a4}b5.F()
a3=b5.d
if(a3>=q)throw A.b(A.r(b7+a3,b6,b6))
if(!(a3>=0&&a3<r))return A.a(s,a3)
b2=s[a3]
if(b2===44){b5.d=a3+1
b5.F()
continue}if(b2===125){b5.d=a3+1;--b5.e
s=m!=null
if(s&&n!=null&&o!=null&&e===d&&e===c)return new A.c8(i,b6,b6,b6,m,h,n,g,o,f,e)
if(j==null)s=s?new A.aJ(m,h,e):b6
else s=j
if(k==null)r=n!=null?new A.aJ(n,g,d):b6
else r=k
if(l==null)q=o!=null?new A.aJ(o,f,c):b6
else q=l
return new A.c8(i,s,r,q,b6,0,b6,0,b6,0,-1)}throw A.b(A.r(b8+a3,b6,b6))}--b5.e
b5.d=a9}b3=b5.aP(a2)
b5.F()
if(a2==="c"){i=b3
b=!0}else if(a3){a=a6
j=b3}else if(a2==="i"){a0=a7
k=b3}else{if(a2!=="o"){b4=A.A(t.N,t.z)
if(b)b4.k(0,"c",i)
if(a){if(j==null)s=m!=null?new A.aJ(m,h,e):b6
else s=j
b4.k(0,"v",s)}if(a0){if(k==null)s=n!=null?new A.aJ(n,g,d):b6
else s=k
b4.k(0,"i",s)}if(a1){if(l==null)s=o!=null?new A.aJ(o,f,c):b6
else s=l
b4.k(0,"o",s)}b4.k(0,a2,b3)
return b5.bp(b4)}a1=a8
l=b3}a3=b5.d
if(a3>=q)throw A.b(A.r(b7+a3,b6,b6))
if(!(a3>=0&&a3<r))return A.a(s,a3)
b2=s[a3]
if(b2===44){b5.d=a3+1
b5.F()
continue}if(b2===125){b5.d=a3+1;--b5.e
s=m!=null
if(s&&n!=null&&o!=null&&e===d&&e===c)return new A.c8(i,b6,b6,b6,m,h,n,g,o,f,e)
if(j==null)s=s?new A.aJ(m,h,e):b6
else s=j
if(k==null)r=n!=null?new A.aJ(n,g,d):b6
else r=k
if(l==null)q=o!=null?new A.aJ(o,f,c):b6
else q=l
return new A.c8(i,s,r,q,b6,0,b6,0,b6,0,-1)}throw A.b(A.r(b8+a3,b6,b6))}},
j7(){return this.fl(null)},
j9(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=null
for(s=a6.a,r=s.length,q=a6.b,p=a7,o=p,n=o,m=n,l=m,k=l,j=k,i=j,h=!1,g=!1,f=!1,e=!1,d=!1,c=!1,b=!1,a=!1;;){a0=a6.d
if(a0<q){if(!(a0>=0&&a0<r))return A.a(s,a0)
a1=s[a0]!==34}else a1=!0
if(a1)throw A.b(A.r("Expected object key at "+a0,a7,a7))
a2=a6.aW(!0)
a6.F()
a0=a6.d
if(a0<q){if(!(a0>=0&&a0<r))return A.a(s,a0)
a1=s[a0]!==58}else a1=!0
if(a1)throw A.b(A.r('Expected ":" at '+a0,a7,a7))
a6.d=a0+1
a6.F()
if(a2==="n")a6.b_()
else{a0=a2==="i"
a3=a6.aP(a0||a2==="o"?"_ease":a2)
if(a2==="t"){i=a3
h=!0}else if(a2==="s"){j=a3
g=!0}else if(a2==="e"){k=a3
f=!0}else if(a2==="h"){l=a3
e=!0}else if(a0){m=a3
d=!0}else if(a2==="o"){n=a3
c=!0}else if(a2==="ti"){o=a3
b=!0}else{if(a2!=="to"){a4=A.A(t.N,t.z)
if(h)a4.k(0,"t",i)
if(g)a4.k(0,"s",j)
if(f)a4.k(0,"e",k)
if(e)a4.k(0,"h",l)
if(d)a4.k(0,"i",m)
if(c)a4.k(0,"o",n)
if(b)a4.k(0,"ti",o)
if(a)a4.k(0,"to",p)
a4.k(0,a2,a3)
a6.F()
return a6.bp(a4)}p=a3
a=!0}}a6.F()
a0=a6.d
if(a0>=q)throw A.b(A.r("Unterminated object at "+a0,a7,a7))
if(!(a0>=0&&a0<r))return A.a(s,a0)
a5=s[a0]
if(a5===44){a6.d=a0+1
a6.F()
continue}if(a5===125){a6.d=a0+1;--a6.e
return new A.c9(i,j,k,l,m,n,o,p)}throw A.b(A.r('Expected "," or "}" at '+a0,a7,a7))}},
fs(a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=null
for(s=b.b,r=b.a,q=r.length,p=a0,o=a,n=o,m=n,l=m,k=!1,j=!1,i=!1,h=!1;;){b.F()
g=b.d
if(g<s){if(!(g>=0&&g<q))return A.a(r,g)
f=r[g]!==58}else f=!0
if(f)throw A.b(A.r('Expected ":" at '+g,a,a))
b.d=g+1
b.F()
if(p==="ix")b.b_()
else{e=b.aP(p)
if(p==="a"){l=e
k=!0}else if(p==="k"){m=e
j=!0}else if(p==="x"){n=e
i=!0}else{if(p!=="l"){d=A.A(t.N,t.z)
if(k)d.k(0,"a",l)
if(j)d.k(0,"k",m)
if(i)d.k(0,"x",n)
if(h)d.k(0,"l",o)
if(b.c)s=p==="nm"||p==="np"||p==="cix"
else s=!1
if(!s)d.k(0,p,e)
b.F()
return b.bp(d)}o=e
h=!0}}b.F()
g=b.d
if(g>=s)throw A.b(A.r("Unterminated object at "+g,a,a))
if(!(g>=0&&g<q))return A.a(r,g)
c=r[g]
if(c===44){b.d=g+1
b.F()
g=b.d
if(g<s){if(!(g>=0&&g<q))return A.a(r,g)
f=r[g]!==34}else f=!0
if(f)throw A.b(A.r("Expected object key at "+g,a,a))
p=b.aW(!0)
continue}if(c===125){b.d=g+1;--b.e
if(j)return new A.ca(l,m,n)
d=A.A(t.N,t.z)
if(k)d.k(0,"a",l)
if(i)d.k(0,"x",n)
if(h)d.k(0,"l",o)
return d}throw A.b(A.r('Expected "," or "}" at '+g,a,a))}},
ja(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e="Expected object key at ",d='Expected ":" at '
if(++g.e>256)throw A.b(A.r("JSON nesting depth exceeds 256 at "+g.d,f,f));++g.d
g.F()
s=g.d
r=g.b
if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===125}else q=!1
if(q){g.d=s+1;--g.e
return A.A(t.N,t.z)}q=g.c
if(q&&a!=="slots"){if(a==="_kf")return g.j9()
if(a==="_bez")return g.j7()
if(a==="_ease")return g.j8()
if(a==="k"){if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]!==34}else q=!0
if(q)throw A.b(A.r(e+s,f,f))
p=g.aW(!0)
if(p==="a"||p==="k"||p==="ix"||p==="l")return g.fs(p)
if(p==="c"||p==="v"||p==="i"||p==="o")return g.fl(p)
g.F()
s=g.d
if(s<r){r=g.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]!==58}else r=!0
if(r)throw A.b(A.r(d+s,f,f))
g.d=s+1
g.F()
o=A.A(t.N,t.z)
if(p==="nm"||p==="np"||p==="cix")g.b_()
else o.k(0,p,g.aP(p))
g.F()
return g.bp(o)}if(a!=null){if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]!==34}else q=!0
if(q)throw A.b(A.r(e+s,f,f))
p=g.aW(!0)
if(p==="a"||p==="k"||p==="ix"||p==="l")return g.fs(p)
g.F()
s=g.d
if(s<r){r=g.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]!==58}else r=!0
if(r)throw A.b(A.r(d+s,f,f))
g.d=s+1
g.F()
o=A.A(t.N,t.z)
if(p==="nm"||p==="np"||p==="cix")g.b_()
else o.k(0,p,g.aP(p))
g.F()
return g.bp(o)}}o=A.A(t.N,t.z)
for(s=g.a,n=s.length,m=a==="slots",l=!m;;){k=g.d
if(k<r){if(!(k>=0&&k<n))return A.a(s,k)
j=s[k]!==34}else j=!0
if(j)throw A.b(A.r(e+k,f,f))
i=g.aW(!0)
g.F()
k=g.d
if(k<r){if(!(k>=0&&k<n))return A.a(s,k)
j=s[k]!==58}else j=!0
if(j)throw A.b(A.r(d+k,f,f))
g.d=k+1
g.F()
k=!1
if(q)if(l)k=i==="nm"||i==="ix"||i==="np"||i==="cix"
if(k)g.b_()
else o.k(0,i,g.aP(m?f:i))
g.F()
k=g.d
if(k>=r)throw A.b(A.r("Unterminated object at "+k,f,f))
if(!(k>=0&&k<n))return A.a(s,k)
h=s[k]
if(h===44){g.d=k+1
g.F()
continue}if(h===125){g.d=k+1;--g.e
return o}throw A.b(A.r('Expected "," or "}" at '+k,f,f))}},
j6(a){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=null
if(++h.e>256)throw A.b(A.r("JSON nesting depth exceeds 256 at "+h.d,g,g))
s=++h.d
h.F()
r=h.d
q=h.b
p=r<q
if(p){o=h.a
if(!(r>=0&&r<o.length))return A.a(o,r)
o=o[r]===93}else o=!1
if(o){h.d=r+1;--h.e
return[]}o=!1
if(a==="v"||a==="i"||a==="o")if(p){p=h.a
if(!(r>=0&&r<p.length))return A.a(p,r)
r=p[r]===91}else r=o
else r=o
if(r){n=h.jO()
if(n!=null){--h.e
return n}h.d=s
h.F()}r=h.d
if(r<q){p=h.a
if(!(r>=0&&r<p.length))return A.a(p,r)
m=p[r]}else m=0
if(m>=48&&m<=57||m===45){r=a==="k"||a==="s"||a==="e"||a==="to"||a==="ti"
l=h.jN(r,a==="_easeXY")
if(l!=null){--h.e
return l}h.d=s
h.F()}if(a==="k")k="_kf"
else k=a==="s"||a==="e"?"_bez":g
j=[]
for(s=h.a,r=s.length;;){j.push(h.aP(k))
h.F()
p=h.d
if(p>=q)throw A.b(A.r("Unterminated array at "+p,g,g))
if(!(p>=0&&p<r))return A.a(s,p)
i=s[p]
if(i===44){h.d=p+1
h.F()
continue}if(i===93){h.d=p+1;--h.e
return j}throw A.b(A.r('Expected "," or "]" at '+p,g,g))}},
fV(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.f,d=f.a,c=f.b
for(s=d.length,r=0;;){q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==91}else p=!0
if(p)return!1
f.d=q+1
f.F()
o=f.dE()
if(o==null||Math.abs(o)>34028234663852886e22)return!1
f.F()
q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==44}else p=!0
if(p)return!1
f.d=q+1
f.F()
n=f.dE()
if(n==null||Math.abs(n)>34028234663852886e22)return!1
f.F()
q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==93}else p=!0
if(p)return!1
f.d=q+1
m=r*2
q=e.length
if(m+2>q){l=new Float32Array(q*2)
B.e.A(l,0,m,e)
f.f=l
e=l}e.$flags&2&&A.d(e)
q=e.length
if(!(m<q))return A.a(e,m)
e[m]=o
p=m+1
if(!(p<q))return A.a(e,p)
e[p]=n;++r
f.F()
q=f.d
if(q>=c)return!1
if(!(q>=0&&q<s))return A.a(d,q)
k=d[q]
if(k===44){f.d=q+1
f.F()
continue}if(k===93){f.d=q+1
j=r*2
if(j<=2048){i=f.w
if(i==null||f.x+j>2048){i=f.w=new Float32Array(2048)
f.x=0}h=f.x
s=h+j
B.e.A(i,h,s,e)
f.x=s
f.y=i
f.z=h
f.Q=r
return!0}g=new Float32Array(j)
B.e.A(g,0,j,e)
f.y=g
f.z=0
f.Q=r
return!0}return!1}},
jO(){var s,r=this
if(!r.fV())return null
s=r.y
s.toString
return new A.aJ(s,r.z,r.Q)},
jN(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.r,f=h.a,e=h.b
for(s=f.length,r=0;;r=n){q=h.dE()
if(q==null)return null
p=g.length
if(r>=p){o=new Float64Array(p*2)
B.l.A(o,0,r,g)
h.r=o
g=o}n=r+1
g.$flags&2&&A.d(g)
p=g.length
if(!(r<p))return A.a(g,r)
g[r]=q
h.F()
m=h.d
if(m>=e)return null
if(!(m>=0&&m<s))return A.a(f,m)
l=f[m]
if(l===44){h.d=m+1
h.F()
continue}if(l===93){h.d=m+1
if(b&&n===1){if(0>=p)return A.a(g,0)
return g[0]}if(a){j=0
for(;;){if(!(j<n)){k=!0
break}if(!(j<p))return A.a(g,j)
if(Math.abs(g[j])>34028234663852886e22){k=!1
break}++j}if(k){i=new Float32Array(n)
for(j=0;j<n;++j){if(!(j<p))return A.a(g,j)
s=g[j]
if(!(j<n))return A.a(i,j)
i[j]=s}return i}}i=new Float64Array(n)
B.l.A(i,0,n,g)
return i}return null}},
dE(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=g.a,d=g.b,c=g.d
if(c>=d)return f
s=e.length
if(!(c>=0&&c<s))return A.a(e,c)
r=e[c]===45
if(r){q=c+1
if(q>=d)return f}else q=c
if(!(q<s))return A.a(e,q)
p=e[q]
if(p<48||p>57)return f
o=0
n=0
if(p===48){++q
if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]
m=m>=48&&m<=57}else m=!1
if(m)return f}else while(q<d){if(!(q<s))return A.a(e,q)
l=e[q]-48
if(l<0||l>9)break
if(n<15)o=o*10+l;++n;++q}k=n>15
if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]===46}else m=!1
j=0
if(m){++q
for(i=q;i<d;){if(!(i<s))return A.a(e,i)
l=e[i]-48
if(l<0||l>9)break
if(n<15){o=o*10+l;++j}else k=!0;++n;++i}if(i===q)return f
q=i}if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]
m=m===101||m===69}else m=!1
if(m){++q
if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]
m=m===43||m===45}else m=!1
if(m)++q
i=q
for(;;){if(i<d){if(!(i<s))return A.a(e,i)
m=e[i]
m=m>=48&&m<=57}else m=!1
if(!m)break;++i}if(i===q)return f
h=A.fD(A.cb(e,c,i))
if(h==null||!isFinite(h))return f
g.d=i
return h}if(k){h=A.fD(A.cb(e,c,q))
if(h==null||!isFinite(h))return f
g.d=q
return h}g.d=q
if(j===0)h=o
else{if(!(j<16))return A.a(B.v,j)
h=o/B.v[j]}return r?-h:h},
fq(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c="Invalid number at ",b=null,a="Non-finite JSON number at ",a0=d.a,a1=d.b,a2=d.d,a3=a0.length
if(!(a2>=0&&a2<a3))return A.a(a0,a2)
s=a0[a2]===45
if(s){r=a2+1
if(r>=a1)throw A.b(A.r(c+a2,b,b))}else r=a2
if(!(r<a3))return A.a(a0,r)
q=a0[r]
if(q<48||q>57)throw A.b(A.r(c+a2,b,b))
p=0
o=0
if(q===48){++r
if(r<a1){if(!(r<a3))return A.a(a0,r)
n=a0[r]
n=n>=48&&n<=57}else n=!1
if(n)throw A.b(A.r("Leading zero in number at "+a2,b,b))}else while(r<a1){if(!(r<a3))return A.a(a0,r)
m=a0[r]-48
if(m<0||m>9)break
if(o<15)p=p*10+m;++o;++r}l=o>15
if(r<a1){if(!(r<a3))return A.a(a0,r)
k=a0[r]===46}else k=!1
j=0
if(k){++r
for(i=r;i<a1;){if(!(i<a3))return A.a(a0,i)
m=a0[i]-48
if(m<0||m>9)break
if(o<15){p=p*10+m;++j}else l=!0;++o;++i}if(i===r)throw A.b(A.r("Invalid fraction at "+a2,b,b))
r=i}if(r<a1){if(!(r<a3))return A.a(a0,r)
n=a0[r]
n=n===101||n===69}else n=!1
if(n){++r
if(r<a1){if(!(r<a3))return A.a(a0,r)
n=a0[r]
n=n===43||n===45}else n=!1
if(n)++r
i=r
for(;;){if(i<a1){if(!(i<a3))return A.a(a0,i)
n=a0[i]
n=n>=48&&n<=57}else n=!1
if(!n)break;++i}if(i===r)throw A.b(A.r("Invalid exponent at "+a2,b,b))
r=i
k=!0
l=!0}d.d=r
if(!k&&!l){if(s&&p===0)return-0.0
return s?-p:p}if(l){h=A.cb(a0,a2,r)
if(k){g=A.og(h)
if(!isFinite(g))throw A.b(A.r(a+a2,b,b))
return g}f=A.n8(h,b)
if(f!=null)return f
e=A.og(h)
if(!isFinite(e))throw A.b(A.r(a+a2,b,b))
return e}if(j===0)g=p
else{if(!(j<16))return A.a(B.v,j)
g=p/B.v[j]}return s?-g:g},
dz(){var s,r,q,p=this,o=null,n=p.a,m=p.b,l=++p.d
for(s=n.length,r=l;r<m;){if(!(r>=0&&r<s))return A.a(n,r)
q=n[r]
if(q===34){p.d=r+1
return}if(q===92){p.fn(l-1)
return}if(q<32)throw A.b(A.r(u.f+r,o,o));++r}throw A.b(A.r("Unterminated string at "+l,o,o))},
ft(a,b){var s,r,q,p,o,n,m,l=this,k=null,j=l.a,i=l.b,h=++l.d
for(s=j.length,r=h,q=0;r<i;){if(!(r>=0&&r<s))return A.a(j,r)
p=j[r]
if(p===34){l.d=r+1
o=r-h
if(o===0)return""
n=(q&128)===0
if(a&&n){m=b?A.qj(j,h,o):A.qi(j,h,o)
if(m!=null)return m}if(n)return A.cb(j,h,r)
s=t.L.a(A.iu(j,h,r))
return new A.hf(!1).eT(s,0,k,!0)}if(p===92)return l.fn(h-1)
if(p<32)throw A.b(A.r(u.f+r,k,k))
q|=p;++r}throw A.b(A.r("Unterminated string at "+h,k,k))},
aW(a){return this.ft(a,!1)},
fn(a){var s,r,q=null,p=this.a,o=this.b,n=a+1
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r===92){n+=2
continue}if(r===34){s=n+1
this.d=s
s=t.L.a(A.iu(p,a,s))
return A.E(B.z.bR(new A.hf(!1).eT(s,0,q,!0),q))}++n}throw A.b(A.r("Unterminated escaped string at "+a,q,q))},
fu(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===114){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===117){m=o+3
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===101}}}if(m){p.d=n
return!0}throw A.b(A.r("Invalid token at "+o,null,null))},
fo(){var s,r,q,p=this,o=p.d,n=o+5,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===97){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===108){r=o+3
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===115){m=o+4
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===101}}}}if(m){p.d=n
return!1}throw A.b(A.r("Invalid token at "+o,null,null))},
fp(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===117){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===108){m=o+3
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===108}}}if(m){p.d=n
return null}throw A.b(A.r("Invalid token at "+o,null,null))}}
A.fP.prototype={}
A.dS.prototype={
bo(){return"FastLottieCompliance."+this.b}}
A.dU.prototype={
E(a){return this.b+" at "+this.a}}
A.c3.prototype={
M(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.c3&&A.kX(b)===A.kX(r)&&b.b.M(0,r.b)&&b.c===r.c&&b.d===r.d&&b.e===r.e
else s=!0
return s},
ga0(a){var s=this
return A.cD(A.kX(s),null,s.b,s.c,s.d,s.e)}}
A.au.prototype={
bo(){return"LottieProperty."+this.b}}
A.c5.prototype={
bo(){return"LottieOperation."+this.b}}
A.bG.prototype={
bo(){return"LottieSelector."+this.b}}
A.bH.prototype={
M(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.bH&&r.a===b.a&&r.c==b.c&&A.hh(r.b,b.b)
else s=!0
return s},
ga0(a){return A.cD(this.a,this.c,A.eg(this.b),B.h,B.h,B.h)}}
A.bI.prototype={
hZ(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=null
if(this.a.c!=null&&this.b!==B.n)throw A.b(A.a2("Original color selectors only replace solid colors",j))
s=this.b
A:{if(B.B===s||B.w===s){r=2
break A}if(B.x===s){r=J.ah(c)
break A}r=1
break A}q=J.B(c)
p=!0
if(!q.gS(c))if(e.length===J.ah(f)){p=q.gm(c)
o=e.length
r=p!==r*(o===0?1:o)}else r=p
else r=p
if(r)throw A.b(A.a2("Invalid property sample count",j))
for(r=e.length,n=0;n<r;++n){p=e[n]
if(isFinite(p))p=n>0&&p<=e[n-1]
else p=!0
if(p)throw A.b(A.a2("Keyframes must increase",j))}for(r=q.gG(c),q=s!==B.n,p=s===B.r,o=s===B.D,m=s===B.x;r.u();){l=r.gD()
if(!isFinite(l)||Math.abs(l)>34e35)throw A.b(A.fc(l,"sample",j))
if(p)k=l<0||l>1
else k=!1
if(!k)k=o&&l<0
else k=!0
if(k)throw A.b(A.lW(l,s.b))
if(!q||m){A.j(l)
if(l<0||l>16777215)A.k(A.al(l,0,16777215,"rgb",j))}}},
M(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.bI&&r.a.M(0,b.a)&&r.b===b.b&&r.c===b.c&&A.hh(r.d,b.d)&&A.hh(r.e,b.e)&&A.hh(r.f,b.f)
else s=!0
return s},
ga0(a){var s=this
return A.cD(s.a,s.b,s.c,A.eg(s.d),A.eg(s.e),A.eg(s.f))}}
A.dT.prototype={
gbA(){var s=this.b
return s.length!==0&&B.a.aX(s,new A.hF())},
M(a,b){var s
if(b==null)return!1
if(this!==b)s=b instanceof A.dT&&A.hh(this.b,b.b)
else s=!0
return s},
ga0(a){var s=this.b,r=this.a
return s.length===0?B.as.ga0(r):A.cD(r,A.eg(s),B.h,B.h,B.h,B.h)}}
A.hF.prototype={
$1(a){t.g6.a(a)
return a.a.a!==B.y||a.b!==B.n},
$S:78}
A.hE.prototype={
$1(a){return A.du(a)},
$S:79}
A.dN.prototype={}
A.e0.prototype={}
A.hM.prototype={
jw(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=null,b=d.z
if(b==null)return c
if(!(a<b.length))return A.a(b,a)
s=b[a]
if(s!=null)return s.b.length===0?c:s
r=d.x
q=!0
if(r>=0)if(a<d.b-1)if(!d.hw(a)){q=d.a.c
p=d.w+a
if(!(p>=0&&p<q.length))return A.a(q,p)
p=(q[p]&4)===0
q=p}if(q){B.a.k(b,a,$.mB())
return c}q=d.a
o=q.d
p=d.f
n=p+a*d.d
m=p+d.hn(a)
l=r+a*4
r=o.length
if(!(l>=0&&l<r))return A.a(o,l)
p=o[l]
k=!0
if(p===0){j=l+1
if(!(j<r))return A.a(o,j)
if(o[j]===0){j=l+2
if(!(j<r))return A.a(o,j)
if(o[j]===0){k=l+3
if(!(k<r))return A.a(o,k)
k=o[k]!==0}}}if(k){q=q.b
k=q.length
if(!(n>=0&&n<k))return A.a(q,n)
j=q[n]
i=n+1
if(!(i<k))return A.a(q,i)
i=q[i]
p=A.et(j+p)
h=l+1
if(!(h<r))return A.a(o,h)
h=A.et(i+o[h])
if(!(m>=0&&m<k))return A.a(q,m)
g=q[m]
f=l+2
if(!(f<r))return A.a(o,f)
f=A.et(g+o[f])
e=m+1
if(!(e<k))return A.a(q,e)
e=q[e]
k=l+3
if(!(k<r))return A.a(o,k)
e=new Float32Array(A.aq(A.h([j,i,p,h,f,A.et(e+o[k]),g,e],t.n)))
r=new A.eX(e,new Float32Array(129))
r.i1(q,n,m,o,l)
B.a.k(b,a,r)
return r}B.a.k(b,a,$.mB())
return c},
gcS(){var s=this.a.a,r=this.e+this.b-1
if(!(r>=0&&r<s.length))return A.a(s,r)
return s[r]},
hw(a){var s=this.a.c,r=this.w+a
if(!(r>=0&&r<s.length))return A.a(s,r)
return(s[r]&1)!==0},
hn(a){var s,r,q,p=this
if((p.y&1)!==0){s=a+1
r=p.b
r=s<r?s:r-1
return r*p.d}r=p.a.c
q=p.w+p.b+a
if(!(q>=0&&q<r.length))return A.a(r,q)
return r[q]},
dW(a,b){var s,r
if(b<=0)return 0
if(b>=1)return 1
s=this.a.e
if(s.b===a&&s.c===b)return s.d
r=A.ps(s.a,a,b)
s.b=a
s.c=b
return s.d=r}}
A.F.prototype={
gbD(){var s=this.a
s=s==null?null:s.length
return s==null?this.b.c:s},
ghN(){var s,r,q,p,o=this,n=o.b
if(n==null)return 0
s=o.w
r=n.a
q=r.a
p=n.e
if(!(p>=0&&p<q.length))return A.a(q,p)
if(s<q[p])return-1/0
if(s>=n.gcS())return 1/0
if(n.hw(o.r)){s=o.r
r=r.a
s=p+s
if(!(s<r.length))return A.a(r,s)
s=r[s]}else s=o.w
return s},
q(a){var s=this,r=s.a
if(r!=null)return r
if(a===s.w){r=s.d
r.toString
return r}return s.iK(a)},
iK(c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2=this,c3=c2.w
c2.w=c4
s=c2.b
r=s.a
q=r.a
p=s.e
o=s.b
n=r.b
m=s.f
l=s.d
k=s.c
j=c2.d
if(j==null)j=c2.d=new Float32Array(k)
i=q.length
if(!(p>=0&&p<i))return A.a(q,p)
h=q[p]
if(c4<h){if(c3<h)return j
B.e.T(j,0,k,n,m)
return j}h=p+o-1
if(!(h>=0&&h<i))return A.a(q,h)
h=q[h]
if(c4>=h){if(c3>=h)return j
B.e.T(j,0,k,n,m+(o-1)*l)
return j}h=c2.r
g=o-1
f=!0
if(h<g){e=p+h
if(!(e<i))return A.a(q,e)
if(!(c4<q[e])){f=e+1
if(!(f<i))return A.a(q,f)
f=c4>=q[f]}}if(f){for(d=0;d+1<g;){c=B.c.O(d+g,1)
h=p+c
if(!(h<i))return A.a(q,h)
if(q[h]<=c4)d=c
else g=c}c2.r=d
h=d}b=m+h*l
f=r.c
e=s.w
a=e+h
if(!(a>=0&&a<f.length))return A.a(f,a)
a0=f[a]
if((a0&1)!==0){r=p+h
if(!(r>=0&&r<i))return A.a(q,r)
if(c3>=q[r]){++r
if(!(r<i))return A.a(q,r)
r=c3<q[r]}else r=!1
if(r)return j
B.e.T(j,0,k,n,b)
return j}a1=m+s.hn(h)
f=p+h
if(!(f>=0&&f<i))return A.a(q,f)
a2=q[f];++f
if(!(f<i))return A.a(q,f)
a3=q[f]-a2
a4=a3<=0?0:B.d.I((c4-a2)/a3,0,1)
if(a4<=0){B.e.T(j,0,k,n,b)
return j}if(a4>=1){B.e.T(j,0,k,n,a1)
return j}i=s.y
f=(i&1)!==0
r=r.c
a5=r.length
if(f){if(!(a<a5))return A.a(r,a)
a6=r[a]>>>8<<2>>>0}else{e=e+2*o+h
if(!(e>=0&&e<a5))return A.a(r,e)
a6=r[e]}if(f){if(!(a<a5))return A.a(r,a)
a7=B.c.O(r[a],4)&15}else{if(!(a<a5))return A.a(r,a)
a7=B.c.O(r[a],4)}r=(a0&8)===0
a8=!r
a9=s.jw(h)
if(r)h=a9==null&&a7>1
else h=!0
b0=h?a4:s.dW(a6,a4)
if(a9!=null)a9.hM(isNaN(b0)?0:B.d.I(b0,0,1),j)
else if(c2.f){b1=isNaN(b0)?0:B.d.I(b0,0,1)
b2=$.lv()
b3=$.mD()
for(r=n.length,i=j.$flags|0,b4=0;b4<k;++b4){h=b+b4
if(!(h>=0&&h<r))return A.a(n,h)
h=B.c.I(B.d.W(n[h]*255),0,255)
if(!(h>=0&&h<256))return A.a(b2,h)
b5=b2[h]
h=a1+b4
if(!(h>=0&&h<r))return A.a(n,h)
h=B.c.I(B.d.W(n[h]*255),0,255)
if(!(h>=0&&h<256))return A.a(b2,h)
b6=b5+(b2[h]-b5)*b1
if(b6<=0){i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=0}else if(b6>=1){i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=1}else if(b6<=0.0031308){i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=b6*12.92}else{b7=b6*4096
b8=B.d.b3(b7)
if(b8>=4096){i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=1}else{if(!(b8>=0))return A.a(b3,b8)
b9=b3[b8]
h=b3[b8+1]
i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=b9+(h-b9)*(b7-b8)}}}}else if((i&2)!==0)if(a7<=1||a8){if(r){if(b0===0){B.e.T(j,0,k,n,b)
return j}if(b0===1){B.e.T(j,0,k,n,a1)
return j}}r=!1
if(b>=0)if(a1>=0){r=n.length
r=b+k<=r&&a1+k<=r}if(r)A.q9(n,j,b,a1,k,b0)
else for(r=n.length,i=j.$flags|0,b4=0;b4<k;++b4){h=b+b4
if(!(h>=0&&h<r))return A.a(n,h)
c0=n[h]
h=a1+b4
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=c0+(h-c0)*b0}}else for(r=n.length,i=j.$flags|0,b4=0;b4<k;++b4){c1=s.dW(a6+4*B.c.aa(b4,a7),a4)
h=b+b4
if(!(h>=0&&h<r))return A.a(n,h)
c0=n[h]
h=a1+b4
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=c0+(h-c0)*c1}else if(a7<=1||a8){r=!1
if(b>=0)if(a1>=0){r=n.length
r=b+k<=r&&a1+k<=r}if(r)A.q8(n,j,b,a1,k,b0)
else for(r=n.length,i=j.$flags|0,b4=0;b4<k;++b4){h=b+b4
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
f=a1+b4
if(!(f>=0&&f<r))return A.a(n,f)
f=A.db(h,n[f],b0)
i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=f}}else for(r=n.length,i=j.$flags|0,b4=0;b4<k;++b4){c1=s.dW(a6+4*B.c.aa(b4,a7),a4)
h=b+b4
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
f=a1+b4
if(!(f>=0&&f<r))return A.a(n,f)
f=A.db(h,n[f],c1)
i&2&&A.d(j)
if(!(b4<j.length))return A.a(j,b4)
j[b4]=f}return j}}
A.eX.prototype={
i1(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.a,g=h.length
if(0>=g)return A.a(h,0)
s=h[0]
if(1>=g)return A.a(h,1)
r=h[1]
for(h=i.b,g=h.length,q=g-1,p=1;p<g;++p,r=n,s=o){e=p/q
o=i.cc(e,0)
n=i.cc(e,1)
m=o-s
l=n-r
k=Math.sqrt(m*m+l*l)
j=h[p-1]
j=A.et(j+(isFinite(k)?k:0))
h.$flags&2&&A.d(h)
h[p]=j}},
cc(a,b){var s,r,q,p,o,n=1-a,m=this.a,l=m.length
if(!(b<l))return A.a(m,b)
s=m[b]
r=3*n
q=2+b
if(!(q<l))return A.a(m,q)
q=m[q]
p=4+b
if(!(p<l))return A.a(m,p)
p=m[p]
o=6+b
if(!(o<l))return A.a(m,o)
return A.et(n*n*n*s+r*n*a*q+r*a*a*p+a*a*a*m[o])},
hM(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(a<=0){s=h.a
r=s.length
if(0>=r)return A.a(s,0)
q=s[0]
b.$flags&2&&A.d(b)
p=b.length
if(0>=p)return A.a(b,0)
b[0]=q
if(1>=r)return A.a(s,1)
s=s[1]
if(1>=p)return A.a(b,1)
b[1]=s
return}if(a>=1){s=h.a
r=s.length
if(6>=r)return A.a(s,6)
q=s[6]
b.$flags&2&&A.d(b)
p=b.length
if(0>=p)return A.a(b,0)
b[0]=q
if(7>=r)return A.a(s,7)
s=s[7]
if(1>=p)return A.a(b,1)
b[1]=s
return}s=h.b
o=B.e.ga5(s)*a
r=s.length
n=r-1
for(m=n,l=0;l+1<m;){k=B.c.O(l+m,1)
if(!(k<r))return A.a(s,k)
if(s[k]<=o)l=k
else m=k}if(!(m>=0&&m<r))return A.a(s,m)
q=s[m]
if(!(l>=0&&l<r))return A.a(s,l)
s=s[l]
j=q-s
i=(l+(j===0?0:(o-s)/j))/n
s=h.cc(i,0)
b.$flags&2&&A.d(b)
r=b.length
if(0>=r)return A.a(b,0)
b[0]=s
s=h.cc(i,1)
b.$flags&2&&A.d(b)
if(1>=r)return A.a(b,1)
b[1]=s}}
A.ez.prototype={
ghx(){var s=this.a,r=J.B(s)
return A.j(A.Q(r.h(s,0)))===1||A.j(A.Q(r.h(s,0)))===7||A.j(A.Q(r.h(s,0)))===8||A.j(A.Q(r.h(s,0)))===9},
hk(a){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=this.a,f=J.B(g),e=A.j(A.Q(f.h(g,0)))
A:{if(9===e){s=A.E(f.h(g,1))
r=a==null?t.Z.a(f.h(g,2)):a
q=A.j(A.Q(f.h(g,6)))
p=f.h(g,7)==null?h:A.E(f.h(g,7))
o=A.aB(f.h(g,3))
n=f.gm(g)>8&&A.aB(f.h(g,8))
m=f.h(g,5)==null?B.F:A.pk(t.j.a(B.z.bR(A.E(f.h(g,5)),h)))
s=new A.eV([1,r,s,new A.c3(m,n,o,A.aB(f.h(g,4))?B.p:B.W),q,p])
g=s
break A}if(0===e){s=f.h(g,1)==null?h:A.E(f.h(g,1))
r=A.j(A.Q(f.h(g,2)))
r=new A.eU([0,A.aB(f.h(g,3)),s,0,r])
g=r
break A}if(1===e||7===e||8===e){s=A.E(f.h(g,1))
r=a==null?t.Z.a(f.h(g,2)):a
q=A.aB(f.h(g,3))
if(A.j(A.Q(f.h(g,0)))===8&&f.gm(g)>5){p=A.h([],t.B)
for(o=t.N,n=t.f.a(B.z.bR(A.E(f.h(g,5)),h)).dP(0,o,t.S).gb1(),n=n.gG(n),m=t.g2;n.u();){l=n.gD()
k=l.a
if(k.length===0)A.k(A.a2("Empty slot ID",h))
j=A.fw([k],!1,o)
j.$flags=3
l=l.b
if(l<0||l>16777215)A.k(A.al(l,0,16777215,"rgb",h))
p.push(A.n2(new A.bH(B.y,j,h),B.n,A.h([l],m),B.K,B.Y,B.Z))}p=A.mV(p)}else p=B.F
if(A.j(A.Q(f.h(g,0)))!==7)g=A.j(A.Q(f.h(g,0)))===8&&A.aB(f.h(g,4))
else g=!0
f=new A.eS([1,r,s,new A.c3(p,!1,q,g?B.p:B.W)])
g=f
break A}if(2===e){s=A.j(A.Q(f.h(g,1)))
r=A.E(f.h(g,2))
q=A.E(f.h(g,3))
p=A.Q(f.h(g,4))
o=A.j(A.Q(f.h(g,5)))
n=A.j(A.Q(f.h(g,6)))
m=A.j(A.Q(f.h(g,7)))
l=A.j(A.Q(f.h(g,8)))
n=new A.eM([2,q,r,p,o,m,A.aB(f.h(g,9)),s,l,n])
g=n
break A}if(5===e){s=A.j(A.Q(f.h(g,1)))
r=A.E(f.h(g,2))
q=A.E(f.h(g,3))
p=A.j(A.Q(f.h(g,4)))
o=A.j(A.Q(f.h(g,5)))
n=A.Q(f.h(g,6))
m=A.Q(f.h(g,7))
l=A.j(A.Q(f.h(g,8)))
k=A.j(A.Q(f.h(g,9)))
i=A.j(A.Q(f.h(g,10)))
l=new A.eN([5,q,r,m,k,A.aB(f.h(g,11)),s,n,o,p,i,l])
g=l
break A}if(4===e){g=B.b9
break A}g=A.k(B.ao)}return g},
ka(){return this.hk(null)}}
A.le.prototype={
$3(a,b,c){var s=$.ag,r=$.dD
return new A.b5(this.a.gbS()-a,s-b.a-c,r-b.b)},
$S:80}
A.ld.prototype={
$1(a){var s,r=this.b
if(r.gt().length<a){s=Math.max(65536,r.gt().length)
while(s<a)s*=2
this.a.f=0
r.aJ(s,0)}},
$S:24}
A.lg.prototype={
$1(a){return A.iu(this.a.gt(),0,a)},
$S:82}
A.lc.prototype={
$1(a){return new Uint32Array(a)},
$S:83}
A.lf.prototype={
$2(a,b){return A.iu(a,0,b)},
$S:84}
A.lh.prototype={
$1(a){var s,r=this,q=r.b,p=q.gt().length>262144||r.a.c.length>262144
if(!p){r.a.f=0
return}if(a<=65536){s=r.a
if(++s.f>=16){s.f=0
if(q.gt().length>262144)q.aJ(65536,0)
if(s.c.length>262144)s.c=new Uint32Array(65536)}}else r.a.f=0},
$S:24}
A.li.prototype={
$0(){var s=this.a
if(++s.e===16){this.b.eo(!0)
if(s.c.length>65536)s.c=new Uint32Array(0)}},
$S:0}
A.ll.prototype={
$4$poster(a,b,c,d){if(this.a.d===0||!this.b.a2(a))return
return},
$S:12}
A.lt.prototype={
$4$poster(a,b,c,d){var s,r,q,p,o,n=this.a,m=n.J(0,a)
if(m==null)return
n.k(0,a,m)
n=this.b
s=n.h(0,a)
r=(s==null?0:s)+1
n.k(0,a,r)
n=this.c
q=n.h(0,a)
if(q==null){q=A.A(t.N,t.oQ)
n.k(0,a,q)}p=d?1:c
o=q.h(0,b)
q.k(0,b,new A.eP(r,o==null?p:Math.max(o.b,p)))
if(q.gm(q)>1)q.aK(0,new A.lu(b,r))},
$S:12}
A.lu.prototype={
$2(a,b){A.E(a)
t.oQ.a(b)
return a!==this.a&&this.b-b.a>32},
$S:86}
A.lk.prototype={
$4$poster(a,b,c,d){var s,r,q,p,o,n,m=this,l=m.a
if(!l.a2(a))return
s=m.b
r=s.h(0,a)
if(r!=null&&r.gac(r))for(q=r.gb1(),q=q.gG(q),p=m.c;q.u();){o=q.gD()
if(!p.ht(o.a,o.b.b))return}else{q=d?1:c
if(!m.c.ht(b,q))return}s.J(0,a)
m.d.J(0,a)
n=l.J(0,a)
if(n==null)return
m.e.ei(n)},
$S:12}
A.lj.prototype={
$2(a,b){var s,r,q,p,o,n,m,l=this,k=l.a,j=k.J(0,a)
if(j!=null)l.b.ei(j)
s=l.c
s.J(0,a)
r=l.d
r.J(0,a)
l.e.J(0,a)
for(q=l.b,p=A.m(k).i("aj<1>");k.a>=24;){o=new A.aj(k,p).gG(0)
if(!o.u())A.k(A.ai())
n=o.gD()
m=k.J(0,n)
m.toString
s.J(0,n)
r.J(0,n)
q.ei(m)}k.k(0,a,b)},
$S:87}
A.ls.prototype={
$2(a,b){var s=this.a.h(0,b),r=s==null?new A.eQ(3,b,a):new A.ci(1,s,a)
this.b.ae(r)},
$S:88}
A.lr.prototype={
$11$contentKey$entryKey$frameIndex$frameStep$height$poster$reqId$startFrame$surfaceHandle$totalFrames$width(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this
try{s=A.mw(a8,b5,a9)
r=b6*b0
q=b4===0
if(!q)if(a5.a.d!==0){a=a5.e
a.gt()
p=0
o=p!==0?a.gt().length:0
n=0
if(n!==0){a5.c.$0()
a5.f.$4$poster(a6,a7,b5,b1)
a=n>0?1:0
a5.d.ae(new A.ck([6,a,a8,n>0,0,b2,0]))
return}}a=a5.r
if(a.a!=null){a5.w.$1(r)
a0=a5.e
if(a.ep(a0.gt(),a7,s,b0,b1,b5,b6)){m=q?0:-1
if(a5.a.d!==0)a0.gt()
a5.c.$0()
a=q||m>0?1:0
a5.d.ae(new A.ck([6,a,a8,m>0,0,b2,0]))
return}}l=a5.x.h(0,a6)
if(l==null){a5.y.$2(b2,a6)
return}a=!b1
a1=!1
if(a)if(b5>1){a0=l.e
a0=(a0.gL()||a0.id!=null)&&s>=0&&s<b5
a1=a0}k=a1
j=k?l.e.dO(s,b5):s
if(j!==s&&a5.a.d!==0)if(!q){a0=a5.e
a0.gt()
i=0
h=i!==0?a0.gt().length:0
g=0
if(g!==0){a5.c.$0()
a=g>0?1:0
a5.d.ae(new A.ck([6,a,a8,g>0,0,b2,0]))
return}}a0=a5.a
a0.e=0
a5.z.$4$poster(a6,a7,b5,b1)
a5.w.$1(r)
if(!a||a9<=0||b5<=1)a2=b3
else{a=l.e.e
a===$&&A.I()
a2=a+j}f=a2
a=a5.Q
e=a.gbS()
a3=a5.e
A.mj(l.gbF(),f,a3,b6,b0,a5.as,null)
d=a.gbS()-e
c=q?0:-1
if(a0.d!==0){a3.gt()
if(j!==s)a3.gt()
a5.f.$4$poster(a6,a7,b5,b1)}a5.at.$1(r)
a5.d.ae(new A.ck([6,0,a8,c>0,d,b2,1]))}catch(a4){b=A.aD(a4)
a5.d.ae(new A.ci(1,J.bp(b),b2))}},
$S:89}
A.lm.prototype={
$13$cancelSlot$cancelToken$contentKey$entryKey$frameStep$height$poster$reqId$startFrame$stripCount$stripStart$totalFrames$width(o3,o4,o5,o6,o7,o8,o9,p0,p1,p2,p3,p4,p5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1=this,o2=null
try{m0={}
m1=o3>=0
if(m1&&0!==o4){o1.a.ae(new A.dm(5,p0,o1.b.at))
return}s=A.aX(p2,o2,!1,t.bT)
r=!0
for(q=0,m2=o1.b;q<p2;++q){p=A.mw(p3+q,p4,o7)
o=m2.kP(o6,p)
if(o==null){r=!1
break}B.a.k(s,q,o)}if(r){n=new Uint8Array(p2)
m=A.h([],t.p9)
l=!1
k=p5
j=o8
i=-1
h=-1
for(g=0;g<p2;++g){m3=s
m4=g
if(!(m4<m3.length))return A.a(m3,m4)
m4=m3[m4]
m4.toString
f=m4
e=-1
for(d=0;d<m.length;++d){m3=m
m4=d
if(!(m4<m3.length))return A.a(m3,m4)
c=m3[m4]
m3=!0
if(c.a.c!==f.a.c)if(!(c.a.c.a===B.j&&f.a.c.a===B.j))m3=(f.a.d!==0||f.a.e!==0)&&c.a.d===f.a.d&&c.a.e===f.a.e&&c.kO(f)
if(m3){e=d
break}}if(e>=0){m3=n
m4=g
m5=e
m3.$flags&2&&A.d(m3)
if(!(m4<m3.length))return A.a(m3,m4)
m3[m4]=m5}else{b=m.length
B.a.j(m,f)
m3=n
m4=g
m3.$flags&2&&A.d(m3)
if(!(m4<m3.length))return A.a(m3,m4)
m3[m4]=b
if(f.a.c.a!==B.j){l=!0
if(f.a.c.d<k)k=f.a.c.d
if(f.a.c.e<j)j=f.a.c.e
if(f.a.c.f>i)i=f.a.c.f
if(f.a.c.r>h)h=f.a.c.r}}}if(!l){o1.a.ae(new A.ch([4,p2,0,0,0,0,-1,o6,0,0,0,0,new Uint8Array(0),0,p0,null,p2,0,p3,0,0,0,0,m2.at]))
return}a=null
a0=null
a1=null
a2=null
a3=A.oc(p5,o8,k,j,i,h)
a=a3.a[2]
a0=a3.a[3]
a1=a3.a[1]
a2=a3.a[0]
a4=m.length
a5=a4>1?1:0
m3=a2
if(typeof m3!=="number")return A.O(m3)
a6=a4*m3+(a4-1)*a5
m3=a1
if(typeof m3!=="number")return m3.aS()
a7=m3*a6
a8=a7<<2>>>0
a9=!0
b0=null
b1=o1.c.$1(a7)
for(b2=0;b2<a4;++b2){m3=m
m4=b2
if(!(m4<m3.length))return A.a(m3,m4)
b3=m3[m4]
m4=b2
m3=a2
if(typeof m3!=="number")return m3.hJ()
m5=a1
if(typeof m5!=="number")return A.O(m5)
b4=m4*(m3+a5)*m5
m6=!0
if(b3.a.c.a!==B.j){m3=b3.a.c
m3=m3.a===B.j?0:m3.f-m3.d+1
m4=a1
if(typeof m4!=="number")return A.O(m4)
if(m3>=m4){m3=b3.a.c
m3=m3.a===B.j?0:m3.r-m3.e+1
m4=a2
if(typeof m4!=="number")return A.O(m4)
m4=m3<m4
m6=m4}}b5=m6
m3=a1
if(b3.a.c.a===B.j)m4=0
else{m4=a
if(typeof m4!=="number")return A.O(m4)
m4=b3.a.c.d-m4}if(b3.a.c.a===B.j)m5=0
else{m5=a0
if(typeof m5!=="number")return A.O(m5)
m5=b3.a.c.e-m5}b6=m2.k9(b3,b1,b4,m3,m4,m5,!0)
if(!b6){a9=!1
break}}b0=b1
if(a9){k9=b0
k9.toString
b7=o1.d.$2(k9,a7)
b8=m2.w
b9=2654435769
c0=2246822507
if(b8)for(c1=0;c1<a4;++c1){k9=m
l0=c1
if(!(l0<k9.length))return A.a(k9,l0)
c2=k9[l0].a.d
l0=m
k9=c1
if(!(k9<l0.length))return A.a(l0,k9)
c3=l0[k9].a.e
if(c2===0&&c3===0){b8=!1
break}c4=A.hz(b9,c0,c2,c3)
c5=null
c6=null
c5=c4.a
c6=c4.b
b9=c5
c0=c6}c7=null
c8=null
if(!b8){c7=0
c8=0}else{c5=b9
c6=c0
k9=a
if(typeof k9!=="number")return k9.b4()
l0=a0
if(typeof l0!=="number")return l0.b4()
l4=a1
if(typeof l4!=="number")return l4.b4()
l5=a2
if(typeof l5!=="number")return l5.b4()
c9=A.hz(c5,c6,(k9&65535|(l0&65535)<<16)>>>0,(l4&65535|(l5&65535)<<16)>>>0)
d0=null
d1=null
d0=c9.a
d1=c9.b
b9=d0
c0=d1
d2=A.mO(b9,c0,a4)
d3=null
d4=null
d3=d2.a
d4=d2.b
c7=d3
c8=d4}c5=m2.at
c6=a2
d0=a1
d1=a
d3=a0
d4=c7
k9=c8
l0=a4===p2?o2:n
o1.a.ae(new A.ch([4,p2,c6,d0,d1,d3,-1,o6,d4,k9,0,0,b7,0,p0,l0,p2,a6,p3,a1,a8,a4,0,c5]))
o1.e.$1(a7)
o1.f.$4$poster(o5,o6,p4,o9)
return}}d5=p2>1?1:0
d6=p2*o8+(p2-1)*d5
d7=p5*d6
d8=p5*o8
o1.r.$1(d7)
c5=o1.w
d9=new A.lq(c5)
e0=0
m0.a=0
m0.b=-1
e1=0
e2=0
e3=0
e4=new Uint8Array(p2)
c6=t.S
e5=A.aX(p2,0,!1,c6)
e6=A.aX(p2,0,!1,c6)
e7=A.aX(p2,0,!1,c6)
e8=A.aX(p2,!1,!1,t.y)
e9=A.aX(p2,0,!1,c6)
f0=A.aX(p2,0,!1,c6)
f1=A.aX(p2,0,!1,c6)
f2=A.aX(p2,0,!1,c6)
m0.c=0
m0.d=-1
m0.e=!1
m0.f=p5
m0.r=o8
m0.w=m0.x=-1
f3=new A.lo(m0,e8,e6,e7,e9,f0,f1,f2,e5,d9,d8)
f4=new A.ln(m0,f3,e5,e6,e7,e8,e9,f0,f1,f2)
f5=null
f6=null
f7=null
o1.x.$4$poster(o5,o6,p4,o9);++m2.ay
try{for(f8=0,d0=o1.Q,d1=o1.as,d3=o1.at,d4=o1.ax,m3=!o9,m4=o1.y,m5=0!==o4,m7=p4>1,m8=t.a;f8<p2;++f8){if(m1&&m5){o1.a.ae(new A.dm(5,p0,m2.at))
o1.e.$1(d7)
return}f9=A.mw(p3+f8,p4,o7)
m9=f6
g0=m9==null?o2:m9.h(0,f9)
if(g0!=null){m9=e4
n0=f8
m9.$flags&2&&A.d(m9)
if(!(n0<m9.length))return A.a(m9,n0)
m9[n0]=g0;++m0.a
continue}g1=m0.c*(o8+d5)
g2=g1*p5
g3=m2.eq(g2,d9.$0(),o6,f9,o8,o9,p4,p5)
if(g3){++m0.a
m9=m2.ch
n0=m2.CW
n1=m2.cy
n2=m2.db
n3=m2.dx
g4=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(m9,n0,g2,n1,m2.dy,m2.fr,n2,n3)
n3=e4
n2=f8
n3.$flags&2&&A.d(n3)
if(!(n2<n3.length))return A.a(n3,n2)
n3[n2]=g4
n2=f6
if(n2==null){n4=A.A(c6,c6)
f6=n4
m9=n4}else m9=n2
m9.k(0,f9,g4)
continue}if(f5==null)f5=m4.J(0,o5)
if(f5==null){o1.z.$2(p0,o5)
return}m4.k(0,o5,f5)
n5=!1
if(m3)if(m7){m9=f5.e.e
m9===$&&A.I()
m9=p1===m9&&f9>=0&&f9<p4
n5=m9}g5=n5
g6=g5?f5.e.dO(f9,p4):f9
if(g6!==f9){g7=new A.lp(m0,m2,o6,p5,o8,p4,o9,g6,f9,d9,d0)
m9=f7
n6=m9==null?o2:m9.h(0,g6)
if(n6==null){m9=f6
n6=m9==null?o2:m9.h(0,g6)}g8=n6
if(g8!=null){m9=e5
n0=g8
if(n0>>>0!==n0||n0>=m9.length)return A.a(m9,n0)
g9=m9[n0]
n0=e8
m9=g8
if(m9>>>0!==m9||m9>=n0.length)return A.a(n0,m9)
m9=n0[m9]
n0=e9
n1=g8
if(n1>>>0!==n1||n1>=n0.length)return A.a(n0,n1)
n1=n0[n1]
n0=f0
n2=g8
if(n2>>>0!==n2||n2>=n0.length)return A.a(n0,n2)
n2=n0[n2]
n0=f1
n3=g8
if(n3>>>0!==n3||n3>=n0.length)return A.a(n0,n3)
n3=n0[n3]
n0=f2
n7=g8
if(n7>>>0!==n7||n7>=n0.length)return A.a(n0,n7)
g7.$2(g9,new A.bY([m9,n3,n0[n7],n1,n2]))
n2=e4
n1=f8
n2.$flags&2&&A.d(n2)
if(!(n1<n2.length))return A.a(n2,n1)
n2[n1]=g8
n1=f6
if(n1==null){n4=A.A(c6,c6)
f6=n4
m9=n4}else m9=n1
m9.k(0,f9,g8)
continue}if(m2.eq(g2,d9.$0(),o6,g6,o8,o9,p4,p5)){h0=m2.ch
h1=m2.CW
m9=m2.cy
n0=m2.db
n1=m2.dx
h2=new A.bY([m9,m2.dy,m2.fr,n0,n1])
g7.$2(g2,h2)
n1=h2.a[0]
n0=h2.a[3]
m9=h2.a[4]
h3=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(h0,h1,g2,n1,h2.a[1],h2.a[2],n0,m9)
m9=e4
n0=f8
m9.$flags&2&&A.d(m9)
if(!(n0<m9.length))return A.a(m9,n0)
m9[n0]=h3
n0=f6
if(n0==null){n4=A.A(c6,c6)
f6=n4
m9=n4}else m9=n0
m9.k(0,f9,h3)
m9=f7
if(m9==null){n8=A.A(c6,c6)
f7=n8
m9=n8}m9.k(0,g6,h3)
continue}}h4=p1+g6
h5=c5.hS(0,g2,d8)
h6=d1.gbS()
h7=new A.dk($.ag,$.dD)
h8=0
A.mj(f5.gbF(),h4,h5,p5,o8,d3,o2)
h9=d4.$3(h6,h7,h8)
e1+=h9.a
e2+=h9.b
e3+=h9.c;++e0
m9=h5
if(m9.e)m9=$.hu()
else{n0=m9.c
if(n0!=null){n1=m8.a(A.H($.q.memory).buffer)
n9=m9.b
m9=new Uint32Array(n1,n0,n9)}else{m9=m9.d
m9.toString}}i0=A.oj(m9,p5,o8,0)
i1=m2.cZ(i0,o6,g6,o8,o9,d0,g2,d9.$0(),p4,p5)
if(i1.a[2]>m0.b)m0.b=i1.a[2]
if(g6!==f9){i2=m2.ct(o6,g6,o8,o9,f9,p4,p5)
if(i2.a[1]>m0.b)m0.b=i2.a[1]}m9=i1.a[3]
n0=i1.a[4]
n1=i0.a[0]
n2=i0.a[3]
n3=i0.a[4]
i3=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(m9,n0,g2,n1,i0.a[1],i0.a[2],n2,n3)
n3=e4
n2=f8
n3.$flags&2&&A.d(n3)
if(!(n2<n3.length))return A.a(n3,n2)
n3[n2]=i3
n2=f6
if(n2==null){n4=A.A(c6,c6)
f6=n4
m9=n4}else m9=n2
m9.k(0,f9,i3)
if(g5){m9=f7
if(m9==null){n8=A.A(c6,c6)
f7=n8
m9=n8}m9.k(0,g6,i3)}}}finally{m2.ki()}if(!m0.e){c5=new Uint8Array(0)
c6=e0
d0=m0.a
d1=m0.b
m2=m2.at
d3=e1
d4=e2
o1.a.ae(new A.ch([4,d0,0,0,0,0,d1,o6,0,0,e3,d4,c5,d3,p0,null,p2,0,p3,0,0,0,c6,m2]))
o1.e.$1(d7)
o1.f.$4$poster(o5,o6,p4,o9)
return}i4=null
i5=null
i6=null
i7=null
i8=A.oc(p5,o8,m0.f,m0.r,m0.x,m0.w)
i4=i8.a[2]
i5=i8.a[3]
i6=i8.a[1]
i7=i8.a[0]
c5=m0.c
i9=c5>1?1:0
c6=i7
if(typeof c6!=="number")return A.O(c6)
j0=c5*c6+(c5-1)*i9
c6=i6
if(typeof c6!=="number")return c6.aS()
j1=c6*j0
j2=j1<<2>>>0
c5=c5===p2
j3=c5?o2:e4
j4=i4===0&&i5===0&&i6===p5&&i7===o8&&c5
j5=d9.$0()
j6=null
if(j4){if(i9>0)for(j7=1;j7<m0.c;++j7){j8=(j7*(o8+i9)-1)*p5
A.fH(j5,j8,p5)}j6=new Uint8Array(A.aq(o1.ay.$1(j1)))}else{j9=o1.c.$1(j1)
for(k0=0;k0<m0.c;++k0){c5=k0
c6=i7
if(typeof c6!=="number")return c6.hJ()
d0=i6
if(typeof d0!=="number")return A.O(d0)
k1=c5*(c6+i9)*d0
d0=e5
c6=k0
if(!(c6<d0.length))return A.a(d0,c6)
A.ms(j5,d0[c6],p5,j9,k1,i6,i4,i5,i6,i7)}j6=o1.d.$2(j9,j1)}k2=m2.w
k3=2654435769
k4=2246822507
if(k2)for(k5=0,c5=m0.c;k5<c5;++k5){c6=e6
d0=k5
if(!(d0<c6.length))return A.a(c6,d0)
k6=c6[d0]
d0=e7
c6=k5
if(!(c6<d0.length))return A.a(d0,c6)
k7=d0[c6]
if(k6===0&&k7===0){k2=!1
break}k8=A.hz(k3,k4,k6,k7)
k9=null
l0=null
k9=k8.a
l0=k8.b
k3=k9
k4=l0}l1=null
l2=null
if(!k2){l1=0
l2=0}else{c5=k3
c6=k4
d0=i4
if(typeof d0!=="number")return d0.b4()
d1=i5
if(typeof d1!=="number")return d1.b4()
d3=i6
if(typeof d3!=="number")return d3.b4()
d4=i7
if(typeof d4!=="number")return d4.b4()
l3=A.hz(c5,c6,(d0&65535|(d1&65535)<<16)>>>0,(d3&65535|(d4&65535)<<16)>>>0)
l4=null
l5=null
l4=l3.a
l5=l3.b
k3=l4
k4=l5
l6=A.mO(k3,k4,m0.c)
l7=null
l8=null
l7=l6.a
l8=l6.b
l1=l7
l2=l8}c5=e0
c6=m0.a
d0=m0.b
m2=m2.at
d1=e1
d3=e2
d4=e3
k9=m0.c
o1.a.ae(new A.ch([4,c6,i7,i6,i4,i5,d0,o6,l1,l2,d4,d3,j6,d1,p0,j3,p2,j0,p3,i6,j2,k9,c5,m2]))
o1.e.$1(d7)
o1.f.$4$poster(o5,o6,p4,o9)}catch(o0){l9=A.aD(o0)
o1.a.ae(new A.ci(1,J.bp(l9),p0))}},
$S:90}
A.lq.prototype={
$0(){return this.a.gt()},
$S:91}
A.lo.prototype={
$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this
if(a9)return a5.a.d
if(a6===0&&a7===0)return-1
for(s=0,p=a5.a,o=a5.z,n=a5.x,m=n.length,l=a5.y,k=a5.b,j=k.length,i=a5.c,h=i.length,g=a5.d,f=g.length,e=a5.e,d=e.length,c=a5.f,b=c.length,a=a5.r,a0=a.length,a1=a5.w,a2=a1.length;s<p.c;++s){a3=s
if(!(a3<j))return A.a(k,a3)
a4=!0
if(!k[a3]){a3=s
if(!(a3<h))return A.a(i,a3)
if(i[a3]===a6){a3=s
if(!(a3<f))return A.a(g,a3)
if(g[a3]===a7){a3=s
if(!(a3<d))return A.a(e,a3)
if(e[a3]===b2){a3=s
if(!(a3<b))return A.a(c,a3)
if(c[a3]===b3){a3=s
if(!(a3<a0))return A.a(a,a3)
if(a[a3]===b0){a3=s
if(!(a3<a2))return A.a(a1,a3)
a3=a1[a3]!==b1}else a3=a4}else a3=a4}else a3=a4}else a3=a4}else a3=a4}else a3=a4
if(a3)continue
a3=s
if(!(a3<m))return A.a(n,a3)
r=n[a3]
q=l.$0()
if(A.op(q,r,q,a8,o))return s}return-1},
$S:25}
A.ln.prototype={
$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a,b,c,d,e,f,g,h){var s,r,q=this,p=q.b.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a,b,c,d,e,f,g,h)
if(p>=0)return p
r=q.a
s=r.c++
B.a.k(q.c,s,c)
B.a.k(q.d,s,a)
B.a.k(q.e,s,b)
B.a.k(q.f,s,d)
B.a.k(q.r,s,g)
B.a.k(q.w,s,h)
B.a.k(q.x,s,e)
B.a.k(q.y,s,f)
if(d){if(r.d<0)r.d=s}else{r.e=!0
if(g<r.f)r.f=g
if(h<r.r)r.r=h
if(e>r.x)r.x=e
if(f>r.w)r.w=f}return s},
$S:25}
A.lp.prototype={
$2(a,b){var s,r=this,q=r.b,p=r.c,o=r.d,n=r.e,m=r.f,l=r.r,k=r.x,j=q.ct(p,r.w,n,l,k,m,o)
if(j.a[0]){q=r.a
if(j.a[1]>q.b)q.b=j.a[1];++q.a}else{s=q.cZ(b,p,k,n,l,r.z,a,r.y.$0(),m,o)
q=r.a
if(s.a[2]>q.b)q.b=s.a[2];++q.a}},
$S:93}
A.la.prototype={
$1(j5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3=this,j4=null
A:{if(j5==null){b9=j3.b
b9.dT()
b9.hg()
j3.c.l(0)
j3.d.l(0)
j3.e.l(0)
j3.f.V()
j3.r.V()
b9=j3.a
b9.c=new Uint32Array(0)
c0=b9.x
if(c0!=null)c0.V()
b9.x=null
j3.w.a.dS()
A.H(v.G.self).close()
return}c1=t.fA.b(j5)
c2=j4
c3=j4
c4=j4
c5=j4
b9=!1
if(c1){c0=j5.a
c6=c0[0]
if(0===c6){c7=c0[2]
if(t.bl.b(c7)){A.hg(c7)
c8=c0[3]
if(A.o(c8)){A.j(c8)
c9=c0[4]
if(A.o(c9)){A.j(c9)
d0=c0[1]
b9=A.bm(d0)
if(b9){A.aB(d0)
c5=d0}c4=c9}c3=c8}c2=c7}}}else c6=j4
if(b9){b9=j3.b
b9.b=A.j(c4)
b9.j2(0)
b9.skN(c3)
b9.sk_(c5)
b9.hQ(c2)
break A}if(t.os.b(j5)){if(c1)b9=c6
else{c6=A.y()
b9=c6
c1=!0}if(7===b9)A.y()}d1=t.gx.b(j5)
d2=j4
d3=j4
d4=!1
if(d1){if(c1)b9=c6
else{c6=A.y()
b9=c6
c1=!0}d2=1===b9
b9=d2
if(b9){d3=A.y()
d4=!0}}s=null
r=null
q=null
p=null
o=null
d5=j4
d6=!1
d7=j4
d8=!1
b9=!1
if(t.dc.b(j5)){d9=!0
if(d1)c0=d2
else{if(c1)c0=c6
else{c6=j5.a[0]
c0=c6
c1=!0}d2=1===c0
c0=d2
d1=!0}if(c0){if(d4)c0=d3
else{d3=j5.a[2]
c0=d3
d4=d9}d6=typeof c0=="string"
if(d6){if(d4)c0=d3
else{d3=j5.a[2]
c0=d3
d4=d9}s=A.E(c0)
c0=j5.a
d5=c0[1]
e0=t.D
if(e0.b(d5)){e0.a(d5)
r=d5
e1=c0[4]
if(A.o(e1)){q=A.j(e1)
e2=c0[5]
d8=t.bl.b(e2)
if(d8){p=A.hg(e2)
d7=c0[3]
b9=d7 instanceof A.c3
if(b9){t.mC.a(d7)
o=d7}}}}}}}if(b9){n=r.length===0&&j3.a.b==q?j3.a.a:j4
if(n==null&&r.length===0){j3.y.J(0,s)
return}try{b9=r
c0=o
e0=p
e3=n
if(e0==null)p=j4
else{p=new A.iG(A.A(t.N,t.A))
p.i0(t.P.a(B.z.bR(e0,j4)),c0)}a3=e3==null?j4:e3.jp(c0,p)
m=a3==null?A.n1(b9,c0,!1,j4,p):a3
if(n==null){b9=j3.a
b9.b=q
b9.a=m}j3.x.$2(s,m)}catch(e4){l=A.aD(e4)
b9=j3.y
if(b9.a>=24)b9.J(0,new A.aj(b9,A.m(b9).i("aj<1>")).ga_(0))
b9.k(0,s,J.bp(l))}break A}k=null
j=null
i=null
b9=!1
if(t.dN.b(j5)){d9=!0
if(d1)c0=d2
else{if(c1)c0=c6
else{c6=j5.a[0]
c0=c6
c1=!0}d2=1===c0
c0=d2}if(c0){if(d4)c0=d3
else{d3=j5.a[2]
c0=d3
d4=d9}if(typeof c0=="string"){if(d4)c0=d3
else{d3=j5.a[2]
c0=d3
d4=d9}k=A.E(c0)
if(d6)c0=d5
else{d5=j5.a[1]
c0=d5
d6=!0}e0=t.D
if(e0.b(c0)){j=e0.a(d6?d5:j5.a[1])
if(d8)b9=d7
else{d7=j5.a[3]
b9=d7
d8=!0}b9=b9 instanceof A.c3
if(b9){c0=d8?d7:j5.a[3]
i=t.mC.a(c0)}}}}}if(b9){try{h=null
b9=!1
if(j.length>=2){c0=j
if(0>=c0.length)return A.a(c0,0)
if(c0[0]===31){b9=j
if(1>=b9.length)return A.a(b9,1)
b9=b9[1]===139}}if(b9)throw A.b(B.an)
h=j
j3.x.$2(k,A.n1(h,i,!1,j4,j4))}catch(e4){g=A.aD(e4)
b9=j3.y
if(b9.a>=24)b9.J(0,new A.aj(b9,A.m(b9).i("aj<1>")).ga_(0))
b9.k(0,k,J.bp(g))}break A}e5={}
e5.a=e5.b=e5.c=null
f=null
e=null
d=null
c=null
e5.d=e5.e=null
e6=j4
e7=j4
e8=!1
e9=j4
f0=!1
f1=j4
f2=!1
f3=j4
f4=!1
f5=j4
f6=!1
f7=j4
f8=!1
b9=!1
c0=j4
e0=j4
e3=j4
f9=j4
if(t.kE.b(j5)){d9=!0
if(c1)g0=c6
else{c6=j5.a[0]
g0=c6
c1=!0}g1=2===g0
if(g1){g0=j5.a
e6=g0[7]
e8=A.o(e6)
if(e8){A.j(e6)
e5.c=e6
e7=g0[2]
if(typeof e7=="string"){A.E(e7)
e5.b=e7
if(d4)c0=d3
else{d3=g0[1]
c0=d3
d4=d9}if(typeof c0=="string"){if(d4)c0=d3
else{d3=g0[1]
c0=d3
d4=d9}A.E(c0)
e5.a=c0
g2=g0[3]
f0=typeof g2=="number"
if(f0){f=A.Q(g2)
e9=g0[4]
f2=A.o(e9)
if(f2){A.j(e9)
e=e9
f1=g0[9]
f4=A.o(f1)
if(f4){A.j(f1)
d=f1
f3=g0[5]
f6=A.o(f3)
if(f6){A.j(f3)
c=f3
f5=g0[8]
f8=A.o(f5)
if(f8){A.j(f5)
e5.e=f5
f7=g0[6]
b9=A.bm(f7)
if(b9){A.aB(f7)
e5.d=f7
e0=f7}else e0=f9
e3=e0
e0=f5}else{e0=e3
e3=f9}}else{e0=e3
e3=f9}}else{e0=e3
e3=f9}}else{e0=e3
e3=f9}}else{e0=e3
e3=f9}}else{c0=e0
e0=e3
e3=f9}f9=e3
e3=e0
e0=c0
c0=e7}}}}else g1=!1
if(b9){try{j3.z.$4$poster(e0,c0,e3,f9)
b9=d
g0=c
if(typeof b9!=="number")return b9.aS()
if(typeof g0!=="number")return A.O(g0)
b=b9*g0
a=b<<2>>>0
a0=null
j3.Q.$1(b)
g0=j3.as
a0=g0.$1(b)
b9=j3.b
g3=d
g4=c
g5=e
a1=b9.hF(a0,c0,g5,g4,f9,e3,g3)
a2=new A.lb(e5,j3.w,b9,a,j3.at,b,j3.ax)
if(a1){a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(a0,-1,b9.ch,b9.CW,0,0,0,!1)
return}c0=j3.c
a3=c0.J(0,e0)
if(a3==null){j3.ay.$2(e5.c,e5.a)
return}c0.k(0,e5.a,a3)
g6=!1
if(!e5.d)if(e5.e>1){c0=a3.e
if(c0.gL()||c0.id!=null){c0=f
e0=a3.e.e
e0===$&&A.I()
e3=e
if(typeof e3!=="number")return A.O(e3)
if(c0===e0+e3){c0=e
if(typeof c0!=="number")return c0.bg()
if(c0>=0){c0=e
e0=e5.e
if(typeof c0!=="number")return c0.lb()
e0=c0<e0
c0=e0}else c0=g6}else c0=g6}else c0=g6
g6=c0}a4=g6
if(a4){c0=e
e0=e5.e
A.j(c0)
g7=a3.e.dO(c0,e0)}else g7=e
a5=g7
if(a5!==e){c0=e5.b
e0=d
e3=c
f9=e5.e
g3=e5.d
e0=b9.hF(a0,c0,a5,e3,g3,f9,e0)
c0=e0}else c0=!1
if(c0){c0=e5.b
e0=d
e3=c
f9=e5.e
a6=b9.ct(c0,a5,e3,e5.d,e,f9,e0)
a7=a6.a[0]?a6.a[2]:b9.ch
a8=a6.a[0]?a6.a[3]:b9.CW
b9=a0
c0=a6.a[1]>0?a6.a[1]:-1
a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(b9,c0,a7,a8,0,0,0,!1)
return}if(a5!==e){c0=a3.e.e
c0===$&&A.I()
g8=c0+a5}else g8=f
a9=g8
b0=j3.ch.gbS()
b1=new A.dk($.ag,$.dD)
b2=0
c0=j3.r
e0=d
e3=c
A.mj(a3.gbF(),a9,c0,e0,e3,j3.f,j4)
b3=j3.CW.$3(b0,b1,b2)
e3=e5.b
e0=d
f9=c
g3=e5.e
b4=b9.hU(e3,a5,f9,e5.d,j3.cx,c0.gt(),g3,e0)
b5=b4.a[2]
if(a5!==e){c0=e5.b
e0=d
e3=c
f9=e5.e
b6=b9.ct(c0,a5,e3,e5.d,e,f9,e0)
if(b6.a[1]>b5)b5=b6.a[1]}b7=null
b7=g0.$1(b)
b9=b7
c0=b5
e0=b3.a
e3=b3.b
f9=b3.c
a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(b9,c0,b4.a[3],b4.a[4],f9,e3,e0,!0)}catch(e4){b8=A.aD(e4)
j3.w.ae(new A.ci(1,J.bp(b8),e5.c))}break A}g9=j4
h0=!1
h1=j4
h2=!1
h3=j4
h4=!1
h5=j4
h6=!1
h7=j4
h8=j4
s=j4
h9=j4
i0=j4
i1=j4
i2=j4
d=j4
c=j4
i3=j4
i4=j4
b9=!1
if(t.om.b(j5)){d9=!0
i5=!0
i6=!0
i7=!0
i8=!0
i9=!0
j0=!0
if(c1)c0=c6
else{c6=j5.a[0]
c0=c6
c1=!0}if(5===c0){if(g1)c0=e6
else{e6=j5.a[6]
c0=e6
g1=i5}if(A.o(c0)){if(g1)c0=e6
else{e6=j5.a[6]
c0=e6
g1=i5}A.j(c0)
if(e8)e0=e7
else{e7=j5.a[2]
e0=e7
e8=i6}if(typeof e0=="string"){if(e8)e0=e7
else{e7=j5.a[2]
e0=e7
e8=i6}A.E(e0)
if(d4)e3=d3
else{d3=j5.a[1]
e3=d3
d4=d9}h0=typeof e3=="string"
if(h0){if(d4)e3=d3
else{d3=j5.a[1]
e3=d3
d4=d9}A.E(e3)
f9=j5.a
g9=f9[9]
h2=A.o(g9)
if(h2){A.j(g9)
h1=f9[8]
h4=A.o(h1)
if(h4){A.j(h1)
h3=f9[7]
h6=typeof h3=="number"
if(h6){A.Q(h3)
h5=f9[3]
if(typeof h5=="number"){A.Q(h5)
if(f2)g0=f1
else{f1=f9[11]
g0=f1
f2=i7}if(A.o(g0)){if(f2)g0=f1
else{f1=f9[11]
g0=f1
f2=i7}A.j(g0)
if(f4)g3=f3
else{f3=f9[4]
g3=f3
f4=i8}if(A.o(g3)){if(f4)g3=f3
else{f3=f9[4]
g3=f3
f4=i8}A.j(g3)
if(f6)g4=f5
else{f5=f9[10]
g4=f5
f6=i9}if(A.o(g4)){if(f6)g4=f5
else{f5=f9[10]
g4=f5
f6=i9}A.j(g4)
if(f8)b9=f7
else{f7=f9[5]
b9=f7
f8=j0}b9=A.bm(b9)
if(b9){if(f8)f9=f7
else{f7=f9[5]
f9=f7
f8=j0}A.aB(f9)
i4=f9}i3=g4}c=g3}d=g0}i2=h5}i1=h3}i0=h1}h9=g9}s=e3}h8=e0}h7=c0}}}if(b9){j3.cy.$13$cancelSlot$cancelToken$contentKey$entryKey$frameStep$height$poster$reqId$startFrame$stripCount$stripStart$totalFrames$width(-1,0,s,h8,i2,c,i4,h7,i1,i0,h9,i3,d)
break A}if(t.cY.b(j5)){d9=!0
i5=!0
i6=!0
i7=!0
i8=!0
i9=!0
j0=!0
j1=!0
j2=!0
if(c1)b9=c6
else{c6=A.y()
b9=c6
c1=!0}if(6===b9){if(g1)b9=e6
else{e6=A.y()
b9=e6
g1=i5}if(A.o(b9)){if(g1)b9=e6
else{e6=A.y()
b9=e6
g1=i5}A.j(b9)
if(e8)b9=e7
else{e7=A.y()
b9=e7
e8=i6}if(typeof b9=="string"){if(e8)b9=e7
else{e7=A.y()
b9=e7
e8=i6}A.E(b9)
if(d4)b9=d3
else{d3=A.y()
b9=d3
d4=d9}if(typeof b9=="string"){if(d4)b9=d3
else{d3=A.y()
b9=d3
d4=d9}A.E(b9)
if(h0)b9=g9
else{g9=A.y()
b9=g9
h0=!0}if(A.o(b9)){A.j(h0?g9:A.y())
if(h2)b9=h1
else{h1=A.y()
b9=h1
h2=!0}if(A.o(b9)){A.j(h2?h1:A.y())
if(h4)b9=h3
else{h3=A.y()
b9=h3
h4=j1}if(typeof b9=="number"){if(h4)b9=h3
else{h3=A.y()
b9=h3
h4=j1}A.Q(b9)
if(h6)b9=h5
else{h5=A.y()
b9=h5
h6=j2}if(typeof b9=="number"){if(h6)b9=h5
else{h5=A.y()
b9=h5
h6=j2}A.Q(b9)
if(f2)b9=f1
else{f1=A.y()
b9=f1
f2=i7}if(A.o(b9)){if(f2)b9=f1
else{f1=A.y()
b9=f1
f2=i7}A.j(b9)
if(f4)b9=f3
else{f3=A.y()
b9=f3
f4=i8}if(A.o(b9)){if(f4)b9=f3
else{f3=A.y()
b9=f3
f4=i8}A.j(b9)
if(f6)b9=f5
else{f5=A.y()
b9=f5
f6=i9}if(A.o(b9)){if(f6)b9=f5
else{f5=A.y()
b9=f5
f6=i9}A.j(b9)
if(f8)b9=f7
else{f7=A.y()
b9=f7
f8=j0}if(A.bm(b9)){if(f8)b9=f7
else{f7=A.y()
b9=f7
f8=j0}A.aB(b9)
A.y()}}}}}}}}}}}}}if(t.mO.b(j5)){i6=!0
if(c1)b9=c6
else{c6=A.y()
b9=c6
c1=!0}if(8===b9){if(g1)b9=e6
else{e6=A.y()
b9=e6
g1=!0}if(A.o(b9)){A.j(g1?e6:A.y())
if(e8)b9=e7
else{e7=A.y()
b9=e7
e8=i6}if(typeof b9=="string"){if(e8)b9=e7
else{e7=A.y()
b9=e7
e8=i6}A.E(b9)
if(d4)b9=d3
else{d3=A.y()
b9=d3
d4=!0}if(typeof b9=="string"){A.E(d4?d3:A.y())
if(f0)b9=e9
else{e9=A.y()
b9=e9
f0=!0}if(A.o(b9)){A.j(f0?e9:A.y())
if(h4)b9=h3
else{h3=A.y()
b9=h3
h4=!0}if(typeof b9=="number"){A.Q(h4?h3:A.y())
if(h6)b9=h5
else{h5=A.y()
b9=h5
h6=!0}if(typeof b9=="number"){A.Q(h6?h5:A.y())
if(f2)b9=f1
else{f1=A.y()
b9=f1
f2=!0}if(A.o(b9)){A.j(f2?f1:A.y())
if(f4)b9=f3
else{f3=A.y()
b9=f3
f4=!0}if(A.o(b9)){A.j(f4?f3:A.y())
if(f6)b9=f5
else{f5=A.y()
b9=f5
f6=!0}if(A.o(b9)){A.j(f6?f5:A.y())
if(f8)b9=f7
else{f7=A.y()
b9=f7
f8=!0}if(A.bm(b9)){A.aB(f8?f7:A.y())
A.y()}}}}}}}}}}}}h8=j4
b9=!1
if(t.nH.b(j5)){if(c1)c0=c6
else{c6=A.y()
c0=c6
c1=!0}if(3===c0){if(e8)b9=e7
else{e7=A.y()
b9=e7
e8=!0}b9=typeof b9=="string"
if(b9)h8=A.E(e8?e7:A.y())}}if(b9){b9=j3.b
b9.kc(h8)
b9.kl(h8)
for(c0=j3.d,c0=new A.ad(c0,c0.r,c0.e,A.m(c0).i("ad<2>"));c0.u();)c0.d.J(0,h8)
j3.w.ae(new A.dl(2,h8,b9.at))
break A}if(t.nt.b(j5))b9=4===(c1?c6:j5.a)
else b9=!1
if(b9){b9=j3.a
b9.a=b9.b=null
c0=j3.b
c0.hg()
c0.dT()
c0.ex()
j3.c.l(0)
j3.d.l(0)
j3.e.l(0)
j3.y.l(0)
e0=j3.f
e0.hD()
e0.eo(!0)
e0=j3.cx
e0.c=0
if(e0.b.length>131072)e0.b=new Uint8Array(131072)
b9.f=0
e0=j3.r
if(e0.gt().length>65536)e0.aJ(65536,0)
b9.c=new Uint32Array(0)
j3.w.ae(new A.dl(2,"",c0.at))}}},
$S:94}
A.lb.prototype={
$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(a,b,c,d,e,f,g,h){var s=this,r=new Uint8Array(A.aq(a)),q=s.c.at,p=s.a
s.b.ae(new A.eO([0,b,p.b,c,d,e,f,r,g,p.c,s.d,h,q]))
s.e.$1(s.f)
s.r.$4$poster(p.a,p.b,p.e,p.d)},
$S:95}
A.aZ.prototype={
gS(a){var s=this
return s.a>=s.c||s.b>=s.d},
kB(a){var s=this
return new A.aZ(s.a-a,s.b-a,s.c+a,s.d+a)},
cR(a){var s=this
return new A.aZ(Math.max(s.a,a.a),Math.max(s.b,a.b),Math.min(s.c,a.c),Math.min(s.d,a.d))}}
A.il.prototype={
ho(a,b,c,d,e,f,g){var s,r=!0
if(g.gS(0)){s=a.f
if(s!==0)if(s<=1024){r=a.r
r=r===0||r>128}}if(r)return!1
r=this.f
if(r==null)r=this.f=new A.bD(new Float64Array(256))
r.b0(a.f*4)
g.dX(a.r*2)
for(;;)return!1}}
A.i1.prototype={
iG(a){var s,r,q=this,p=q.a,o=p.length
if(o>=a)return
for(s=o;s<a;)s*=2
r=new Float64Array(s)
B.l.A(r,0,o,p)
q.a=r
p=new Float64Array(s)
r=q.b
B.l.A(p,0,r.length,r)
q.b=p
p=new Float64Array(s)
r=q.c
B.l.A(p,0,r.length,r)
q.c=p
p=new Float64Array(s)
r=q.d
B.l.A(p,0,r.length,r)
q.d=p
p=new Float64Array(s)
r=q.e
B.l.A(p,0,r.length,r)
q.e=p
p=new Float64Array(s)
r=q.f
B.l.A(p,0,r.length,r)
q.f=p
p=new Float64Array(s)
r=q.r
B.l.A(p,0,r.length,r)
q.r=p
p=new Float64Array(s)
r=q.w
B.l.A(p,0,r.length,r)
q.w=p
p=new Int8Array(s)
r=q.x
B.aI.A(p,0,r.length,r)
q.x=p
p=new Uint8Array(s)
r=q.y
B.o.A(p,0,r.length,r)
q.y=p},
a1(a){var s,r,q,p=this
B.a.l(p.z)
B.a.l(p.Q)
B.a.l(p.at)
B.a.l(p.ax)
B.a.l(p.ay)
s=!a
if(!s||p.ch.length>8192){p.ch=new Int32Array(0)
p.CW=new Int32Array(0)
p.cx=new Int32Array(0)}B.a.l(p.cy)
B.a.l(p.db)
B.a.l(p.dx)
B.a.l(p.dy)
B.a.l(p.fr)
B.a.l(p.fx)
B.a.l(p.fy)
B.a.l(p.go)
B.a.l(p.id)
B.a.l(p.k1)
B.a.l(p.k2)
B.a.l(p.k3)
B.a.l(p.k4)
B.a.l(p.ok)
B.a.l(p.p1)
B.a.l(p.p2)
B.a.l(p.p3)
B.a.l(p.p4)
B.a.l(p.R8)
B.a.l(p.RG)
B.a.l(p.rx)
B.a.l(p.ry)
if(!s||p.a.length>2048){p.a=new Float64Array(256)
p.b=new Float64Array(256)
p.c=new Float64Array(256)
p.d=new Float64Array(256)
p.e=new Float64Array(256)
p.f=new Float64Array(256)
p.r=new Float64Array(256)
p.w=new Float64Array(256)
p.x=new Int8Array(256)
p.y=new Uint8Array(256)
B.a.l(p.as)}else for(s=p.as,r=s.length,q=0;q<s.length;s.length===r||(0,A.aa)(s),++q)B.a.l(s[q])}}
A.kG.prototype={
$2(b4,b5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3
for(s=this.a,r=this.b,q=r.z,p=r.as,o=t.n,n=0;n<b4.r;++n){m=b4.c
if(!(n<m.length))return A.a(m,n)
l=m[n]
m=b4.d
if(!(n<m.length))return A.a(m,n)
k=m[n]-l
if(k<3)continue
j=s.b
i=s.a
m=b4.a
if(!(l>=0&&l<m.length))return A.a(m,l)
h=m[l]
m=b4.b
if(!(l<m.length))return A.a(m,l)
g=m[l]
for(f=g,e=h,d=0,c=1;c<=k;++c){b=c===k
if(b)a=h
else{m=b4.a
a0=l+c
if(!(a0<m.length))return A.a(m,a0)
a=m[a0]}if(b)a1=g
else{m=b4.b
a0=l+c
if(!(a0<m.length))return A.a(m,a0)
a1=m[a0]}a2=a-e
a3=a1-f
if(a2*a2+a3*a3<=1e-14)continue
m=s.b
if(m>=8192)return!1
r.iG(m+1)
if(!(e<a))a4=e===a&&f<a1
else a4=!0
m=s.b
a0=r.a
a5=r.b
a6=r.c
a7=r.d
a8=r.x
a9=a0.$flags|0
b0=a5.$flags|0
b1=a6.$flags|0
b2=a7.$flags|0
b3=a8.$flags|0
if(a4){a9&2&&A.d(a0)
if(!(m<a0.length))return A.a(a0,m)
a0[m]=e
b0&2&&A.d(a5)
if(!(m<a5.length))return A.a(a5,m)
a5[m]=f
b1&2&&A.d(a6)
if(!(m<a6.length))return A.a(a6,m)
a6[m]=a
b2&2&&A.d(a7)
if(!(m<a7.length))return A.a(a7,m)
a7[m]=a1
b3&2&&A.d(a8)
if(!(m<a8.length))return A.a(a8,m)
a8[m]=1}else{a9&2&&A.d(a0)
if(!(m<a0.length))return A.a(a0,m)
a0[m]=a
b0&2&&A.d(a5)
if(!(m<a5.length))return A.a(a5,m)
a5[m]=a1
b1&2&&A.d(a6)
if(!(m<a6.length))return A.a(a6,m)
a6[m]=e
b2&2&&A.d(a7)
if(!(m<a7.length))return A.a(a7,m)
a7[m]=f
b3&2&&A.d(a8)
if(!(m<a8.length))return A.a(a8,m)
a8[m]=-1}a0=r.e
a5=f<a1?f:a1
a0.$flags&2&&A.d(a0)
if(!(m<a0.length))return A.a(a0,m)
a0[m]=a5
a5=r.f
a0=f>a1?f:a1
a5.$flags&2&&A.d(a5)
if(!(m<a5.length))return A.a(a5,m)
a5[m]=a0
a0=r.r
a5=i+d
a0.$flags&2&&A.d(a0)
if(!(m<a0.length))return A.a(a0,m)
a0[m]=a5
a0=r.w
a0.$flags&2&&A.d(a0)
if(!(m<a0.length))return A.a(a0,m)
a0[m]=a5+1;++d
a5=r.y
a5.$flags&2&&A.d(a5)
if(!(m<a5.length))return A.a(a5,m)
a5[m]=b5
if(p.length<=m)B.a.j(p,A.h([],o))
else B.a.l(p[m])
B.a.j(q,s.b);++s.b
f=a1
e=a}m=s.b
if(m>j){a0=r.w;--m
a0.$flags&2&&A.d(a0)
if(!(m<a0.length))return A.a(a0,m)
a0[m]=i
s.a=s.a+(d+1)}}return!0},
$S:96}
A.kH.prototype={
$2(a,b){var s,r,q,p,o,n
A.j(a)
A.j(b)
s=this.a
r=s.a
q=r.length
if(!(a>=0&&a<q))return A.a(r,a)
p=r[a]
if(!(b>=0&&b<q))return A.a(r,b)
o=B.d.au(p,r[b])
if(o!==0)return o
s=s.b
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
n=B.d.au(q,s[b])
return n!==0?n:B.c.au(a,b)},
$S:2}
A.kN.prototype={
$3(a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=19349663,a2=B.d.W(a7*399999.99999999994),a3=B.d.W(a8*399999.99999999994),a4=A.md(a3-1,a1),a5=A.md(a3,a1),a6=A.md(a3+1,a1)
for(s=a0.b,r=s.length,q=a0.d,p=q.length,o=a0.e,n=o.length,m=a0.c,l=m.length,k=a0.a,j=0,i=-1;i<=1;++i){h=a2+i
g=A.ro((h^B.c.R(h,4294967296))>>>0,73856093)&2147483647
if(i===0)j=g^a5
for(f=-1;f<=1;++f){if(f===0)h=a5
else h=f<0?a4:a6
e=g^h
d=(e^e>>>16)&k
for(;;){if(!(d>=0&&d<r))return A.a(s,d)
h=s[d]
if(!(h!==0))break
A:{c=h-1
d=(d+1&k)>>>0
if(!(c>=0&&c<l))return A.a(m,c)
if(m[c]!==e)break A
if(!(c<p))return A.a(q,c)
b=q[c]-a7
if(!(c<n))return A.a(o,c)
a=o[c]-a8
if(b*b+a*a<=6250000000000001e-27){s=a0.f
if(!(c<s.length))return A.a(s,c)
if(a9<s[c])B.a.k(s,c,a9)
return c}}}}}B.a.j(q,a7)
B.a.j(o,a8)
B.a.j(a0.f,a9)
m.$flags&2&&A.d(m)
if(!(p<l))return A.a(m,p)
m[p]=j
d=(j^j>>>16)&k
for(;;){if(!(d>=0&&d<r))return A.a(s,d)
if(!(s[d]!==0))break
d=(d+1&k)>>>0}s.$flags&2&&A.d(s)
s[d]=p+1
return p},
$S:98}
A.kI.prototype={
$2(a,b){var s,r,q,p,o
A.j(a)
A.j(b)
s=this.a
r=this.b
q=r.length
if(!(a>=0&&a<q))return A.a(r,a)
p=r[a]
o=s.length
if(!(p>=0&&p<o))return A.a(s,p)
p=s[p]
if(!(b>=0&&b<q))return A.a(r,b)
r=r[b]
if(!(r>=0&&r<o))return A.a(s,r)
return B.d.au(p,s[r])},
$S:2}
A.kJ.prototype={
$2(a,b){var s,r,q,p,o,n,m,l
A.j(a)
A.j(b)
s=this.a
r=this.b
q=r.length
if(!(a>=0&&a<q))return A.a(r,a)
p=r[a]
o=s.length
if(!(p>=0&&p<o))return A.a(s,p)
p=s[p]
n=this.c
m=n.length
if(!(a<m))return A.a(n,a)
l=n[a]
if(!(l>=0&&l<o))return A.a(s,l)
l=s[l]
if(!(b>=0&&b<q))return A.a(r,b)
r=r[b]
if(!(r>=0&&r<o))return A.a(s,r)
r=s[r]
if(!(b<m))return A.a(n,b)
n=n[b]
if(!(n>=0&&n<o))return A.a(s,n)
return B.d.au(p+l,r+s[n])},
$S:2}
A.kK.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k
A.j(a)
A.j(b)
s=this.a
r=this.b
q=r.length
if(!(a>=0&&a<q))return A.a(r,a)
p=r[a]
o=s.length
if(!(p>=0&&p<o))return A.a(s,p)
p=s[p]
n=this.c
m=n.length
if(!(a<m))return A.a(n,a)
l=n[a]
if(!(l>=0&&l<o))return A.a(s,l)
k=Math.min(p,s[l])
if(!(b>=0&&b<q))return A.a(r,b)
r=r[b]
if(!(r>=0&&r<o))return A.a(s,r)
r=s[r]
if(!(b<m))return A.a(n,b)
n=n[b]
if(!(n>=0&&n<o))return A.a(s,n)
return B.d.au(k,Math.min(r,s[n]))},
$S:2}
A.kL.prototype={
$2(a,b){var s,r,q,p,o,n,m,l
A.j(a)
A.j(b)
s=this.a
r=this.b
q=r.length
if(!(a>=0&&a<q))return A.a(r,a)
p=r[a]
o=s.length
if(!(p>=0&&p<o))return A.a(s,p)
p=s[p]
n=this.c
m=n.length
if(!(a<m))return A.a(n,a)
l=n[a]
if(!(l>=0&&l<o))return A.a(s,l)
l=s[l]
if(!(b>=0&&b<q))return A.a(r,b)
r=r[b]
if(!(r>=0&&r<o))return A.a(s,r)
r=s[r]
if(!(b<m))return A.a(n,b)
n=n[b]
if(!(n>=0&&n<o))return A.a(s,n)
return B.d.au(p+l,r+s[n])},
$S:2}
A.kF.prototype={
$2(a,b){B.a.j(this.a,a)
B.a.j(this.b,b)
B.a.j(this.c,!1)},
$S:8}
A.kM.prototype={
$2(a,b){var s,r,q,p,o
A.j(a)
A.j(b)
s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
if(!(b>=0&&b<r))return A.a(s,b)
p=B.d.au(q,s[b])
if(p!==0)return p
s=this.b
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
o=B.d.au(q,s[b])
if(o!==0)return o
s=this.c
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
return B.d.au(q,s[b])},
$S:2}
A.bD.prototype={
b0(a){var s=this.a,r=s.length
if(r>=a)return s
while(r<a)r*=2
return this.a=new Float64Array(r)},
a1(a){var s=a?256:4096
if(this.a.length>s)this.a=new Float64Array(256)},
aE(){return this.a1(!1)}}
A.as.prototype={
gS(a){return this.f===0&&this.r===0&&!this.y},
l(a){var s=this
s.x=s.w=s.r=s.f=0
s.y=!1},
a1(a){var s,r,q=this
q.l(0)
s=a?512:8192
if(q.a.length>s){q.a=new Float32Array(512)
q.b=new Float32Array(512)}r=a?32:512
if(q.c.length>r){q.c=new Int32Array(32)
q.d=new Int32Array(32)
q.e=new Uint8Array(32)}},
aE(){return this.a1(!1)},
dR(){var s=this,r=Math.max(1,s.f),q=A.eh(Math.max(1,s.r),r)
B.e.A(q.a,0,s.f,s.a)
B.e.A(q.b,0,s.f,s.b)
B.f.A(q.c,0,s.r,s.c)
B.f.A(q.d,0,s.r,s.d)
B.o.A(q.e,0,s.r,s.e)
q.f=s.f
q.r=s.r
r=$.n4
$.n4=r+1
q.w=r
return q},
kj(a){while(this.a.length<a)this.f9()},
f9(){var s,r=this,q=r.a,p=Math.max(1,q.length*2),o=new Float32Array(p)
B.e.A(o,0,r.f,q)
s=new Float32Array(p)
B.e.A(s,0,r.f,r.b)
r.a=o
r.b=s},
dX(a){while(this.c.length<a)this.f8()},
f8(){var s=this,r=s.c,q=Math.max(1,r.length*2),p=new Int32Array(q)
B.f.A(p,0,s.r,r)
s.c=p
r=new Int32Array(q)
B.f.A(r,0,s.r,s.d)
s.d=r
r=new Uint8Array(q)
B.o.A(r,0,s.r,s.e)
s.e=r},
am(a){var s,r,q,p=this
if(p.y)p.ak()
p.y=!0
p.x=p.f
if(p.r===p.c.length)p.f8()
s=p.c
r=p.r
q=p.x
s.$flags&2&&A.d(s)
if(!(r<s.length))return A.a(s,r)
s[r]=q
q=p.e
s=a?1:0
q.$flags&2&&A.d(q)
if(!(r<q.length))return A.a(q,r)
q[r]=s},
v(a,b){var s,r,q,p,o=this
if(!(isFinite(a)&&isFinite(b)))return
s=o.f
if(s>o.x){r=o.a
q=s-1
if(!(q>=0&&q<r.length))return A.a(r,q)
p=r[q]
r=o.b
if(!(q<r.length))return A.a(r,q)
if(Math.abs(a-p)+Math.abs(b-r[q])<1e-7)return}if(s===o.a.length)o.f9()
s=o.a
r=o.f
s.$flags&2&&A.d(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=a
s=o.b
s.$flags&2&&A.d(s)
if(!(r<s.length))return A.a(s,r)
s[r]=b
o.f=r+1},
dM(b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8=this
if(c7>0&&c8===0){s=b9-2*c1+c3
r=c0-2*c2+c4
q=c1-2*c3+c5
p=c2-2*c4+c6
o=s*s+r*r
n=q*q+p*p
m=o>n?o:n
l=m*(0.5625/c7)
if(isFinite(l)&&l<=16777216){if(l<=1){if(isFinite(c5)&&isFinite(c6))b8.v(c5,c6)
return}k=B.d.C(Math.sqrt(Math.sqrt(l)))+1
if(k<2)k=2
if(k>64)k=64
j=q-s
i=p-r
h=3*s
g=3*r
f=3*(c1-b9)
e=3*(c2-c0)
d=1/k
for(c=1;c<k;++c){b=c*d
b8.v(((j*b+h)*b+f)*b+b9,((i*b+g)*b+e)*b+c0)}if(isFinite(c5)&&isFinite(c6))b8.v(c5,c6)
return}}if(c8>=10){if(isFinite(c5)&&isFinite(c6))b8.v(c5,c6)
return}a=3*c1-(2*b9+c5)
a0=3*c2-(2*c0+c6)
a1=3*c3-(b9+2*c5)
a2=3*c4-(c0+2*c6)
a3=a*a+a0*a0
a4=a1*a1+a2*a2
if(!(isFinite(a3)&&isFinite(a4))){if(isFinite(c5)&&isFinite(c6))b8.v(c5,c6)
return}if(a3*0.0625<=c7&&a4*0.0625<=c7){b8.v(c5,c6)
return}a5=(b9+c1)*0.5
a6=(c0+c2)*0.5
a7=(c1+c3)*0.5
a8=(c2+c4)*0.5
a9=(c3+c5)*0.5
b0=(c4+c6)*0.5
b1=(a5+a7)*0.5
b2=(a6+a8)*0.5
b3=(a7+a9)*0.5
b4=(a8+b0)*0.5
b5=(b1+b3)*0.5
b6=(b2+b4)*0.5
b7=c8+1
b8.dM(b9,c0,a5,a6,b1,b2,b5,b6,c7,b7)
b8.dM(b5,b6,b3,b4,a9,b0,c5,c6,c7,b7)},
a4(a,b,c,d,e,f,g,h,i){return this.dM(a,b,c,d,e,f,g,h,i,0)},
ak(){var s,r,q,p,o,n,m,l,k,j,i=this
if(!i.y)return
s=i.y=!1
r=i.f
q=i.e
p=i.r
if(!(p<q.length))return A.a(q,p)
if(q[p]===1?r-i.x>1:s){s=i.a
q=i.x
o=s.length
if(!(q>=0&&q<o))return A.a(s,q)
n=s[q]
m=i.b
l=m.length
if(!(q<l))return A.a(m,q)
k=m[q]
q=r-1
if(!(q>=0&&q<o))return A.a(s,q)
j=s[q]
if(!(q<l))return A.a(m,q)
if(Math.abs(j-n)+Math.abs(m[q]-k)<1e-7){i.f=q
r=q}}if(r<=i.x)return
s=i.d
s.$flags&2&&A.d(s)
if(!(p<s.length))return A.a(s,p)
s[p]=r
i.r=p+1},
aC(a6,a7,a8,a9,b0,b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=a6.r
if(a5===0||a6.f===0)return
a4.kj(a4.f+a6.f)
a4.dX(a4.r+a5)
s=a4.a
r=a4.b
q=a6.a
p=a6.b
o=a6.c
n=a6.d
m=a6.e
l=a8===0&&a9===0
k=l&&a7===1&&b0===1&&b1===0&&b2===0
for(j=m.length,i=o.length,h=n.length,g=q.length,f=p.length,e=s.length,d=r.length,c=0;c<a5;++c){if(!(c<i))return A.a(o,c)
b=o[c]
if(!(c<h))return A.a(n,c)
a=n[c]
a0=a-b
if(a0<=0)continue
if(!(c<j))return A.a(m,c)
a4.am(m[c]===1)
a1=a4.f
if(k){a2=a1+a0
B.e.T(s,a1,a2,q,b)
B.e.T(r,a1,a2,p,b)
a1=a2}else{a3=!1
if(b>=0)if(a<=g)if(a<=f)if(a1>=0){a3=a1+a0
a3=a3<=e&&a3<=d}if(a3){if(l)A.pF(q,p,s,r,b,a,a1,a7,b0,b1,b2)
else A.pE(q,p,s,r,b,a,a1,a7,a8,a9,b0,b1,b2)
a1+=a0}}a4.f=a1
a4.ak()}}}
A.l0.prototype={
$0(){$.mp=null},
$S:6}
A.bJ.prototype={
c7(a){var s=$.q!=null
if(s)this.b=A.b7(a*4)
else this.c=new Int32Array(a)},
gt(){var s,r=this
if(r.d)s=$.ct()
else{s=r.b
if(s!=null)s=A.e9(t.a.a(A.H($.q.memory).buffer),s,r.a)
else{s=r.c
s.toString}}return s},
aJ(a,b){var s,r,q,p,o,n,m=this
if(m.d)throw A.b(A.av("NativeSpansBuffer has been disposed"))
q=m.b
if(q!=null){s=A.b7(a*4)
try{r=A.e9(t.a.a(A.H($.q.memory).buffer),s,a)
if(b>0)B.f.A(r,0,b,m.gt())
q=$.q
q.toString
p=m.b
p.toString
q.free(p)
m.b=s
m.a=a}catch(o){$.q.free(s)
throw o}}else{n=new Int32Array(a)
if(b>0){q=m.c
q.toString
B.f.A(n,0,b,q)}m.c=n
m.a=a}},
V(){var s,r=this
if(r.d)return
r.d=!0
s=r.b
if(s!=null){$.q.free(s)
r.b=null}r.c=$.ct()
r.a=0}}
A.bs.prototype={
gt(){var s,r=this
if(r.e)s=$.hu()
else{s=r.c
if(s!=null)s=A.lT(t.a.a(A.H($.q.memory).buffer),s,r.b)
else{s=r.d
s.toString}}return s},
hS(a,b,c){var s,r,q,p,o,n=this
if(n.e)throw A.b(A.av("NativePixelBuffer has been disposed"))
s=b+c
A.b3(b,s,n.b)
r=n.c
if(r!=null)return new A.bs(!1,c,r+b*4,null)
q=n.d
p=q.BYTES_PER_ELEMENT
o=(A.b3(b,s,B.c.a3(q.byteLength,p))-b)*p
if(B.c.aa(o,4)!==0)A.k(A.a2(u.i,null))
return new A.bs(!1,c,null,J.mL(B.k.gbd(q),q.byteOffset+b*p,B.c.R(o,4)))},
aJ(a,b){var s,r,q,p,o,n,m=this
if(m.e)throw A.b(A.av("NativePixelBuffer has been disposed"))
if(!m.a)throw A.b(A.av("Cannot resize a borrowed pixel buffer"))
q=m.c
if(q!=null){s=A.b7(a*4)
try{r=A.lT(t.a.a(A.H($.q.memory).buffer),s,a)
if(b>0)B.k.A(r,0,b,m.gt())
q=$.q
q.toString
p=m.c
p.toString
q.free(p)
m.c=s
m.b=a}catch(o){$.q.free(s)
throw o}}else{n=new Uint32Array(a)
if(b>0){q=m.d
q.toString
B.k.A(n,0,b,q)}m.d=n
m.b=a}},
V(){var s,r,q=this
if(q.e)return
q.e=!0
if(q.a&&q.c!=null){s=$.q
s.toString
r=q.c
r.toString
s.free(r)
q.c=null}q.d=$.hu()
q.b=0}}
A.hT.prototype={
fY(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
for(m=c.length,l=d.length,k=0;k<f;++k){if(!(k<m))return A.a(c,k)
j=c[k]
if(!(k<l))return A.a(d,k)
i=d[k]
if(j<0||i<j||i>e)return!1}++g.f
$.dD=$.dD+(e*8+f*8)
m=g.c
if(e>m){if(m>0){$.q.free(g.r)
$.q.free(g.w)
g.c=g.w=g.r=0}s=e*2
r=A.b7(s*4)
q=null
try{q=A.b7(s*4)}catch(h){$.q.free(r)
throw h}g.r=r
g.w=q
g.c=s}m=g.d
if(f>m){if(m>0){$.q.free(g.x)
$.q.free(g.y)
g.d=g.y=g.x=0}p=f*2
o=A.b7(p*4)
n=null
try{n=A.b7(p*4)}catch(h){$.q.free(o)
throw h}g.x=o
g.y=n
g.d=p}m=t.a
B.e.A(A.hW(m.a(A.H($.q.memory).buffer),g.r,g.c),0,e,a)
B.e.A(A.hW(m.a(A.H($.q.memory).buffer),g.w,g.c),0,e,b)
B.f.A(A.e9(m.a(A.H($.q.memory).buffer),g.x,g.d),0,f,c)
B.f.A(A.e9(m.a(A.H($.q.memory).buffer),g.y,g.d),0,f,d)
return!0},
kQ(a,b,c,d,e,f,g,h,i,j,k,l){var s,r,q,p,o=this
if(e<2||f<=0||e>a.length||e>b.length||f>c.length||f>d.length||h<0||i<0||h>=j||i>=k||j>65535||k>65535||l.b==null)return-2
s=(j-h)*(k-i)
if(s>262144)return-2
if(s>o.e)o.e=s
if(!o.fY(a,b,c,d,e,f))return-2
r=new A.hV(o,f,h,i,j,k,g,l)
q=r.$0()
while(q===-1){p=l.a
l.aJ(p<32?32:p*2,0)
q=r.$0()}return q},
kR(a,b,c,d,e,f,g,h,i,j,k,l,m,n,a0,a1,a2){var s,r,q,p=this,o=!0
if(e>=2)if(f>0)if(e<=a.length)if(e<=b.length)if(f<=c.length)if(f<=d.length)if(h>=0)if(i>=0)if(h<j)if(i<k)if(j<=65535)if(k<=65535)o=l!=null&&l.b==null||m.c==null||a1<=0||a2===0
if(o)return-2
s=(j-h)*(k-i)
if(s>262144)return-2
if(s>p.e)p.e=s
if(!p.fY(a,b,c,d,e,f))return-2
r=new A.hU(p,f,h,i,j,k,g,l,m,n,a0,a1,a2)
q=r.$0()
for(;;){if(!(l!=null&&q===-1))break
o=l.a
l.aJ(o<32?32:o*2,0)
q=r.$0()}return q},
dN(a,b,c,d,e,f,g,h,i,j,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k=this
if(b<=0||b>128||b>(a.length/6|0)||a1<0||a2<0||a1>=a3||a2>=a4||a3>65535||a4>65535||a5.c==null||a8<=0||a9===0)return-2
s=(a3-a1)*(a4-a2)
if(s>262144)return-2
if(s>k.e)k.e=s
r=b*6
q=k.Q
if(r>q){q=k.z
if(q!==0){$.q.free(q)
k.Q=k.z=0}p=r<96?96:r*2
k.z=A.b7(p*4)
k.Q=p
q=p}B.e.A(A.hW(t.a.a(A.H($.q.memory).buffer),k.z,q),0,r,a)
$.dD=$.dD+r*4
$.ag=$.ag+1
q=$.q
q.toString
o=k.z
n=c?1:0
m=a0?1:0
l=a5.c
l.toString
return A.cp(q,"fl_bezier_fill_solid",[k.a,o,b,n,d,e,f,g,h,i,j,m,a1,a2,a3,a4,l,a5.b,a6,a7,a8,a9],t.S)},
kW(){if($.e5!==this){this.V()
return}var s=$.d9-1
$.d9=s
if(s>0)return
$.d9=0
$.e5=null
this.V()},
V(){var s,r=this
if(r.as)return
r.as=!0
if($.e5===r){$.e5=null
$.d9=0}s=r.a
if(s!==0)$.q.fl_dense_free(s)
$.q.free(r.b)
if(r.c>0){$.q.free(r.r)
$.q.free(r.w)
r.w=r.r=r.c=0}if(r.d>0){$.q.free(r.x)
$.q.free(r.y)
r.y=r.x=r.d=0}s=r.z
if(s>0){$.q.free(s)
r.Q=r.z=0}}}
A.hV.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j=this
$.ag=$.ag+1
s=$.q
s.toString
r=j.a
q=r.r
p=r.w
o=r.x
n=r.y
m=j.r?1:0
l=j.w
k=l.b
k.toString
return A.cp(s,"fl_dense_raster",[r.a,q,p,o,n,j.b,j.c,j.d,j.e,j.f,m,k,B.c.R(l.a,2),r.b],t.S)},
$S:1}
A.hU.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i,h=this
$.ag=$.ag+1
s=$.q
s.toString
r=h.a
q=r.r
p=r.w
o=r.x
n=r.y
m=h.r?1:0
l=h.w
k=l==null
j=k?null:l.b
if(j==null)j=0
l=k?0:B.c.R(l.a,2)
k=h.x
i=k.c
i.toString
return A.cp(s,"fl_dense_raster_solid",[r.a,q,p,o,n,h.b,h.c,h.d,h.e,h.f,m,j,l,r.b,i,k.b,h.y,h.z,h.Q,h.as],t.S)},
$S:1}
A.kS.prototype={
$4(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
if(f.b)return a
s=b+f.c
r=s+1
q=f.a
p=q.b
o=s>=p&&s<q.a
n=r>=p&&r<q.a
q=c!=null
if(q&&o){p=f.d
m=c+s
if(!(m>=0&&m<p.length))return A.a(p,m)
l=p[m]>>>24}else l=0
if(q&&n){q=f.d
p=c+r
if(!(p>=0&&p<q.length))return A.a(q,p)
k=q[p]>>>24}else k=0
q=d!=null
if(q&&o){p=f.d
m=d+s
if(!(m>=0&&m<p.length))return A.a(p,m)
j=p[m]>>>24}else j=0
if(q&&n){q=f.d
p=d+r
if(!(p>=0&&p<q.length))return A.a(q,p)
i=q[p]>>>24}else i=0
if((l&k&j&i)>>>0===255)q=255
else{q=f.e
p=256-q
m=f.f
m=(l*p+k*q)*(256-m)+(j*p+i*q)*m+32768>>>16
q=m}h=255-q
if(h===0)return a
q=f.r
p=q.$1(f.w*h)
if(typeof p!=="number")return A.O(p)
p=q.$1((a>>>16&255)*(255-p))
if(typeof p!=="number")return p.bj()
m=q.$1(f.x*h)
if(typeof m!=="number")return A.O(m)
m=q.$1((a>>>8&255)*(255-m))
if(typeof m!=="number")return m.bj()
g=q.$1(f.y*h)
if(typeof g!=="number")return A.O(g)
g=q.$1((a&255)*(255-g))
if(typeof g!=="number")return A.O(g)
return(a&4278190080|p<<16|m<<8|g)>>>0},
$S:99}
A.aP.prototype={
l(a){var s=this
s.b=0
s.d=s.c=2147483647
s.f=s.e=0},
bk(a){var s=this,r=[s.a,s.b,s.c,s.d,s.e,s.f],q=r[0],p=r[1],o=r[2],n=r[3],m=r[4],l=r[5]
s.a=a.a
a.a=q
s.b=a.b
a.b=p
s.c=a.c
a.c=o
s.d=a.d
a.d=n
s.e=a.e
a.e=m
s.f=a.f
a.f=l},
a1(a){var s
this.l(0)
s=a?1024:16384
if(this.a.gt().length>s*2)this.a.aJ(2048,0)},
aE(){return this.a1(!1)},
iW(){var s=this.a
s.aJ(Math.max(2,s.gt().length*2),this.b*2)},
k5(){var s,r=this,q=Math.max(1,r.b)*2,p=new A.bJ(q)
p.c7(q)
q=new A.aP(p)
s=r.b*2
if(p.gt().length<s)p.aJ(s,0)
B.f.A(p.gt(),0,s,r.a.gt())
q.b=r.b
q.c=r.c
q.d=r.d
q.e=r.e
q.f=r.f
return q},
bN(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
if(c<=0||d<=0)return!1
s=(d>256?256:d)-1
r=f.a.gt()
q=f.b
if(q>0){p=(q-1)*2
o=r.length
if(!(p>=0&&p<o))return A.a(r,p)
n=r[p]
if((n>>>16&65535)===a){m=p+1
if(!(m<o))return A.a(r,m)
l=r[m]
if((l&255)===s){k=l>>>8
if((n&65535)+k===b){r.$flags&2&&A.d(r)
r[m]=(k+c<<8|s)>>>0
j=b+c
if(j>f.e)f.e=j
return!1}}}}i=q*2
h=i+2>r.length
if(h)f.iW()
g=f.a.gt()
g.$flags&2&&A.d(g)
q=g.length
if(!(i>=0&&i<q))return A.a(g,i)
g[i]=(a<<16|b&65535)>>>0
o=i+1
if(!(o<q))return A.a(g,o)
g[o]=(c<<8|s)>>>0;++f.b
if(b<f.c)f.c=b
q=b+c
if(q>f.e)f.e=q
if(a<f.d)f.d=a
q=a+1
if(q>f.f)f.f=q
return h},
hO(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=2147483647,a2=-2147483647
if(a3<=0){a0.l(0)
return}if(a3>=256)return
s=a0.a.gt()
for(r=a0.b*2,q=s.$flags|0,p=s.length,o=a2,n=o,m=a1,l=m,k=0,j=0;j<r;j+=2){i=j+1
if(!(i<p))return A.a(s,i)
h=s[i]
g=B.c.O(((h&255)+1)*a3+128,8)
if(g===0)continue
if(!(j<p))return A.a(s,j)
f=s[j]
e=f&65535
d=f>>>16&65535
if(e<l)l=e
c=e+(h>>>8)
if(c>n)n=c
if(d<m)m=d
b=d+1
if(b>o)o=b
a=k+1
q&2&&A.d(s)
if(!(k<p))return A.a(s,k)
s[k]=f
k=a+1
s.$flags&2&&A.d(s)
if(!(a<p))return A.a(s,a)
s[a]=(h&4294967040|g-1)>>>0}a0.b=B.c.R(k,2)
a0.c=l
a0.d=m
a0.e=n
a0.f=o}}
A.hG.prototype={
eK(){var s,r,q,p=this
if(p.at&&!B.f.gS(p.b)){s=Math.max(0,p.ax)
r=p.b
q=Math.min(r.length,p.ay+1)
if(q>s)B.f.aw(r,s,q,-1)}p.at=!1
p.ax=0
p.ay=-1},
kS(a,b,c,d,e,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
c.l(0)
if(d>=a0||e>=a1||a.r===0)return
if(d<0)d=0
if(e<0)e=0
if(a0>65535)a0=65535
if(a1>65535)a1=65535
s=f.b.length
r=s===0
if(r||a1>s){s=r?f.a:s*2
q=Math.max(a1,s)
s=new Int32Array(q)
B.f.aw(s,0,q,-1)
f.b=s
f.at=!1
f.ax=0
f.ay=-1}else f.eK()
if(f.c.length===0){f.c=new Int32Array(8192)
f.d=new Int32Array(8192)
f.e=new Int32Array(8192)
f.f=new Int32Array(8192)}f.cy=d
f.db=e
f.dx=a0
f.dy=a1
f.fr=d*256
f.fx=e*256
f.fy=a0*256
f.go=a1*256
f.id=a1
s=e-1
f.k1=s
f.ax=a1
f.ay=s
f.at=!1
f.r=0
f.p3=!1
p=f.k3=f.k2=0
o=a.a
n=a.b
for(s=o.length,r=n.length;p<a.r;++p){m=a.c
if(!(p<m.length))return A.a(m,p)
l=m[p]
m=a.d
if(!(p<m.length))return A.a(m,p)
k=m[p]
if(k-l<2)continue
if(!(l>=0&&l<s))return A.a(o,l)
j=o[l]
if(!(l<r))return A.a(n,l)
i=n[l]
f.df()
f.k2=A.dW(j)
f.k3=A.dW(i)
for(h=l+1;h<k;++h){if(!(h<s))return A.a(o,h)
m=o[h]
if(!(h<r))return A.a(n,h)
g=n[h]
f.fG(A.dW(m),A.dW(g))}f.fG(A.dW(j),A.dW(i))}f.hY(b,c)},
kT(a,b,c,d,e,f,g,h,i,j,k){if(k===0||c>=e||d>=f||a.r===0)return!0
return!1},
df(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
if(!d.p3)return
d.p3=!1
s=d.p1
r=d.p2
q=s===0
if(q&&r===0)return
p=d.ok
if(p<d.db||p>=d.dy)return
o=d.k4
n=d.cy
if(o<n){if(q)return
o=n
m=0}else{if(o>=d.dx)return
m=r}if(p<d.id)d.id=p
if(p>d.k1)d.k1=p
if(p<d.ax)d.ax=p
if(p>d.ay)d.ay=p
d.at=!0
q=d.b
if(!(p>=0&&p<q.length))return A.a(q,p)
l=q[p]
for(q=d.f,k=q.length,j=d.c,i=j.length,h=-1;l!==-1;h=l,l=f){if(!(l>=0&&l<i))return A.a(j,l)
g=j[l]
if(g===o){q=d.d
if(!(l<q.length))return A.a(q,l)
k=q[l]
q.$flags&2&&A.d(q)
q[l]=k+s
k=d.e
if(!(l<k.length))return A.a(k,l)
q=k[l]
k.$flags&2&&A.d(k)
k[l]=q+m
return}if(g>o)break
if(!(l<k))return A.a(q,l)
f=q[l]}q=d.r
if(q===i){e=i*2
k=new Int32Array(e)
B.f.A(k,0,q,j)
d.c=k
q=new Int32Array(e)
B.f.A(q,0,d.r,d.d)
d.d=q
q=new Int32Array(e)
B.f.A(q,0,d.r,d.e)
d.e=q
q=new Int32Array(e)
B.f.A(q,0,d.r,d.f)
d.f=q}q=d.r++
k=d.c
k.$flags&2&&A.d(k)
if(!(q<k.length))return A.a(k,q)
k[q]=o
k=d.d
k.$flags&2&&A.d(k)
if(!(q<k.length))return A.a(k,q)
k[q]=s
k=d.e
k.$flags&2&&A.d(k)
if(!(q<k.length))return A.a(k,q)
k[q]=m
k=d.f
k.$flags&2&&A.d(k)
j=k.length
if(!(q<j))return A.a(k,q)
k[q]=l
if(h===-1){k=d.b
k.$flags&2&&A.d(k)
if(!(p<k.length))return A.a(k,p)
k[p]=q}else{if(!(h>=0&&h<j))return A.a(k,h)
k[h]=q}},
fI(a,b){var s=this
if(s.p3){if(s.k4===a&&s.ok===b)return
s.df()}s.k4=a
s.ok=b
s.p2=s.p1=0
s.p3=!0},
aZ(a,b,c,d,e){var s,r=this
if(e===0)return
s=r.cy
if(b<s){r.fI(s,a)
r.p1+=e
return}if(b>=r.dx)return
r.fI(b,a)
r.p1+=e
r.p2=r.p2+(c+d)*e},
bb(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=e-c
if(f===0||a<g.db||a>=g.dy)return
s=B.c.bC(B.c.O(b,8),32)
r=B.c.bC(B.c.O(d,8),32)
q=s*256
p=r*256
if(s===r){g.aZ(a,s,b-q,d-q,f)
return}o=d-b
n=b-q
if(d>b){m=g.cy
if(s<m){if(r<m){g.aZ(a,m,0,0,f)
return}l=c+B.c.a3((g.fr-b)*f,o)
g.aZ(a,m,0,0,l-c)
s=g.cy
k=l
n=0}else k=c
for(;;){if(!(s<r&&s<g.dx))break
j=s+1
i=c+B.c.a3((j*256-b)*f,o)
g.aZ(a,s,n,256,i-k)
k=i
s=j
n=0}if(s<g.dx)g.aZ(a,s,n,d-p,e-k)}else{m=g.dx
if(s>=m){if(r>=m)return
l=c+B.c.a3((g.fy-b)*f,o)
s=m-1
k=l
n=256}else k=c
for(;;){if(!(s>r&&s>=g.cy))break
i=c+B.c.a3((s*256-b)*f,o)
g.aZ(a,s,n,0,i-k);--s
k=i
n=256}m=g.cy
h=e-k
if(s<m)g.aZ(a,m,0,0,h)
else g.aZ(a,s,n,d-p,h)}},
fG(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.k2,a=c.k3
c.k2=a0
c.k3=a1
s=a0-b
r=a1-a
if(r===0)return
q=B.c.bC(B.c.O(a,8),32)
p=B.c.bC(B.c.O(a1,8),32)
o=c.db
n=q<o
if(n&&p<o)return
m=c.dy
l=q>=m
if(l&&p>=m)return
if(q===p){k=q*256
c.bb(q,b,a-k,a0,a1-k)
return}if(r>0){if(n){j=c.fx
i=b+B.c.a3((j-a)*s,r)
h=j
q=o}else{h=a
i=b}for(;;){if(!(q<p&&q<c.dy))break
o=q+1
g=o*256
f=b+B.c.a3((g-a)*s,r)
c.bb(q,i,h-q*256,f,256)
h=g
i=f
q=o}if(q<c.dy){n=q*256
c.bb(q,i,h-n,a0,a1-n)}}else{if(l){j=c.go
i=b+B.c.a3((j-a)*s,r)
q=m-1
h=j}else{h=a
i=b}if(q===p){if(q>=o){k=q*256
c.bb(q,i,h-k,a0,a1-k)}return}e=q*256
d=b+B.c.a3((e-a)*s,r)
if(q>=o)c.bb(q,i,h-e,d,0);--q
i=d
for(;;){if(!(q>p&&q>=c.db))break
f=b+B.c.a3((q*256-a)*s,r)
c.bb(q,i,256,f,0);--q
i=f}if(q>=c.db)c.bb(q,i,256,a0,a1-q*256)}},
hY(a,b){var s,r,q,p,o,n,m,l,k,j,i=this
i.df()
s=i.k1
r=i.id
if(s<r)return
q=Math.max(i.db,r)
p=Math.min(i.dy-1,s)
for(o=q;o<=p;++o){s=i.b
if(!(o>=0&&o<s.length))return A.a(s,o)
n=s[o]
s.$flags&2&&A.d(s)
s[o]=-1
if(n===-1)continue
m=i.cy
for(l=0;n!==-1;){s=i.c
if(!(n>=0&&n<s.length))return A.a(s,n)
k=s[n]
if(k>m&&l!==0){j=A.lD(l*512,a)
if(j>0)b.bN(o,m,k-m,j)}s=i.d
if(!(n<s.length))return A.a(s,n)
l+=s[n]
s=i.e
if(!(n<s.length))return A.a(s,n)
j=A.lD(l*512-s[n],a)
if(j>0)b.bN(o,k,1,j)
m=k+1
s=i.f
if(!(n<s.length))return A.a(s,n)
n=s[n]}if(l!==0&&m<i.dx){j=A.lD(l*512,a)
if(j>0)b.bN(o,m,i.dx-m,j)}}s=i.db-1
i.k1=s
r=i.dy
i.id=r
i.at=!1
i.ay=s
i.ax=r}}
A.ih.prototype={
gbz(){var s=this
if(!s.Q&&s.b){s.Q=!0
s.at=A.pC()}return s.at},
bB(a,b,c,d,e,f,g){var s,r,q,p,o=this,n=o.gbz()
if(n!=null){s=a.f
if(s>4096||a.r>256)o.z=!0
r=n.f
q=n.kQ(a.a,a.b,a.c,a.d,s,a.r,b,d,e,f,g,c.a)
o.r=o.r+(n.f-r)
if(q>=0){p=A.e9(t.a.a(A.H($.q.memory).buffer),n.b,4)
c.b=q
s=p.length
if(0>=s)return A.a(p,0)
c.c=p[0]
if(1>=s)return A.a(p,1)
c.d=p[1]
if(2>=s)return A.a(p,2)
c.e=p[2]
if(3>=s)return A.a(p,3)
c.f=p[3]
return}}s=o.ay;(s==null?o.ay=A.mX(o.a):s).kS(a,b,c,d,e,f,g)},
kU(a,b,c,d,e,f,g,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.gbz()
if(h==null||a4===0)return!1
s=a.f
if(s>4096||a.r>256)i.z=!0
r=h.f
q=a.a
p=a.b
o=a.c
n=a.d
m=a.r
l=c==null
k=h.kR(q,p,o,n,s,m,b,d,e,f,g,l?null:c.a,a0,a1,a2,a3,a4)
i.r=i.r+(h.f-r)
if(k<0)return!1
if(!l){j=A.e9(t.a.a(A.H($.q.memory).buffer),h.b,4)
c.b=k
s=j.length
if(0>=s)return A.a(j,0)
c.c=j[0]
if(1>=s)return A.a(j,1)
c.d=j[1]
if(2>=s)return A.a(j,2)
c.e=j[2]
if(3>=s)return A.a(j,3)
c.f=j[3]}++i.x
return!0},
kV(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q){if(this.gbz()==null||a.r===0||q===0)return!1
return!1},
dN(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,a0,a1){var s=this.gbz()
if(s==null||a1===0)return!1
if(s.dN(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,a0,a1)<0)return!1;++this.w;++this.x
return!0},
hV(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,a0,a1,a2,a3,a4,a5){var s,r=this,q=!0
if(r.gbz()!=null)if(r.d)if(a4!==0){s=a.f
if(s!==0)if(s<=1024){q=a.r
q=q===0||q>128}}if(q)return!1
q=r.ch
if(q==null)q=r.ch=new A.bD(new Float64Array(256))
q.b0(a.f*4)
a5.l(0)
a5.dX(a.r*2)
for(;;)return!1}}
A.ir.prototype={
$3(a,b,c){A.m_(this.a,this.b,this.c,b,c,a)},
$S:100}
A.io.prototype={
$3(a,b,c){var s=this.a,r=this.b
return B.c.I(B.d.W((a*(255-s)+b*(255-r)+r*s*c)/255),0,this.c)},
$S:101}
A.iq.prototype={
$1(a){var s,r,q=this
a+=q.a
s=q.b
if(s<0){r=q.c
a=r+(a-r)*r/(r-s)}s=q.d
if(s>1){r=q.c
a=r+(a-r)*(1-r)/(s-r)}return a},
$S:17}
A.l4.prototype={
hK(a7){var s=0,r=A.ky(t.H),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6
var $async$$1=A.kP(function(a8,a9){if(a8===1){o.push(a9)
s=p}for(;;)switch(s){case 0:p=4
b=n.a
s=!b.a?7:9
break
case 7:a=a7.a
a0=J.B(a)
if(A.j(A.Q(a0.h(a,0)))!==-1)throw A.b(B.am)
p=11
s=14
return A.cR(A.hr(A.H(A.H(v.G.self).fetch(A.E(a0.h(a,1)))),t.m),$async$$1)
case 14:m=a9
s=A.aB(m.ok)?15:16
break
case 15:a5=A
a6=A
s=18
return A.cR(A.hr(A.H(m.arrayBuffer()),t.a),$async$$1)
case 18:s=17
return A.cR(a5.t6(a6.lU(a9,0,null)),$async$$1)
case 17:case 16:p=4
s=13
break
case 11:p=10
a2=o.pop()
s=13
break
case 10:s=4
break
case 13:A.tm(n.b)
b.a=!0
l=null
k=null
b=$.q
j=A.kU([-2,b!=null])
l=j.a
k=j.b
A.H(v.G.self).postMessage(l,k)
s=8
break
case 9:i=null
s=a7.ghx()?19:20
break
case 19:h=t.Z.a(J.a1(a7.a,2))
b=!1
if(h.length>=2){a=h
if(0>=a.length){q=A.a(a,0)
s=1
break}if(a[0]===31){b=h
if(1>=b.length){q=A.a(b,1)
s=1
break}b=b[1]===139}}s=b?21:22
break
case 21:p=24
s=27
return A.cR(A.hj(h,16777216),$async$$1)
case 27:i=a9
p=4
s=26
break
case 24:p=23
a3=o.pop()
g=A.aD(a3)
i=B.al.k0("!gzip:"+A.K(g))
s=26
break
case 23:s=4
break
case 26:case 22:case 20:n.b.a.j(0,a7.hk(i))
case 8:p=2
s=6
break
case 4:p=3
a4=o.pop()
f=A.aD(a4)
e=null
d=null
c=A.kU([-3,A.K(f)])
e=c.a
d=c.b
A.H(v.G.self).postMessage(e,d)
s=6
break
case 3:s=2
break
case 6:case 1:return A.ko(q,r)
case 2:return A.kn(o.at(-1),r)}})
return A.kp($async$$1,r)},
$1(a){return this.hK(a)},
$S:102}
A.l3.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h
A.H(a)
try{m=t.dM.a(a.data)
s=new A.ez(m)
l=this.a
k=!1
if(l.a)if(s.ghx()){j=t.Z
if(j.a(J.a1(s.a,2)).length>=2){i=j.a(J.a1(s.a,2))
if(0>=i.length)return A.a(i,0)
if(i[0]===31){j=j.a(J.a1(s.a,2))
if(1>=j.length)return A.a(j,1)
j=j[1]===139}else j=k}else j=k
k=j}r=k
if(!l.a||l.b>0||r){++l.b
l.c=l.c.l1(new A.l2(l,this.b,s),t.H)
return}this.c.a.j(0,s.ka())}catch(h){q=A.aD(h)
p=null
o=null
n=A.kU([-3,A.K(q)])
p=n.a
o=n.b
A.H(v.G.self).postMessage(p,o)}},
$S:103}
A.l2.prototype={
$1(a){var s=0,r=A.ky(t.H),q=1,p=[],o=[],n=this
var $async$$1=A.kP(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:q=2
s=5
return A.cR(n.b.$1(n.c),$async$$1)
case 5:o.push(4)
s=3
break
case 2:o=[1]
case 3:q=1;--n.a.b
s=o.pop()
break
case 4:return A.ko(null,r)
case 1:return A.kn(p.at(-1),r)}})
return A.kp($async$$1,r)},
$S:104}
A.j1.prototype={
ae(a){var s=A.rX(a)
A.H(v.G.self).postMessage(s.a,s.b)}};(function aliases(){var s=J.c4.prototype
s.hX=s.E
s=A.C.prototype
s.eC=s.T})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_0,q=hunkHelpers._static_1,p=hunkHelpers._instance_2u,o=hunkHelpers._instance_1u,n=hunkHelpers._instance_0u
s(J,"r8","po",105)
r(A,"rl","pG",1)
q(A,"rJ","qd",5)
q(A,"rK","qe",5)
q(A,"rL","qf",5)
r(A,"oe","rD",0)
s(A,"rN","rq",14)
r(A,"rM","rp",0)
p(A.Y.prototype,"giw","ix",14)
q(A,"tj","cS",3)
var m
o(m=A.cK.prototype,"gl2","K",50)
o(m,"gc5","cX",51)
o(m,"gkd","ke",52)
o(m,"gkJ","kK",53)
o(m,"gkH","ef",54)
p(m=A.as.prototype,"gjT","v",23)
n(m,"gkh","ak",0)
q(A,"tn","aK",71)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.f,null)
q(A.f,[A.lJ,J.fo,A.en,J.cv,A.iE,A.l,A.dK,A.J,A.c2,A.V,A.ig,A.bF,A.e3,A.ew,A.eo,A.dQ,A.ey,A.a3,A.N,A.dL,A.cM,A.bM,A.is,A.i_,A.dR,A.eY,A.hO,A.e2,A.ad,A.e1,A.fr,A.eG,A.dd,A.iF,A.ki,A.bd,A.h0,A.kg,A.kd,A.fR,A.f1,A.b2,A.fV,A.bU,A.Y,A.fS,A.eq,A.eZ,A.fT,A.eB,A.cf,A.fW,A.bj,A.h9,A.iw,A.h4,A.bW,A.C,A.fh,A.fk,A.kl,A.hf,A.fY,A.fA,A.ep,A.j2,A.bq,A.ak,A.az,A.hc,A.ii,A.bP,A.fm,A.hZ,A.fl,A.jX,A.ek,A.cP,A.h7,A.hy,A.hP,A.d7,A.i4,A.h5,A.cQ,A.ax,A.cG,A.cI,A.fU,A.iG,A.e,A.fX,A.jN,A.h8,A.bf,A.j3,A.k2,A.j4,A.cK,A.jw,A.k1,A.bV,A.L,A.b0,A.bv,A.dh,A.h6,A.bh,A.aA,A.aw,A.h1,A.h_,A.ab,A.jI,A.M,A.aQ,A.jH,A.iC,A.ap,A.hb,A.ha,A.k6,A.aJ,A.ca,A.bc,A.c8,A.c9,A.jS,A.dU,A.c3,A.bH,A.bI,A.dT,A.dN,A.e0,A.hM,A.F,A.eX,A.ez,A.aZ,A.il,A.i1,A.bD,A.as,A.bJ,A.bs,A.hT,A.aP,A.hG,A.ih,A.j1])
q(J.fo,[J.dY,J.d3,J.e_,J.d5,J.d6,J.d4,J.cz])
q(J.e_,[J.c4,J.v,A.c6,A.eb])
q(J.c4,[J.fB,J.dc,J.bE])
r(J.fp,A.en)
r(J.hJ,J.v)
q(J.d4,[J.dZ,J.fq])
q(A.l,[A.ce,A.w,A.cC,A.ev,A.bN,A.ex,A.eF,A.fQ,A.ds])
q(A.ce,[A.cw,A.f7])
r(A.eE,A.cw)
r(A.eC,A.f7)
r(A.bA,A.eC)
q(A.J,[A.bB,A.bb,A.h2])
q(A.c2,[A.fg,A.hA,A.ff,A.fM,A.kY,A.l_,A.iz,A.iy,A.kq,A.jF,A.ij,A.hR,A.l8,A.l9,A.kv,A.iZ,A.j_,A.iK,A.iI,A.iJ,A.iS,A.iU,A.iQ,A.iN,A.iO,A.iX,A.iW,A.iM,A.iY,A.j7,A.j5,A.jc,A.j8,A.jb,A.j9,A.kf,A.j0,A.kD,A.jZ,A.jQ,A.jO,A.jP,A.jR,A.jU,A.jT,A.kb,A.kc,A.k9,A.hF,A.hE,A.le,A.ld,A.lg,A.lc,A.lh,A.ll,A.lt,A.lk,A.lr,A.lm,A.lo,A.ln,A.la,A.lb,A.kN,A.kS,A.ir,A.io,A.iq,A.l4,A.l3,A.l2])
q(A.fg,[A.hB,A.hC,A.hK,A.kZ,A.kr,A.kQ,A.jG,A.hQ,A.hS,A.jM,A.i5,A.i6,A.i7,A.i8,A.i9,A.ia,A.ib,A.kB,A.kA,A.iL,A.iP,A.iT,A.j6,A.jd,A.je,A.jW,A.kw,A.k0,A.lf,A.lu,A.lj,A.ls,A.lp,A.kG,A.kH,A.kI,A.kJ,A.kK,A.kL,A.kF,A.kM])
q(A.V,[A.br,A.bQ,A.fs,A.fO,A.fI,A.dJ,A.fZ,A.ba,A.eu,A.fN,A.bO,A.fi])
q(A.ff,[A.l6,A.i2,A.iA,A.iB,A.ke,A.jx,A.jB,A.jA,A.jz,A.jy,A.jE,A.jD,A.jC,A.ik,A.k5,A.k4,A.iD,A.jV,A.ix,A.kE,A.kk,A.kj,A.ic,A.id,A.iR,A.iV,A.iH,A.ja,A.jt,A.ju,A.jm,A.jn,A.jo,A.jp,A.jq,A.jr,A.js,A.jg,A.ji,A.jh,A.jv,A.jf,A.jk,A.jj,A.jl,A.k_,A.ka,A.k8,A.k7,A.li,A.lq,A.l0,A.hV,A.hU])
q(A.w,[A.ae,A.dP,A.aj,A.cA,A.aW])
q(A.ae,[A.cF,A.X,A.h3])
r(A.dO,A.cC)
r(A.d1,A.bN)
q(A.N,[A.dj,A.af,A.cg,A.bk])
r(A.eL,A.dj)
q(A.af,[A.eM,A.eN,A.eO,A.ch,A.bX,A.dn,A.eS,A.eT,A.dp,A.dq,A.dr,A.eU,A.bY,A.cj,A.eV,A.ck,A.cl])
q(A.cg,[A.D,A.dk,A.eP])
q(A.bk,[A.b5,A.eQ,A.dl,A.eR,A.ci,A.dm])
r(A.cx,A.dL)
q(A.bM,[A.dM,A.eW])
r(A.S,A.dM)
r(A.ef,A.bQ)
q(A.fM,[A.fJ,A.d0])
r(A.he,A.dJ)
r(A.a_,A.bb)
r(A.d8,A.c6)
q(A.eb,[A.e4,A.ay])
q(A.ay,[A.eH,A.eJ])
r(A.eI,A.eH)
r(A.c7,A.eI)
r(A.eK,A.eJ)
r(A.aY,A.eK)
q(A.c7,[A.da,A.e7])
q(A.aY,[A.fy,A.e8,A.ea,A.ec,A.ed,A.ee,A.bK])
r(A.dt,A.fZ)
r(A.eA,A.fV)
r(A.de,A.eZ)
r(A.f0,A.eq)
r(A.df,A.f0)
r(A.dg,A.eB)
r(A.cH,A.cf)
r(A.bi,A.eW)
r(A.b4,A.bi)
r(A.ft,A.fh)
q(A.fk,[A.hL,A.iv])
q(A.ba,[A.el,A.fn])
q(A.fY,[A.cO,A.di,A.dS,A.au,A.c5,A.bG])
q(A.bh,[A.bl,A.am,A.aE,A.b_])
r(A.fP,A.bq)
s(A.f7,A.C)
s(A.eH,A.C)
s(A.eI,A.a3)
s(A.eJ,A.C)
s(A.eK,A.a3)
s(A.de,A.fT)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{c:"int",i:"double",aC:"num",t:"String",n:"bool",az:"Null",x:"List",f:"Object",W:"Map",a8:"JSObject"},mangledNames:{},types:["~()","c()","c(c,c)","n(G)","n(aw)","~(~())","az()","~(@)","~(c,c)","n(@)","n()","~(x<G>)","~(t,t,c{poster!n})","az(@)","~(f,be)","@()","~(i,i,i,i,i,i,i,i)","i(i)","n(ab)","aN(@,e,aN?,c,c)","F()","aN()","~(aN,c)","~(i,i)","~(c)","c({curFpHi!c,curFpLo!c,curSlotPxOffset!c,isEmpty!n,maxX!c,maxY!c,minX!c,minY!c})","n(f,cG)","az(@,be)","F(c{dimensions:c})","~(c,@)","az(~())","i(t,i)","az(f,be)","~(@,c)","~(f?,f?)","aI<~>()","~(t,@)","@(@,t)","G(L)","@(t)","~(G)","@(@)","c(i,i)","c(c,n,i,i,i,i,i,i)","c(c,aA,c)","~(aA,dV)","c(c,c,c,c,c)","~(bf,c,n,c,i,i,c,n)","c(ab)","~(M,c,n,i,i,i,i,i,i,i,c,n)","F(F)","G(G)","bg(bg)","aw(aw)","ab(ab)","aA()","L()","b0()","aQ()","bl()","am()","aE()","b_()","ap()","M()","bV()","bv()","dh()","aw()","ab()","bf()","c(c)","n(c,x<nt>)","x<i>(c)","n(ap,cQ)","n(f,ax<as>)","~(aA)","~(c,n,c,n)","n(bI)","i(aC)","+(c,c,c)(c,+calls,copiedBytes(c,c),c)","n(f,ax<i>)","bS(c)","cd(c)","f(cd,c)","n(bV,ax<bs>)","n(t,+lastTouch,requiredFrames(c,c))","~(t,d7)","~(c,t)","~({contentKey!t,entryKey!t,frameIndex!c,frameStep!i,height!c,poster!n,reqId!c,startFrame!i,surfaceHandle!c,totalFrames!c,width!c})","~({cancelSlot!c,cancelToken!c,contentKey!t,entryKey!t,frameStep!i,height!c,poster!n,reqId!c,startFrame!i,stripCount!c,stripStart!c,totalFrames!c,width!c})","cd()","n(c,x<cI>)","~(c,+isEmpty,maxX,maxY,minX,minY(n,c,c,c,c))","~(f?)","~({bytes!bS,entryDiskBytes!c,fpHi!c,fpLo!c,geometryCopyBytes!c,kernelCalls!c,renderMicros!c,vectorRendered!n})","n(as,c)","~(aw,aP)","c(i,i,i)","c(c,c,c?,c?)","~(c,c,c)","c(c,c,i)","aI<~>(ez)","az(a8)","aI<~>(~)","c(@,@)","~(G,aP)","n(F)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"1;":a=>b=>b instanceof A.eL&&a.b(b.a),"2;":(a,b)=>c=>c instanceof A.D&&a.b(c.a)&&b.b(c.b),"2;calls,copiedBytes":(a,b)=>c=>c instanceof A.dk&&a.b(c.a)&&b.b(c.b),"2;lastTouch,requiredFrames":(a,b)=>c=>c instanceof A.eP&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.b5&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;contentKey,requestId":(a,b,c)=>d=>d instanceof A.eQ&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;entryKey,workerRamBytes":(a,b,c)=>d=>d instanceof A.dl&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;message,requestId":(a,b,c)=>d=>d instanceof A.ci&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;requestId,workerRamBytes":(a,b,c)=>d=>d instanceof A.dm&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;fpHi,fpLo,writtenWords":(a,b,c)=>d=>d instanceof A.eR&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;":a=>b=>b instanceof A.bX&&A.aG(a,b.a),"4;bytes,contentKey,options":a=>b=>b instanceof A.eS&&A.aG(a,b.a),"4;aliased,entryDiskBytes,fpHi,fpLo":a=>b=>b instanceof A.dn&&A.aG(a,b.a),"4;height,width,x,y":a=>b=>b instanceof A.eT&&A.aG(a,b.a),"4;originalRgb,path,property,slot":a=>b=>b instanceof A.dp&&A.aG(a,b.a),"5;":a=>b=>b instanceof A.dq&&A.aG(a,b.a),"5;deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes":a=>b=>b instanceof A.eU&&A.aG(a,b.a),"5;compressedBytes,crc31,entryDiskBytes,fpHi,fpLo":a=>b=>b instanceof A.dr&&A.aG(a,b.a),"5;isEmpty,maxX,maxY,minX,minY":a=>b=>b instanceof A.bY&&A.aG(a,b.a),"6;":a=>b=>b instanceof A.cj&&A.aG(a,b.a),"6;bytes,contentKey,options,sourceId,theme":a=>b=>b instanceof A.eV&&A.aG(a,b.a),"7;compressedCount,frameIndex,presented,renderMicros,requestId,vectorCount":a=>b=>b instanceof A.ck&&A.aG(a,b.a),"9;bytes,codec,fpHi,fpLo,maxX,maxY,minX,minY,words":a=>b=>b instanceof A.cl&&A.aG(a,b.a),"10;contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width":a=>b=>b instanceof A.eM&&A.aG(a,b.a),"12;contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width":a=>b=>b instanceof A.eN&&A.aG(a,b.a),"13;entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes":a=>b=>b instanceof A.eO&&A.aG(a,b.a),"24;compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes":a=>b=>b instanceof A.ch&&A.aG(a,b.a)}}
A.qD(v.typeUniverse,JSON.parse('{"bE":"c4","fB":"c4","dc":"c4","tE":"c6","dY":{"n":[],"R":[]},"d3":{"R":[]},"e_":{"a8":[]},"c4":{"a8":[]},"v":{"x":["1"],"w":["1"],"a8":[],"l":["1"]},"fp":{"en":[]},"hJ":{"v":["1"],"x":["1"],"w":["1"],"a8":[],"l":["1"]},"cv":{"T":["1"]},"d4":{"i":[],"aC":[],"bC":["aC"]},"dZ":{"i":[],"c":[],"aC":[],"bC":["aC"],"R":[]},"fq":{"i":[],"aC":[],"bC":["aC"],"R":[]},"cz":{"t":[],"bC":["t"],"i0":[],"R":[]},"ce":{"l":["2"]},"dK":{"T":["2"]},"cw":{"ce":["1","2"],"l":["2"],"l.E":"2"},"eE":{"cw":["1","2"],"ce":["1","2"],"w":["2"],"l":["2"],"l.E":"2"},"eC":{"C":["2"],"x":["2"],"ce":["1","2"],"w":["2"],"l":["2"]},"bA":{"eC":["1","2"],"C":["2"],"x":["2"],"ce":["1","2"],"w":["2"],"l":["2"],"C.E":"2","l.E":"2"},"bB":{"J":["3","4"],"W":["3","4"],"J.K":"3","J.V":"4"},"br":{"V":[]},"w":{"l":["1"]},"ae":{"w":["1"],"l":["1"]},"cF":{"ae":["1"],"w":["1"],"l":["1"],"ae.E":"1","l.E":"1"},"bF":{"T":["1"]},"cC":{"l":["2"],"l.E":"2"},"dO":{"cC":["1","2"],"w":["2"],"l":["2"],"l.E":"2"},"e3":{"T":["2"]},"X":{"ae":["2"],"w":["2"],"l":["2"],"ae.E":"2","l.E":"2"},"ev":{"l":["1"],"l.E":"1"},"ew":{"T":["1"]},"bN":{"l":["1"],"l.E":"1"},"d1":{"bN":["1"],"w":["1"],"l":["1"],"l.E":"1"},"eo":{"T":["1"]},"dP":{"w":["1"],"l":["1"],"l.E":"1"},"dQ":{"T":["1"]},"ex":{"l":["1"],"l.E":"1"},"ey":{"T":["1"]},"eL":{"dj":[],"N":[]},"eM":{"af":[],"N":[]},"eN":{"af":[],"N":[]},"eO":{"af":[],"N":[]},"D":{"cg":[],"N":[]},"ch":{"af":[],"N":[]},"dk":{"cg":[],"N":[]},"eP":{"cg":[],"N":[]},"b5":{"bk":[],"N":[]},"eQ":{"bk":[],"N":[]},"dl":{"bk":[],"N":[]},"eR":{"bk":[],"N":[]},"ci":{"bk":[],"N":[]},"dm":{"bk":[],"N":[]},"bX":{"af":[],"N":[]},"dn":{"af":[],"N":[]},"eS":{"af":[],"N":[]},"eT":{"af":[],"N":[]},"dp":{"af":[],"N":[]},"dq":{"af":[],"N":[]},"dr":{"af":[],"N":[]},"eU":{"af":[],"N":[]},"bY":{"af":[],"N":[]},"cj":{"af":[],"N":[]},"eV":{"af":[],"N":[]},"ck":{"af":[],"N":[]},"cl":{"af":[],"N":[]},"dL":{"W":["1","2"]},"cx":{"dL":["1","2"],"W":["1","2"]},"eF":{"l":["1"],"l.E":"1"},"cM":{"T":["1"]},"dM":{"bM":["1"],"bL":["1"],"w":["1"],"l":["1"]},"S":{"dM":["1"],"bM":["1"],"bL":["1"],"w":["1"],"l":["1"]},"ef":{"bQ":[],"V":[]},"fs":{"V":[]},"fO":{"V":[]},"eY":{"be":[]},"c2":{"cy":[]},"ff":{"cy":[]},"fg":{"cy":[]},"fM":{"cy":[]},"fJ":{"cy":[]},"d0":{"cy":[]},"fI":{"V":[]},"he":{"V":[]},"bb":{"J":["1","2"],"lM":["1","2"],"W":["1","2"],"J.K":"1","J.V":"2"},"aj":{"w":["1"],"l":["1"],"l.E":"1"},"e2":{"T":["1"]},"cA":{"w":["1"],"l":["1"],"l.E":"1"},"ad":{"T":["1"]},"aW":{"w":["ak<1,2>"],"l":["ak<1,2>"],"l.E":"ak<1,2>"},"e1":{"T":["ak<1,2>"]},"a_":{"bb":["1","2"],"J":["1","2"],"lM":["1","2"],"W":["1","2"],"J.K":"1","J.V":"2"},"cg":{"N":[]},"dj":{"N":[]},"bk":{"N":[]},"af":{"N":[]},"fr":{"pM":[],"i0":[]},"eG":{"fE":[]},"fQ":{"l":["fE"],"l.E":"fE"},"dd":{"T":["fE"]},"d8":{"c6":[],"a8":[],"R":[]},"bK":{"aY":[],"bS":[],"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"],"R":[],"C.E":"c","a3.E":"c"},"c6":{"a8":[],"R":[]},"eb":{"a8":[],"a9":[]},"e4":{"lA":[],"a8":[],"a9":[],"R":[]},"ay":{"aV":["1"],"a8":[],"a9":[]},"c7":{"C":["i"],"ay":["i"],"x":["i"],"aV":["i"],"w":["i"],"a8":[],"a9":[],"l":["i"],"a3":["i"]},"aY":{"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"]},"da":{"c7":[],"aN":[],"C":["i"],"ay":["i"],"x":["i"],"aV":["i"],"w":["i"],"a8":[],"a9":[],"l":["i"],"a3":["i"],"R":[],"C.E":"i","a3.E":"i"},"e7":{"c7":[],"dV":[],"C":["i"],"ay":["i"],"x":["i"],"aV":["i"],"w":["i"],"a8":[],"a9":[],"l":["i"],"a3":["i"],"R":[],"C.E":"i","a3.E":"i"},"fy":{"aY":[],"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"],"R":[],"C.E":"c","a3.E":"c"},"e8":{"aY":[],"hI":[],"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"],"R":[],"C.E":"c","a3.E":"c"},"ea":{"aY":[],"lF":[],"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"],"R":[],"C.E":"c","a3.E":"c"},"ec":{"aY":[],"m3":[],"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"],"R":[],"C.E":"c","a3.E":"c"},"ed":{"aY":[],"cd":[],"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"],"R":[],"C.E":"c","a3.E":"c"},"ee":{"aY":[],"C":["c"],"ay":["c"],"x":["c"],"aV":["c"],"w":["c"],"a8":[],"a9":[],"l":["c"],"a3":["c"],"R":[],"C.E":"c","a3.E":"c"},"fZ":{"V":[]},"dt":{"bQ":[],"V":[]},"f1":{"T":["1"]},"ds":{"l":["1"],"l.E":"1"},"b2":{"V":[]},"eA":{"fV":["1"]},"Y":{"aI":["1"]},"eZ":{"nh":["1"],"ny":["1"],"cJ":["1"]},"de":{"fT":["1"],"eZ":["1"],"nh":["1"],"ny":["1"],"cJ":["1"]},"df":{"f0":["1"],"eq":["1"]},"dg":{"eB":["1"],"fK":["1"],"cJ":["1"]},"eB":{"fK":["1"],"cJ":["1"]},"f0":{"eq":["1"]},"cH":{"cf":["1"]},"fW":{"cf":["@"]},"bi":{"bM":["1"],"lN":["1"],"bL":["1"],"w":["1"],"l":["1"]},"b4":{"bi":["1"],"bM":["1"],"lN":["1"],"bL":["1"],"w":["1"],"l":["1"]},"bW":{"T":["1"]},"J":{"W":["1","2"]},"bM":{"bL":["1"],"w":["1"],"l":["1"]},"eW":{"bM":["1"],"bL":["1"],"w":["1"],"l":["1"]},"h2":{"J":["t","@"],"W":["t","@"],"J.K":"t","J.V":"@"},"h3":{"ae":["t"],"w":["t"],"l":["t"],"ae.E":"t","l.E":"t"},"ft":{"fh":["f?","t"]},"i":{"aC":[],"bC":["aC"]},"c":{"aC":[],"bC":["aC"]},"x":{"w":["1"],"l":["1"]},"aC":{"bC":["aC"]},"t":{"bC":["t"],"i0":[]},"fY":{"d2":[]},"dJ":{"V":[]},"bQ":{"V":[]},"ba":{"V":[]},"el":{"V":[]},"fn":{"V":[]},"eu":{"V":[]},"fN":{"V":[]},"bO":{"V":[]},"fi":{"V":[]},"fA":{"V":[]},"ep":{"V":[]},"hc":{"be":[]},"lA":{"a9":[]},"lF":{"x":["c"],"w":["c"],"a9":[],"l":["c"]},"bS":{"x":["c"],"w":["c"],"a9":[],"l":["c"]},"qb":{"x":["c"],"w":["c"],"a9":[],"l":["c"]},"pl":{"x":["c"],"w":["c"],"a9":[],"l":["c"]},"m3":{"x":["c"],"w":["c"],"a9":[],"l":["c"]},"hI":{"x":["c"],"w":["c"],"a9":[],"l":["c"]},"cd":{"x":["c"],"w":["c"],"a9":[],"l":["c"]},"aN":{"x":["i"],"w":["i"],"a9":[],"l":["i"]},"dV":{"x":["i"],"w":["i"],"a9":[],"l":["i"]},"cO":{"d2":[]},"L":{"G":[]},"b0":{"G":[]},"bl":{"bh":[],"G":[]},"M":{"G":[],"bg":[]},"aQ":{"G":[]},"am":{"bh":[],"G":[]},"aE":{"bh":[],"G":[]},"b_":{"bh":[],"G":[]},"ap":{"bg":[]},"di":{"d2":[]},"bh":{"G":[]},"dS":{"d2":[]},"au":{"d2":[]},"c5":{"d2":[]},"bG":{"d2":[]}}'))
A.qC(v.typeUniverse,JSON.parse('{"f7":2,"ay":1,"cf":1,"eW":1,"fk":2}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",i:"The number of bytes to view must be a multiple of 4",f:"Unescaped control character in string at "}
var t=(function rtii(){var s=A.b8
return{bm:s("@<~>"),v:s("b2"),bP:s("bC<@>"),M:s("S<t>"),Y:s("w<@>"),fz:s("V"),mC:s("c3"),fn:s("dU"),kj:s("aN()"),k:s("cy"),gN:s("l<bI>"),id:s("l<i>"),fm:s("l<c>"),mr:s("v<aN>"),fa:s("v<dV>"),aQ:s("v<hI>"),iA:s("v<x<i>>"),B:s("v<bI>"),aA:s("v<bK>"),G:s("v<f>"),b3:s("v<bc>"),hL:s("v<as>"),p9:s("v<ek>"),kk:s("v<+(f,au)>"),hr:s("v<+(+(f,au),+originalRgb,path,property,slot(c?,x<t>,au,t?))>"),I:s("v<+(n,n)>"),fK:s("v<aP>"),s:s("v<t>"),d:s("v<F>"),bs:s("v<bS>"),dz:s("v<bf>"),Q:s("v<bg>"),dq:s("v<cI>"),E:s("v<ab>"),hi:s("v<aw>"),gs:s("v<h5>"),o:s("v<G>"),lQ:s("v<L>"),ml:s("v<ap>"),df:s("v<n>"),n:s("v<i>"),dG:s("v<@>"),X:s("v<c>"),dI:s("v<bs?>"),dM:s("v<f?>"),gP:s("v<F?>"),n1:s("v<ab?>"),jf:s("v<aA?>"),fe:s("v<bv?>"),g2:s("v<aC>"),T:s("d3"),m:s("a8"),dY:s("bE"),dX:s("aV<@>"),g:s("a_<f,f>"),ng:s("a_<f,cG>"),f8:s("a_<ab,c>"),bR:s("a_<ap,cQ>"),eB:s("a_<W<t,@>,am>"),hf:s("a_<f,ax<as>>"),dl:s("a_<f,ax<i>>"),kP:s("a_<bf,+(c,c,c)>"),eG:s("a_<bV,ax<bs>>"),ez:s("x<f>"),c_:s("x<bc>"),nC:s("x<+(f,au)>"),bF:s("x<t>"),x:s("x<F>"),p3:s("x<u2>"),R:s("x<bg>"),pi:s("x<cI>"),fd:s("x<nt>"),u:s("x<G>"),bd:s("x<i>"),j:s("x<@>"),L:s("x<c>"),ad:s("c5"),bB:s("au"),i3:s("d7"),nK:s("bG"),g6:s("bI"),P:s("W<t,@>"),ac:s("W<ab,c>"),f:s("W<@,@>"),fC:s("W<c,ab>"),hs:s("W<t,+lastTouch,requiredFrames(c,c)>"),ly:s("W<ab,+(c,e)>"),a:s("d8"),dQ:s("c7"),aj:s("aY"),Z:s("bK"),b:s("az"),K:s("f"),a8:s("c9"),lZ:s("tF"),aK:s("+()"),kE:s("+contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),mO:s("+contentKey,entryKey,frameIndex,frameStep,height,poster,requestId,startFrame,surfaceHandle,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),om:s("+contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),iK:s("+entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),cY:s("+cancelSlot,cancelToken,contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),nt:s("+(f?)"),es:s("+compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),ia:s("+(bH,au)"),km:s("+(W<t,@>,e)"),j7:s("+(f,au)"),bj:s("+(c,e)"),oQ:s("+lastTouch,requiredFrames(c,c)"),nH:s("+entryKey(f?,f?)"),os:s("+sharedCacheId(f?,f?)"),c6:s("+contentKey,requestId(f?,f?,f?)"),gx:s("+contentKey,scene(f?,f?,f?)"),b1:s("+entryKey,workerRamBytes(f?,f?,f?)"),k2:s("+message,requestId(f?,f?,f?)"),dN:s("+bytes,contentKey,options(f?,f?,f?,f?)"),ai:s("+(t,i,i,i,i)"),fA:s("+deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes(f?,f?,f?,f?,f?)"),dc:s("+bytes,contentKey,options,sourceId,theme(f?,f?,f?,f?,f?,f?)"),lu:s("fE"),in:s("bL<f>"),gi:s("bL<t>"),l:s("be"),N:s("t"),A:s("F"),aJ:s("R"),do:s("bQ"),jv:s("a9"),D:s("bS"),cx:s("dc"),aO:s("ev<G>"),o_:s("ex<cP>"),cI:s("de<f?>"),c:s("bf"),iQ:s("cG"),oh:s("dh"),p:s("bg"),_:s("Y<@>"),hy:s("Y<c>"),cU:s("Y<~>"),eq:s("bh"),iB:s("bV"),ct:s("M"),C:s("ab"),bY:s("b4<W<t,@>>"),gF:s("b4<f>"),eP:s("b4<G>"),lH:s("b4<bv>"),J:s("aw"),bQ:s("u8"),t:s("G"),cf:s("b_"),aP:s("h7"),nS:s("cP"),oU:s("ax<bs>"),lP:s("ax<as>"),hN:s("ax<i>"),kx:s("L"),gL:s("f_<f?>"),dd:s("ha"),be:s("cQ"),r:s("ap"),cl:s("aA"),a9:s("bv"),y:s("n"),d8:s("n()"),iW:s("n(f)"),iv:s("n(G)"),i:s("i"),z:s("@"),mY:s("@()"),w:s("@(f)"),U:s("@(f,be)"),S:s("c"),hB:s("aN(@,e,aN?,c,c)?"),gK:s("aI<az>?"),mU:s("a8?"),mi:s("x<@>?"),kl:s("x<c>?"),lG:s("W<t,t>?"),f9:s("W<t,F>?"),h:s("W<t,@>?"),lx:s("W<+(t,i,i,i,i),bf>?"),jg:s("W<t,+(W<t,@>,e)>?"),eo:s("bK?"),iD:s("f?"),bT:s("ek?"),ja:s("bL<f>?"),et:s("bL<bv>?"),bl:s("t?"),mc:s("F?"),nh:s("bS?"),lT:s("cf<@>?"),F:s("bU<@,@>?"),V:s("h4?"),l7:s("cP?"),oi:s("eX?"),iw:s("aA?"),fU:s("n?"),e:s("n()?"),jX:s("i?"),aV:s("c?"),jh:s("aC?"),jE:s("~()?"),W:s("~(c,n,c,n)?"),q:s("aC"),H:s("~"),O:s("~()"),i6:s("~(f)"),b9:s("~(f,be)"),lc:s("~(t,@)"),oI:s("~(G)"),g9:s("~(aA)"),gJ:s("~(i,i)"),n0:s("~(i,i,i,i,i,i,i,i)"),lD:s("~(c,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.ar=J.fo.prototype
B.a=J.v.prototype
B.G=J.dY.prototype
B.c=J.dZ.prototype
B.as=J.d3.prototype
B.d=J.d4.prototype
B.u=J.cz.prototype
B.at=J.bE.prototype
B.au=J.e_.prototype
B.a4=A.e4.prototype
B.e=A.da.prototype
B.l=A.e7.prototype
B.f=A.e8.prototype
B.aI=A.ea.prototype
B.aJ=A.ec.prototype
B.k=A.ed.prototype
B.o=A.bK.prototype
B.a5=J.fB.prototype
B.Q=J.dc.prototype
B.ad=new A.dQ(A.b8("dQ<0&>"))
B.bW=new A.fl()
B.S=new A.fl()
B.T=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.ae=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.aj=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.af=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.ai=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.ah=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.ag=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.U=function(hooks) { return hooks; }

B.z=new A.ft()
B.ak=new A.fA()
B.h=new A.ig()
B.al=new A.iv()
B.m=new A.iw()
B.V=new A.fW()
B.b=new A.hb()
B.E=new A.hc()
B.W=new A.dS(0,"strict")
B.p=new A.dS(1,"lenient")
B.a_=s([],t.B)
B.F=new A.dT(null,B.a_)
B.am=new A.bq("Incompatible FastLottie worker host",null,null)
B.an=new A.bq("Compressed scene payload must be decoded before worker registration",null,null)
B.ao=new A.bq("Invalid raster worker request",null,null)
B.ap=new A.bq("Expected JSON object at root",null,null)
B.aq=new A.bq("Lottie gzip payload exceeds decode budget",null,null)
B.av=new A.hL(null)
B.q=s([0],t.n)
B.X=s([0,0],t.n)
B.A=s([0,0,0],t.n)
B.aw=s([1],t.n)
B.H=s([100],t.n)
B.ax=s([100,100],t.n)
B.y=new A.bG(0,"slot")
B.M=new A.bG(1,"path")
B.N=new A.bG(2,"originalColor")
B.O=new A.bG(3,"all")
B.ay=s([B.y,B.M,B.N,B.O],A.b8("v<bG>"))
B.az=s([10,7,2,7,0,0,0],t.X)
B.n=new A.au(0,"color")
B.r=new A.au(1,"opacity")
B.D=new A.au(2,"strokeWidth")
B.L=new A.au(3,"rotation")
B.B=new A.au(4,"position")
B.w=new A.au(5,"scale")
B.x=new A.au(6,"gradient")
B.aA=s([B.n,B.r,B.D,B.L,B.B,B.w,B.x],A.b8("v<au>"))
B.I=s([],A.b8("v<dU>"))
B.a0=s([],t.s)
B.a1=s([],t.Q)
B.J=s([],t.o)
B.Z=s([],t.df)
B.Y=s([],t.n)
B.a2=s([],t.dG)
B.aB=s([],t.I)
B.K=new A.c5(0,"replace")
B.a3=new A.c5(1,"add")
B.aF=new A.c5(2,"multiply")
B.aC=s([B.K,B.a3,B.aF],A.b8("v<c5>"))
B.aD=s(["_initialize","malloc","free","fastlottie_clear_pixels","fastlottie_fill_solid_spans_v2","fastlottie_blend_rect","fastlottie_blend_solid_v2","fastlottie_inner_shadow","fastlottie_gradient_spans_v2","fastlottie_composite_matte","fl_dense_new","fl_dense_free","fl_dense_trim","fl_dense_raster","fl_dense_raster_solid","fl_bezier_fill_solid"],t.s)
B.aE=s([10,7,7,7,7,7],t.X)
B.v=s([1,10,100,1000,1e4,1e5,1e6,1e7,1e8,1e9,1e10,1e11,1e12,1e13,1e14,1e15],t.n)
B.aG=new A.bH(B.O,B.a0,null)
B.P={}
B.t=new A.cx(B.P,[],A.b8("cx<t,F>"))
B.aH=new A.cx(B.P,[],A.b8("cx<@,@>"))
B.b9=new A.eL(4)
B.a6=new A.D(0,0)
B.ba=new A.D(0,-1)
B.bb=new A.D(1,4)
B.bc=new A.D(2,0)
B.bd=new A.D(3,1)
B.be=new A.D(4,1)
B.bf=new A.D(5,1)
B.bg=new A.D(null,null)
B.bh=new A.b5(0,0,0)
B.bi=new A.bX([0/0,0/0,0/0,0/0])
B.bj=new A.aZ(0,0,0,0)
B.aZ={ty:0,nm:1,mn:2,ix:3,a:4,p:5,s:6,r:7,so:8,eo:9}
B.bk=new A.S(B.aZ,10,t.M)
B.aY={ty:0,nm:1,mn:2,ix:3,hd:4,c:5,o:6,r:7,w:8,lc:9,lj:10,ml:11,ml2:12,d:13,bm:14,g:15,s:16,e:17,t:18,h:19,a:20}
B.bl=new A.S(B.aY,21,t.M)
B.aL={v:0,i:1,o:2,c:3}
B.bm=new A.S(B.aL,4,t.M)
B.b_={ty:0,nm:1,mn:2,c:3,o:4,a:5,s:6,d:7,ch:8,bm:9,no:10}
B.bn=new A.S(B.b_,11,t.M)
B.aQ={ty:0,nm:1,mn:2,ix:3,v:4}
B.a7=new A.S(B.aQ,5,t.M)
B.b4={t:0,s:1,e:2,h:3,i:4,o:5,to:6,ti:7,n:8}
B.bo=new A.S(B.b4,9,t.M)
B.aU={inv:0,mode:1,pt:2,o:3,x:4,nm:5}
B.bp=new A.S(B.aU,6,t.M)
B.b2={ddd:0,ind:1,ty:2,nm:3,sr:4,st:5,ip:6,op:7,ks:8,shapes:9,parent:10,ao:11,bm:12,tt:13,td:14,tp:15,masksProperties:16,hasMask:17,ef:18,hd:19,cl:20,ln:21,refId:22,w:23,h:24,ct:25,sw:26,sh:27,sc:28,tm:29,sy:30}
B.bq=new A.S(B.b2,31,t.M)
B.aX={a:0,k:1,ix:2,x:3,l:4}
B.a8=new A.S(B.aX,5,t.M)
B.b8={v:0,fr:1,ip:2,op:3,w:4,h:5,nm:6,ddd:7,assets:8,layers:9,markers:10,meta:11,fonts:12,chars:13,slots:14,tgs:15,comps:16,fitz:17,props:18}
B.br=new A.S(B.b8,19,t.M)
B.b5={ty:0,nm:1,mn:2,ix:3,hd:4,it:5,np:6,cix:7,bm:8,cl:9}
B.bs=new A.S(B.b5,10,t.M)
B.b0={hix:0}
B.a9=new A.S(B.b0,1,t.M)
B.aP={s:0,x:1,y:2,ix:3}
B.bt=new A.S(B.aP,4,t.M)
B.b7={sid:0,a:1,k:2,ix:3,x:4,l:5}
B.bu=new A.S(B.b7,6,t.M)
B.b1={ty:0,nm:1,mn:2,ix:3,hd:4,bm:5,c:6,o:7,m:8,tr:9}
B.bv=new A.S(B.b1,10,t.M)
B.aN={ty:0,nm:1,mn:2,ix:3,hd:4,ks:5,ind:6,d:7,bm:8}
B.bw=new A.S(B.aN,9,t.M)
B.aR={ty:0,nm:1,mn:2,ix:3,hd:4,mm:5,bm:6,cix:7}
B.bx=new A.S(B.aR,8,t.M)
B.aa=new A.S(B.P,0,t.M)
B.aO={a:0,s:1,i:2,f:3,n:4}
B.by=new A.S(B.aO,5,t.M)
B.b6={ty:0,nm:1,mn:2,ix:3,hd:4,sy:5,pt:6,p:7,r:8,ir:9,is:10,or:11,os:12,d:13,bm:14}
B.bz=new A.S(B.b6,15,t.M)
B.aK={ty:0,nm:1,np:2,mn:3,ix:4,en:5,ef:6}
B.bA=new A.S(B.aK,7,t.M)
B.aM={ty:0,nm:1,mn:2,ix:3,hd:4,p:5,s:6,r:7,d:8,bm:9}
B.bB=new A.S(B.aM,10,t.M)
B.aW={n:0,nm:1,v:2}
B.bC=new A.S(B.aW,3,t.M)
B.aV={ty:0,nm:1,mn:2,ix:3,hd:4,s:5,e:6,o:7,m:8,bm:9}
B.bD=new A.S(B.aV,10,t.M)
B.aT={ty:0,nm:1,mn:2,ix:3,hd:4,a:5,p:6,s:7,r:8,o:9,sk:10,sa:11,rx:12,ry:13,rz:14,or:15}
B.bE=new A.S(B.aT,16,t.M)
B.aS={ty:0,nm:1,mn:2,ix:3,hd:4,bm:5,r:6}
B.bF=new A.S(B.aS,7,t.M)
B.b3={p:0,k:1}
B.bG=new A.S(B.b3,2,t.M)
B.bH=A.bn("tt")
B.bI=A.bn("lA")
B.bJ=A.bn("aN")
B.bK=A.bn("dV")
B.bL=A.bn("pl")
B.bM=A.bn("hI")
B.bN=A.bn("lF")
B.bO=A.bn("f")
B.bP=A.bn("m3")
B.bQ=A.bn("cd")
B.bR=A.bn("qb")
B.bS=A.bn("bS")
B.i=new A.e(null,null)
B.bT=new A.e(B.i,"layers")
B.ab=new A.di(0,"fill")
B.bU=new A.di(1,"setMatte")
B.ac=new A.di(2,"control")
B.j=new A.cO(0,"empty")
B.C=new A.cO(1,"flq")
B.bV=new A.cO(2,"rle32")
B.R=new A.cO(3,"rawU32")})();(function staticFields(){$.jL=null
$.b1=A.h([],t.G)
$.n6=null
$.n7=null
$.i3=0
$.lV=A.rl()
$.mR=null
$.mQ=null
$.ol=null
$.od=null
$.oq=null
$.kT=null
$.l1=null
$.mt=null
$.jY=A.h([],A.b8("v<x<f>?>"))
$.dv=null
$.f8=null
$.f9=null
$.mf=!1
$.a0=B.m
$.n4=1
$.q=null
$.mp=null
$.ag=0
$.dD=0
$.e5=null
$.d9=0})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"tv","ot",()=>A.kV("_$dart_dartClosure"))
s($,"tu","my",()=>A.kV("_$dart_dartClosure_dartJSInterop"))
s($,"u4","oL",()=>A.hY(0))
s($,"um","oT",()=>B.m.cr(B.m,A.b8("aI<~>()").a(new A.l6()),A.b8("aI<~>")))
s($,"uj","oS",()=>A.h([new J.fp()],A.b8("v<en>")))
s($,"tT","oB",()=>A.bR(A.it({
toString:function(){return"$receiver$"}})))
s($,"tU","oC",()=>A.bR(A.it({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"tV","oD",()=>A.bR(A.it(null)))
s($,"tW","oE",()=>A.bR(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"tZ","oH",()=>A.bR(A.it(void 0)))
s($,"u_","oI",()=>A.bR(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"tY","oG",()=>A.bR(A.no(null)))
s($,"tX","oF",()=>A.bR(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"u1","oK",()=>A.bR(A.no(void 0)))
s($,"u0","oJ",()=>A.bR(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"u3","mE",()=>A.qc())
s($,"ty","mz",()=>$.oT())
s($,"ud","oR",()=>A.hY(4096))
s($,"ub","oP",()=>new A.kk().$0())
s($,"uc","oQ",()=>new A.kj().$0())
s($,"uh","dH",()=>A.l7(B.bO))
s($,"tI","mC",()=>{A.pI()
return $.i3})
s($,"ts","mx",()=>A.fz(0))
s($,"tr","hs",()=>A.hY(0))
s($,"tH","oz",()=>A.fz(16384))
s($,"tG","oy",()=>A.hY(65536))
s($,"ue","mG",()=>A.fF("content\\('([^']*)'\\)"))
s($,"u7","oO",()=>A.fF("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*transform\\.[xy]Position;\\s*$"))
s($,"u5","oM",()=>A.fF("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*((?:content\\('[^']*'\\)\\.)+)(transform\\.scale|transform\\.rotation|opacity);\\s*$"))
s($,"u6","oN",()=>A.fF('[\\\\"\\x00-\\x1f]'))
s($,"u9","mF",()=>A.fF("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*thisComp\\.layer\\('([^']*)'\\)\\.((?:content\\('[^']*'\\)\\.)+)path;\\s*$"))
s($,"ua","bz",()=>{var r=null,q=$.b9()
return A.hd(q,q,$.cs(),$.U(),$.aU(),r,r,r,r)})
s($,"ui","mH",()=>new A.fm(new WeakMap(),"lottieExprHint",A.b8("fm<n>")))
s($,"tw","ht",()=>A.pg(A.lR(0)))
s($,"tA","ov",()=>A.lR(0))
s($,"tz","mA",()=>A.lQ(0))
s($,"tB","ow",()=>A.lS(0))
s($,"tC","mB",()=>new A.eX(A.lQ(0),A.lQ(0)))
s($,"tD","ox",()=>A.lR(0))
s($,"tQ","U",()=>A.es(A.e6(A.h([0],t.n)),!1))
s($,"tP","cZ",()=>A.es(A.e6(A.h([1],t.n)),!1))
s($,"tN","aU",()=>A.es(A.e6(A.h([100],t.n)),!1))
s($,"tR","b9",()=>A.es(A.e6(A.h([0,0],t.n)),!1))
s($,"tO","cs",()=>A.es(A.e6(A.h([100,100],t.n)),!1))
s($,"tS","lw",()=>A.es(A.e6(A.h([0,0,0],t.n)),!0))
s($,"tM","lv",()=>A.q7())
s($,"tL","mD",()=>A.q6())
s($,"uk","mI",()=>A.fz(16384))
s($,"uf","ct",()=>A.lS(0))
s($,"ug","hu",()=>A.fz(0))
s($,"tx","ou",()=>A.lS(0))
s($,"tK","oA",()=>A.fz(16384))})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.c6,ArrayBuffer:A.d8,ArrayBufferView:A.eb,DataView:A.e4,Float32Array:A.da,Float64Array:A.e7,Int16Array:A.fy,Int32Array:A.e8,Int8Array:A.ea,Uint16Array:A.ec,Uint32Array:A.ed,Uint8ClampedArray:A.ee,CanvasPixelArray:A.ee,Uint8Array:A.bK})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.ay.$nativeSuperclassTag="ArrayBufferView"
A.eH.$nativeSuperclassTag="ArrayBufferView"
A.eI.$nativeSuperclassTag="ArrayBufferView"
A.c7.$nativeSuperclassTag="ArrayBufferView"
A.eJ.$nativeSuperclassTag="ArrayBufferView"
A.eK.$nativeSuperclassTag="ArrayBufferView"
A.aY.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$1$1=function(a){return this(a)}
Function.prototype.$2$0=function(){return this()}
Function.prototype.$1$0=function(){return this()}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$6=function(a,b,c,d,e,f){return this(a,b,c,d,e,f)}
Function.prototype.$9=function(a,b,c,d,e,f,g,h,i){return this(a,b,c,d,e,f,g,h,i)}
Function.prototype.$8=function(a,b,c,d,e,f,g,h){return this(a,b,c,d,e,f,g,h)}
Function.prototype.$12=function(a,b,c,d,e,f,g,h,i,j,k,l){return this(a,b,c,d,e,f,g,h,i,j,k,l)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.tb
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()