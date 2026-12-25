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
if(a[b]!==s){A.ug(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.i(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.mx(b)
return new s(c,this)}:function(){if(s===null)s=A.mx(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.mx(a).prototype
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
mB(a,b,c,d){return{i:a,p:b,e:c,x:d}},
l0(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.mz==null){A.tW()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.b(A.nJ("Return interceptor for "+A.G(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.jV
if(o==null)o=$.jV=A.l_(n)
p=q[o]}if(p!=null)return p
p=A.u0(a)
if(p!=null)return p
if(typeof a=="function")return B.aQ
s=Object.getPrototypeOf(a)
if(s==null)return B.aj
if(s===Object.prototype)return B.aj
if(typeof q=="function"){o=$.jV
if(o==null)o=$.jV=A.l_(n)
Object.defineProperty(q,o,{value:B.Y,enumerable:false,writable:true,configurable:true})
return B.Y}return B.Y},
lN(a,b){if(a<0||a>4294967295)throw A.b(A.aa(a,0,4294967295,"length",null))
return J.n8(new Array(a),b)},
n7(a,b){if(a<0||a>4294967295)throw A.b(A.aa(a,0,4294967295,"length",null))
return J.n8(new Array(a),b)},
lO(a,b){if(a<0)throw A.b(A.a4("Length must be a non-negative integer: "+a,null))
return A.i(new Array(a),b.i("r<0>"))},
n8(a,b){var s=A.i(a,b.i("r<0>"))
s.$flags=1
return s},
pR(a,b){var s=t.bP
return J.mU(s.a(a),s.a(b))},
n9(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
pS(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.n9(r))break;++b}return b},
pT(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.n9(q))break}return b},
ak(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.eg.prototype
return J.fM.prototype}if(typeof a=="string")return J.cQ.prototype
if(a==null)return J.dm.prototype
if(typeof a=="boolean")return J.ef.prototype
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bV.prototype
if(typeof a=="symbol")return J.dq.prototype
if(typeof a=="bigint")return J.dp.prototype
return a}if(a instanceof A.f)return a
return J.l0(a)},
z(a){if(typeof a=="string")return J.cQ.prototype
if(a==null)return a
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bV.prototype
if(typeof a=="symbol")return J.dq.prototype
if(typeof a=="bigint")return J.dp.prototype
return a}if(a instanceof A.f)return a
return J.l0(a)},
aD(a){if(a==null)return a
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bV.prototype
if(typeof a=="symbol")return J.dq.prototype
if(typeof a=="bigint")return J.dp.prototype
return a}if(a instanceof A.f)return a
return J.l0(a)},
tT(a){if(typeof a=="number")return J.dn.prototype
if(typeof a=="string")return J.cQ.prototype
if(a==null)return a
if(!(a instanceof A.f))return J.dx.prototype
return a},
dV(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.bV.prototype
if(typeof a=="symbol")return J.dq.prototype
if(typeof a=="bigint")return J.dp.prototype
return a}if(a instanceof A.f)return a
return J.l0(a)},
p(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.ak(a).C(a,b)},
I(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.u_(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.z(a).h(a,b)},
pm(a,b,c){return J.aD(a).j(a,b,c)},
lC(a,b){return J.aD(a).n(a,b)},
pn(a,b){return J.aD(a).an(a,b)},
po(a,b){return J.aD(a).b6(a,b)},
pp(a,b,c){return J.dV(a).hx(a,b,c)},
pq(a,b,c){return J.dV(a).hy(a,b,c)},
pr(a){return J.dV(a).hz(a)},
mS(a){return J.dV(a).hA(a)},
mT(a,b,c){return J.dV(a).cH(a,b,c)},
ps(a,b,c){return J.dV(a).hB(a,b,c)},
fz(a,b){return J.aD(a).cI(a,b)},
mU(a,b){return J.tT(a).aB(a,b)},
pt(a,b){return J.z(a).ae(a,b)},
hQ(a,b){return J.aD(a).ah(a,b)},
dY(a,b,c,d){return J.aD(a).ar(a,b,c,d)},
pu(a){return J.dV(a).gaR(a)},
lD(a){return J.aD(a).ga0(a)},
a7(a){return J.ak(a).ga1(a)},
bz(a){return J.z(a).gU(a)},
pv(a){return J.z(a).gai(a)},
be(a){return J.aD(a).gK(a)},
mV(a){return J.aD(a).ga8(a)},
a3(a){return J.z(a).gm(a)},
pw(a){return J.ak(a).gaj(a)},
lE(a){return J.aD(a).gap(a)},
px(a,b,c){return J.aD(a).c9(a,b,c)},
py(a,b){return J.aD(a).bM(a,b)},
pz(a,b){return J.z(a).sm(a,b)},
lF(a,b,c,d,e){return J.aD(a).T(a,b,c,d,e)},
lG(a,b){return J.aD(a).aX(a,b)},
bA(a){return J.ak(a).E(a)},
fK:function fK(){},
ef:function ef(){},
dm:function dm(){},
eh:function eh(){},
cl:function cl(){},
fX:function fX(){},
dx:function dx(){},
bV:function bV(){},
dp:function dp(){},
dq:function dq(){},
r:function r(a){this.$ti=a},
fL:function fL(){},
i3:function i3(a){this.$ti=a},
cN:function cN(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
dn:function dn(){},
eg:function eg(){},
fM:function fM(){},
cQ:function cQ(){}},A={lP:function lP(){},
e_(a,b,c){if(t.W.b(a))return new A.f1(a,b.i("@<0>").V(c).i("f1<1,2>"))
return new A.cO(a,b.i("@<0>").V(c).i("cO<1,2>"))},
nb(a){return new A.bD("Field '"+a+"' has been assigned during initialization.")},
pX(a){return new A.bD("Field '"+a+"' has not been initialized.")},
x(a){return new A.bD("Local '"+a+"' has not been initialized.")},
pW(a){return new A.bD("Field '"+a+"' has already been initialized.")},
fQ(a){return new A.bD("Local '"+a+"' has already been initialized.")},
al(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
eL(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
mw(a,b,c){return a},
mA(a){var s,r
for(s=$.b5.length,r=0;r<s;++r)if(a===$.b5[r])return!0
return!1},
eK(a,b,c,d){A.aO(b,"start")
if(c!=null){A.aO(c,"end")
if(b>c)A.k(A.aa(b,0,c,"start",null))}return new A.cW(a,b,c,d.i("cW<0>"))},
qa(a,b,c,d){if(t.W.b(a))return new A.e4(a,b,c.i("@<0>").V(d).i("e4<1,2>"))
return new A.cT(a,b,c.i("@<0>").V(d).i("cT<1,2>"))},
nv(a,b,c){var s="count"
if(t.W.b(a)){A.hS(b,s,t.S)
A.aO(b,s)
return new A.dk(a,b,c.i("dk<0>"))}A.hS(b,s,t.S)
A.aO(b,s)
return new A.c2(a,b,c.i("c2<0>"))},
ah(){return new A.c3("No element")},
ee(){return new A.c3("Too many elements")},
n6(){return new A.c3("Too few elements")},
h5(a,b,c,d,e){if(c-b<=32)A.qB(a,b,c,d,e)
else A.qA(a,b,c,d,e)},
qB(a,b,c,d,e){var s,r,q,p,o,n
for(s=b+1,r=J.z(a);s<=c;++s){q=r.h(a,s)
p=s
for(;;){if(p>b){o=d.$2(r.h(a,p-1),q)
if(typeof o!=="number")return o.ao()
o=o>0}else o=!1
if(!o)break
n=p-1
r.j(a,p,r.h(a,n))
p=n}r.j(a,p,q)}},
qA(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j=B.b.S(a5-a4+1,6),i=a4+j,h=a5-j,g=B.b.S(a4+a5,2),f=g-j,e=g+j,d=J.z(a3),c=d.h(a3,i),b=d.h(a3,f),a=d.h(a3,g),a0=d.h(a3,e),a1=d.h(a3,h),a2=a6.$2(c,b)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=b
b=c
c=s}a2=a6.$2(a0,a1)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a1
a1=a0
a0=s}a2=a6.$2(c,a)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a
a=c
c=s}a2=a6.$2(b,a)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a
a=b
b=s}a2=a6.$2(c,a0)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a0
a0=c
c=s}a2=a6.$2(a,a0)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a0
a0=a
a=s}a2=a6.$2(b,a1)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a1
a1=b
b=s}a2=a6.$2(b,a)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a
a=b
b=s}a2=a6.$2(a0,a1)
if(typeof a2!=="number")return a2.ao()
if(a2>0){s=a1
a1=a0
a0=s}d.j(a3,i,c)
d.j(a3,g,a)
d.j(a3,h,a1)
d.j(a3,f,d.h(a3,a4))
d.j(a3,e,d.h(a3,a5))
r=a4+1
q=a5-1
p=J.p(a6.$2(b,a0),0)
if(p)for(o=r;o<=q;++o){n=d.h(a3,o)
m=a6.$2(n,b)
if(m===0)continue
if(m<0){if(o!==r){d.j(a3,o,d.h(a3,r))
d.j(a3,r,n)}++r}else for(;;){m=a6.$2(d.h(a3,q),b)
if(m>0){--q
continue}else{l=q-1
if(m<0){d.j(a3,o,d.h(a3,r))
k=r+1
d.j(a3,r,d.h(a3,q))
d.j(a3,q,n)
q=l
r=k
break}else{d.j(a3,o,d.h(a3,q))
d.j(a3,q,n)
q=l
break}}}}else for(o=r;o<=q;++o){n=d.h(a3,o)
if(a6.$2(n,b)<0){if(o!==r){d.j(a3,o,d.h(a3,r))
d.j(a3,r,n)}++r}else if(a6.$2(n,a0)>0)for(;;)if(a6.$2(d.h(a3,q),a0)>0){--q
if(q<o)break
continue}else{l=q-1
if(a6.$2(d.h(a3,q),b)<0){d.j(a3,o,d.h(a3,r))
k=r+1
d.j(a3,r,d.h(a3,q))
d.j(a3,q,n)
r=k}else{d.j(a3,o,d.h(a3,q))
d.j(a3,q,n)}q=l
break}}a2=r-1
d.j(a3,a4,d.h(a3,a2))
d.j(a3,a2,b)
a2=q+1
d.j(a3,a5,d.h(a3,a2))
d.j(a3,a2,a0)
A.h5(a3,a4,r-2,a6,a7)
A.h5(a3,q+2,a5,a6,a7)
if(p)return
if(r<i&&q>h){while(J.p(a6.$2(d.h(a3,r),b),0))++r
while(J.p(a6.$2(d.h(a3,q),a0),0))--q
for(o=r;o<=q;++o){n=d.h(a3,o)
if(a6.$2(n,b)===0){if(o!==r){d.j(a3,o,d.h(a3,r))
d.j(a3,r,n)}++r}else if(a6.$2(n,a0)===0)for(;;)if(a6.$2(d.h(a3,q),a0)===0){--q
if(q<o)break
continue}else{l=q-1
if(a6.$2(d.h(a3,q),b)<0){d.j(a3,o,d.h(a3,r))
k=r+1
d.j(a3,r,d.h(a3,q))
d.j(a3,q,n)
r=k}else{d.j(a3,o,d.h(a3,q))
d.j(a3,q,n)}q=l
break}}A.h5(a3,r,q,a6,a7)}else A.h5(a3,r,q,a6,a7)},
j1:function j1(a){this.a=0
this.b=a},
cw:function cw(){},
e0:function e0(a,b){this.a=a
this.$ti=b},
cO:function cO(a,b){this.a=a
this.$ti=b},
f1:function f1(a,b){this.a=a
this.$ti=b},
eX:function eX(){},
bP:function bP(a,b){this.a=a
this.$ti=b},
bQ:function bQ(a,b){this.a=a
this.$ti=b},
hX:function hX(a,b){this.a=a
this.b=b},
hW:function hW(a){this.a=a},
hY:function hY(a,b){this.a=a
this.b=b},
bD:function bD(a){this.a=a},
lb:function lb(){},
iE:function iE(){},
A:function A(){},
ap:function ap(){},
cW:function cW(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
bW:function bW(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
cT:function cT(a,b,c){this.a=a
this.b=b
this.$ti=c},
e4:function e4(a,b,c){this.a=a
this.b=b
this.$ti=c},
ek:function ek(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
aw:function aw(a,b,c){this.a=a
this.b=b
this.$ti=c},
eQ:function eQ(a,b,c){this.a=a
this.b=b
this.$ti=c},
eR:function eR(a,b,c){this.a=a
this.b=b
this.$ti=c},
c2:function c2(a,b,c){this.a=a
this.b=b
this.$ti=c},
dk:function dk(a,b,c){this.a=a
this.b=b
this.$ti=c},
eG:function eG(a,b,c){this.a=a
this.b=b
this.$ti=c},
e5:function e5(a){this.$ti=a},
e6:function e6(a){this.$ti=a},
eS:function eS(a,b){this.a=a
this.$ti=b},
eT:function eT(a,b){this.a=a
this.$ti=b},
a1:function a1(){},
fw:function fw(){},
fF(){throw A.b(A.c6("Cannot modify unmodifiable Map"))},
pJ(){throw A.b(A.c6("Cannot modify constant Set"))},
oW(a){var s=A.oV(a)
if(s!=null)return s
return"minified:"+a},
u_(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.dX.b(a)},
G(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.bA(a)
return s},
ez(a){var s,r=$.nl
if(r==null)r=$.nl=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
qm(a){var s,r=$.nm
if(r==null)r=$.nm=new WeakMap()
s=r.get(a)
if(s==null){if(typeof a!="object"&&typeof a!="function")return 0
s=Math.random()*0x3fffffff|0
r.set(a,s)}return s},
lZ(a,b){var s,r,q,p,o,n=null,m=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(m==null)return n
if(3>=m.length)return A.a(m,3)
s=m[3]
if(b==null){if(s!=null)return parseInt(a,10)
if(m[2]!=null)return parseInt(a,16)
return n}if(b<2||b>36)throw A.b(A.aa(b,2,36,"radix",n))
if(b===10&&s!=null)return parseInt(a,10)
if(b<10||s==null){r=b<=10?47+b:86+b
q=m[1]
for(p=q.length,o=0;o<p;++o)if((q.charCodeAt(o)|32)>r)return n}return parseInt(a,b)},
it(a){var s,r
if(!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(a))return null
s=parseFloat(a)
if(isNaN(s)){r=B.m.ez(a)
if(r==="NaN"||r==="+NaN"||r==="-NaN")return s
return null}return s},
fY(a){var s,r,q,p
if(a instanceof A.f)return A.aL(A.av(a),null)
s=J.ak(a)
if(s===B.aO||s===B.aR||t.cx.b(a)){r=B.a0(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.aL(A.av(a),null)},
nn(a){var s,r,q
if(a==null||typeof a=="number"||A.bc(a))return J.bA(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.cj)return a.E(0)
if(a instanceof A.N)return a.hg(!0)
s=$.pk()
for(r=0;r<1;++r){q=s[r].lL(a)
if(q!=null)return q}return"Instance of '"+A.fY(a)+"'"},
qj(){return Date.now()},
ql(){var s,r
if($.iu!==0)return
$.iu=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.iu=1e6
$.m_=new A.is(r)},
qn(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
eA(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.b.J(s,10)|55296)>>>0,s&1023|56320)}throw A.b(A.aa(a,0,1114111,null,null))},
qk(a){var s=a.$thrownJsError
if(s==null)return null
return A.de(s)},
qo(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.ae(a,s)
a.$thrownJsError=s
s.stack=""}},
R(a){throw A.b(A.hK(a))},
a(a,b){if(a==null)J.a3(a)
throw A.b(A.hL(a,b))},
hL(a,b){var s,r="index"
if(!A.n(b))return new A.bf(!0,b,r,null)
s=A.j(J.a3(a))
if(b<0||b>=s)return A.i2(b,s,a,r)
return A.m0(b,r)},
tM(a,b,c){if(a<0||a>c)return A.aa(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.aa(b,a,c,"end",null)
return new A.bf(!0,b,"end",null)},
hK(a){return new A.bf(!0,a,null,null)},
kW(a){return a},
b(a){return A.ae(a,new Error())},
ae(a,b){var s
if(a==null)a=new A.c4()
b.dartException=a
s=A.ui
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
ui(){return J.bA(this.dartException)},
k(a,b){throw A.ae(a,b==null?new Error():b)},
c(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.k(A.rI(a,b,c),s)},
rI(a,b,c){var s,r,q,p,o,n,m,l,k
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
return new A.eP("'"+s+"': Cannot "+o+" "+l+k+n)},
a6(a){throw A.b(A.aN(a))},
c5(a){var s,r,q,p,o,n
a=A.oT(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.i([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.iR(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
iS(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
nI(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
lQ(a,b){var s=b==null,r=s?null:b.method
return new A.fO(a,r,s?null:b.receiver)},
aG(a){var s
if(a==null)return new A.io(a)
if(a instanceof A.e7){s=a.a
return A.cK(a,s==null?A.cg(s):s)}if(typeof a!=="object")return a
if("dartException" in a)return A.cK(a,a.dartException)
return A.ty(a)},
cK(a,b){if(t.fz.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
ty(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.b.J(r,16)&8191)===10)switch(q){case 438:return A.cK(a,A.lQ(A.G(s)+" (Error "+q+")",null))
case 445:case 5007:A.G(s)
return A.cK(a,new A.ex())}}if(a instanceof TypeError){p=$.p3()
o=$.p4()
n=$.p5()
m=$.p6()
l=$.p9()
k=$.pa()
j=$.p8()
$.p7()
i=$.pc()
h=$.pb()
g=p.b0(s)
if(g!=null)return A.cK(a,A.lQ(A.H(s),g))
else{g=o.b0(s)
if(g!=null){g.method="call"
return A.cK(a,A.lQ(A.H(s),g))}else if(n.b0(s)!=null||m.b0(s)!=null||l.b0(s)!=null||k.b0(s)!=null||j.b0(s)!=null||m.b0(s)!=null||i.b0(s)!=null||h.b0(s)!=null){A.H(s)
return A.cK(a,new A.ex())}}return A.cK(a,new A.hc(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.eI()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.cK(a,new A.bf(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.eI()
return a},
de(a){var s
if(a instanceof A.e7)return a.b
if(a==null)return new A.fm(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.fm(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
cJ(a){if(a==null)return J.a7(a)
if(typeof a=="object")return A.ez(a)
return J.a7(a)},
tR(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.j(0,a[s],a[r])}return b},
tS(a,b){var s,r=a.length
for(s=0;s<r;++s)b.n(0,a[s])
return b},
rZ(a,b,c,d,e,f){t.Y.a(a)
switch(A.j(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.b(new A.jp("Unsupported number of arguments for wrapped closure"))},
dU(a,b){var s=a.$identity
if(!!s)return s
s=A.tJ(a,b)
a.$identity=s
return s},
tJ(a,b){var s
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
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.rZ)},
pI(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.h6().constructor.prototype):Object.create(new A.dj(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.n1(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.pE(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.n1(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
pE(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.b("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.pC)}throw A.b("Error in functionType of tearoff")},
pF(a,b,c,d){var s=A.n0
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
n1(a,b,c,d){if(c)return A.pH(a,b,d)
return A.pF(b.length,d,a,b)},
pG(a,b,c,d){var s=A.n0,r=A.pD
switch(b?-1:a){case 0:throw A.b(new A.h4("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
pH(a,b,c){var s,r
if($.mZ==null)$.mZ=A.mY("interceptor")
if($.n_==null)$.n_=A.mY("receiver")
s=b.length
r=A.pG(s,c,a,b)
return r},
mx(a){return A.pI(a)},
pC(a,b){return A.fv(v.typeUniverse,A.av(a.a),b)},
n0(a){return a.a},
pD(a){return a.b},
mY(a){var s,r,q,p=new A.dj("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.b(A.a4("Field name "+a+" not found.",null))},
l_(a){return v.getIsolateTag(a)},
B(){throw A.b(new A.hF(null))},
vg(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
u0(a){var s,r,q,p,o,n=A.H($.oN.$1(a)),m=$.kY[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.l6[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.dN($.oD.$2(a,n))
if(q!=null){m=$.kY[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.l6[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.la(s)
$.kY[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.l6[n]=s
return s}if(p==="-"){o=A.la(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.oQ(a,s)
if(p==="*")throw A.b(A.nJ(n))
if(v.leafTags[n]===true){o=A.la(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.oQ(a,s)},
oQ(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.mB(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
la(a){return J.mB(a,!1,null,!!a.$iaY)},
u2(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.la(s)
else return J.mB(s,c,null,null)},
tW(){if(!0===$.mz)return
$.mz=!0
A.tX()},
tX(){var s,r,q,p,o,n,m,l
$.kY=Object.create(null)
$.l6=Object.create(null)
A.tV()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.oS.$1(o)
if(n!=null){m=A.u2(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
tV(){var s,r,q,p,o,n,m=B.au()
m=A.dT(B.av,A.dT(B.aw,A.dT(B.a1,A.dT(B.a1,A.dT(B.ax,A.dT(B.ay,A.dT(B.az(B.a0),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.oN=new A.l2(p)
$.oD=new A.l3(o)
$.oS=new A.l4(n)},
dT(a,b){return a(b)||b},
rg(a,b){var s,r
for(s=0;s<a.length;++s){r=a[s]
if(!(s<b.length))return A.a(b,s)
if(!J.p(r,b[s]))return!1}return!0},
tK(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
na(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.b(A.u("Illegal RegExp pattern ("+String(o)+")",a,null))},
ud(a,b,c){var s=a.indexOf(b,c)
return s>=0},
tO(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
oT(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
oU(a,b,c){var s=A.ue(a,b,c)
return s},
ue(a,b,c){var s,r,q
if(b===""){if(a==="")return c
s=a.length
for(r=c,q=0;q<s;++q)r=r+a[q]+c
return r.charCodeAt(0)==0?r:r}if(a.indexOf(b,0)<0)return a
if(a.length<500||c.indexOf("$",0)>=0)return a.split(b).join(c)
return a.replace(new RegExp(A.oT(b),"g"),A.tO(c))},
f8:function f8(a){this.a=a},
f9:function f9(a){this.a=a},
fa:function fa(a){this.a=a},
fb:function fb(a){this.a=a},
w:function w(a,b){this.a=a
this.b=b},
cB:function cB(a){this.a=a},
dD:function dD(a,b){this.a=a
this.b=b},
fc:function fc(a,b){this.a=a
this.b=b},
aQ:function aQ(a,b,c){this.a=a
this.b=b
this.c=c},
fd:function fd(a,b,c){this.a=a
this.b=b
this.c=c},
dE:function dE(a,b,c){this.a=a
this.b=b
this.c=c},
fe:function fe(a,b,c){this.a=a
this.b=b
this.c=c},
cC:function cC(a,b,c){this.a=a
this.b=b
this.c=c},
dF:function dF(a,b,c){this.a=a
this.b=b
this.c=c},
bv:function bv(a){this.a=a},
dG:function dG(a){this.a=a},
d6:function d6(a){this.a=a},
ff:function ff(a){this.a=a},
fg:function fg(a){this.a=a},
dH:function dH(a){this.a=a},
dI:function dI(a){this.a=a},
dJ:function dJ(a){this.a=a},
fh:function fh(a){this.a=a},
cb:function cb(a){this.a=a},
fi:function fi(a){this.a=a},
fj:function fj(a){this.a=a},
cD:function cD(a){this.a=a},
cE:function cE(a){this.a=a},
e1:function e1(){},
bS:function bS(a,b,c){this.a=a
this.b=b
this.$ti=c},
f2:function f2(a,b){this.a=a
this.$ti=b},
d2:function d2(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
e2:function e2(){},
Q:function Q(a,b,c){this.a=a
this.b=b
this.$ti=c},
is:function is(a){this.a=a},
eF:function eF(){},
iR:function iR(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
ex:function ex(){},
fO:function fO(a,b,c){this.a=a
this.b=b
this.c=c},
hc:function hc(a){this.a=a},
io:function io(a){this.a=a},
e7:function e7(a,b){this.a=a
this.b=b},
fm:function fm(a){this.a=a
this.b=null},
cj:function cj(){},
fB:function fB(){},
fC:function fC(){},
h9:function h9(){},
h6:function h6(){},
dj:function dj(a,b){this.a=a
this.b=b},
h4:function h4(a){this.a=a},
hF:function hF(a){this.a=a},
bh:function bh(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
i4:function i4(a){this.a=a},
i8:function i8(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
ai:function ai(a,b){this.a=a
this.$ti=b},
ej:function ej(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
bi:function bi(a,b){this.a=a
this.$ti=b},
a9:function a9(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
aZ:function aZ(a,b){this.a=a
this.$ti=b},
ei:function ei(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
Z:function Z(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
l2:function l2(a){this.a=a},
l3:function l3(a){this.a=a},
l4:function l4(a){this.a=a},
N:function N(){},
cA:function cA(){},
dC:function dC(){},
bu:function bu(){},
ad:function ad(){},
fN:function fN(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
f3:function f3(a){this.b=a},
he:function he(a,b,c){this.a=a
this.b=b
this.c=c},
dy:function dy(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
ug(a){throw A.ae(A.nb(a),new Error())},
F(){throw A.ae(A.pX(""),new Error())},
uh(){throw A.ae(A.pW(""),new Error())},
aW(){throw A.ae(A.nb(""),new Error())},
bH(){var s=new A.j2()
return s.b=s},
j2:function j2(){this.b=null},
bK(a,b,c){},
aR(a){return a},
qb(a,b,c){A.bK(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
lV(a){return new Float32Array(a)},
en(a){return new Float32Array(A.aR(a))},
ii(a,b,c){A.bK(a,b,c)
if(c==null)c=B.b.S(a.byteLength-b,4)
return new Float32Array(a,b,c)},
lW(a){return new Float64Array(a)},
qe(a,b,c){A.bK(a,b,c)
c=B.b.S(a.byteLength-b,8)
return new Float64Array(a,b,c)},
ij(a){return new Int32Array(a)},
eq(a,b,c){A.bK(a,b,c)
if(c==null)c=B.b.S(a.byteLength-b,4)
return new Int32Array(a,b,c)},
ev(a){return new Uint32Array(a)},
lX(a,b,c){A.bK(a,b,c)
if(c==null)c=B.b.S(a.byteLength-b,4)
return new Uint32Array(a,b,c)},
il(a){return new Uint8Array(a)},
lY(a,b,c){A.bK(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
ch(a,b,c){if(a>>>0!==a||a>=c)throw A.b(A.hL(b,a))},
cG(a,b,c){var s
if(!(a>>>0!==a))if(b==null)s=a>c
else s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.b(A.tM(a,b,c))
if(b==null)return c
return b},
co:function co(){},
ds:function ds(){},
es:function es(){},
km:function km(a){this.a=a},
el:function el(){},
ax:function ax(){},
cp:function cp(){},
b_:function b_(){},
du:function du(){},
eo:function eo(){},
fU:function fU(){},
ep:function ep(){},
er:function er(){},
et:function et(){},
eu:function eu(){},
ew:function ew(){},
c_:function c_(){},
f4:function f4(){},
f5:function f5(){},
f6:function f6(){},
f7:function f7(){},
m2(a,b){var s=b.c
return s==null?b.c=A.ft(a,"aH",[b.x]):s},
nu(a){var s=a.w
if(s===6||s===7)return A.nu(a.x)
return s===11||s===12},
qy(a){return a.as},
aF(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
aM(a){return A.kl(v.typeUniverse,a,!1)},
dc(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.dc(a1,s,a3,a4)
if(r===s)return a2
return A.o1(a1,r,!0)
case 7:s=a2.x
r=A.dc(a1,s,a3,a4)
if(r===s)return a2
return A.o0(a1,r,!0)
case 8:q=a2.y
p=A.dR(a1,q,a3,a4)
if(p===q)return a2
return A.ft(a1,a2.x,p)
case 9:o=a2.x
n=A.dc(a1,o,a3,a4)
m=a2.y
l=A.dR(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.me(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.dR(a1,j,a3,a4)
if(i===j)return a2
return A.o2(a1,k,i)
case 11:h=a2.x
g=A.dc(a1,h,a3,a4)
f=a2.y
e=A.tt(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.o_(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.dR(a1,d,a3,a4)
o=a2.x
n=A.dc(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.mf(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.b(A.fA("Attempted to substitute unexpected RTI kind "+a0))}},
dR(a,b,c,d){var s,r,q,p,o=b.length,n=A.kq(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.dc(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
tu(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.kq(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.dc(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
tt(a,b,c,d){var s,r=b.a,q=A.dR(a,r,c,d),p=b.b,o=A.dR(a,p,c,d),n=b.c,m=A.tu(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.hq()
s.a=q
s.b=o
s.c=m
return s},
i(a,b){a[v.arrayRti]=b
return a},
oH(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.tU(s)
return a.$S()}return null},
tZ(a,b){var s
if(A.nu(b))if(a instanceof A.cj){s=A.oH(a)
if(s!=null)return s}return A.av(a)},
av(a){if(a instanceof A.f)return A.m(a)
if(Array.isArray(a))return A.a5(a)
return A.mh(J.ak(a))},
a5(a){var s=a[v.arrayRti],r=t.I
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
m(a){var s=a.$ti
return s!=null?s:A.mh(a)},
mh(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.rW(a,s)},
rW(a,b){var s=a instanceof A.cj?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.rr(v.typeUniverse,s.name)
b.$ccache=r
return r},
tU(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.kl(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
l1(a){return A.dd(A.m(a))},
mt(a){var s
if(a instanceof A.N)return A.tP(a.$r,a.bU())
s=a instanceof A.cj?A.oH(a):null
if(s!=null)return s
if(t.aJ.b(a))return J.pw(a).a
if(Array.isArray(a))return A.a5(a)
return A.av(a)},
dd(a){var s=a.r
return s==null?a.r=new A.kk(a):s},
tP(a,b){var s,r,q=b,p=q.length
if(p===0)return t.aK
if(0>=p)return A.a(q,0)
s=A.fv(v.typeUniverse,A.mt(q[0]),"@<0>")
for(r=1;r<p;++r){if(!(r<q.length))return A.a(q,r)
s=A.o4(v.typeUniverse,s,A.mt(q[r]))}return A.fv(v.typeUniverse,s,a)},
bx(a){return A.dd(A.kl(v.typeUniverse,a,!1))},
rV(a){var s=this
s.b=A.tr(s)
return s.b(a)},
tr(a){var s,r,q,p,o
if(a===t.K)return A.t4
if(A.df(a))return A.t9
s=a.w
if(s===6)return A.rS
if(s===1)return A.op
if(s===7)return A.t_
r=A.tq(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.df)){a.f="$i"+q
if(q==="v")return A.t2
if(a===t.m)return A.t1
return A.t8}}else if(s===10){p=A.tK(a.x,a.y)
o=p==null?A.op:p
return o==null?A.cg(o):o}return A.rQ},
tq(a){if(a.w===8){if(a===t.S)return A.n
if(a===t.i||a===t.q)return A.t3
if(a===t.N)return A.t7
if(a===t.y)return A.bc}return null},
rU(a){var s=this,r=A.rP
if(A.df(s))r=A.rA
else if(s===t.K)r=A.cg
else if(A.dW(s)){r=A.rR
if(s===t.aV)r=A.ry
else if(s===t.bl)r=A.dN
else if(s===t.fU)r=A.rw
else if(s===t.jh)r=A.ob
else if(s===t.jX)r=A.rx
else if(s===t.mU)r=A.rz}else if(s===t.S)r=A.j
else if(s===t.N)r=A.H
else if(s===t.y)r=A.aC
else if(s===t.q)r=A.dM
else if(s===t.i)r=A.S
else if(s===t.m)r=A.J
s.a=r
return s.a(a)},
rQ(a){var s=this
if(a==null)return A.dW(s)
return A.oO(v.typeUniverse,A.tZ(a,s),s)},
rS(a){if(a==null)return!0
return this.x.b(a)},
t8(a){var s,r=this
if(a==null)return A.dW(r)
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.ak(a)[s]},
t2(a){var s,r=this
if(a==null)return A.dW(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.ak(a)[s]},
t1(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.f)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
oo(a){if(typeof a=="object"){if(a instanceof A.f)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
rP(a){var s=this
if(a==null){if(A.dW(s))return a}else if(s.b(a))return a
throw A.ae(A.og(a,s),new Error())},
rR(a){var s=this
if(a==null||s.b(a))return a
throw A.ae(A.og(a,s),new Error())},
og(a,b){return new A.dL("TypeError: "+A.nN(a,A.aL(b,null)))},
oG(a,b,c,d){if(A.oO(v.typeUniverse,a,b))return a
throw A.ae(A.rj("The type argument '"+A.aL(a,null)+"' is not a subtype of the type variable bound '"+A.aL(b,null)+"' of type variable '"+c+"' in '"+d+"'."),new Error())},
nN(a,b){return A.hZ(a)+": type '"+A.aL(A.mt(a),null)+"' is not a subtype of type '"+b+"'"},
rj(a){return new A.dL("TypeError: "+a)},
bb(a,b){return new A.dL("TypeError: "+A.nN(a,b))},
t_(a){var s=this
return s.x.b(a)||A.m2(v.typeUniverse,s).b(a)},
t4(a){return a!=null},
cg(a){if(a!=null)return a
throw A.ae(A.bb(a,"Object"),new Error())},
t9(a){return!0},
rA(a){return a},
op(a){return!1},
bc(a){return!0===a||!1===a},
aC(a){if(!0===a)return!0
if(!1===a)return!1
throw A.ae(A.bb(a,"bool"),new Error())},
rw(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.ae(A.bb(a,"bool?"),new Error())},
S(a){if(typeof a=="number")return a
throw A.ae(A.bb(a,"double"),new Error())},
rx(a){if(typeof a=="number")return a
if(a==null)return a
throw A.ae(A.bb(a,"double?"),new Error())},
n(a){return typeof a=="number"&&Math.floor(a)===a},
j(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.ae(A.bb(a,"int"),new Error())},
ry(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.ae(A.bb(a,"int?"),new Error())},
t3(a){return typeof a=="number"},
dM(a){if(typeof a=="number")return a
throw A.ae(A.bb(a,"num"),new Error())},
ob(a){if(typeof a=="number")return a
if(a==null)return a
throw A.ae(A.bb(a,"num?"),new Error())},
t7(a){return typeof a=="string"},
H(a){if(typeof a=="string")return a
throw A.ae(A.bb(a,"String"),new Error())},
dN(a){if(typeof a=="string")return a
if(a==null)return a
throw A.ae(A.bb(a,"String?"),new Error())},
J(a){if(A.oo(a))return a
throw A.ae(A.bb(a,"JSObject"),new Error())},
rz(a){if(a==null)return a
if(A.oo(a))return a
throw A.ae(A.bb(a,"JSObject?"),new Error())},
oA(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.aL(a[q],b)
return s},
tl(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.oA(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.aL(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
ol(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.i([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.a.n(a4,"T"+(r+q))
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
if(l===8){p=A.tx(a.x)
o=a.y
return o.length>0?p+("<"+A.oA(o,b)+">"):p}if(l===10)return A.tl(a,b)
if(l===11)return A.ol(a,b,null)
if(l===12)return A.ol(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
tx(a){var s=A.oV(a)
if(s!=null)return s
return"minified:"+a},
rs(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
rr(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.kl(a,b,!1)
else if(typeof m=="number"){s=m
r=A.fu(a,5,"#")
q=A.kq(s)
for(p=0;p<s;++p)q[p]=r
o=A.ft(a,b,q)
n[b]=o
return o}else return m},
rq(a,b){return A.o6(a.tR,b)},
rp(a,b){return A.o6(a.eT,b)},
kl(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.o3(a,null,b,!1)
r.set(b,s)
return s},
fv(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.o3(a,b,c,!0)
q.set(c,r)
return r},
o4(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.me(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
o3(a,b,c,d){return A.rd(A.r7(a,b,c,d))},
cF(a,b){b.a=A.rU
b.b=A.rV
return b},
fu(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.bn(null,null)
s.w=b
s.as=c
r=A.cF(a,s)
a.eC.set(c,r)
return r},
o1(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.rn(a,b,r,c)
a.eC.set(r,s)
return s},
rn(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.df(b))if(!(b===t.c||b===t.T))if(s!==6)r=s===7&&A.dW(b.x)
if(r)return b
else if(s===1)return t.c}q=new A.bn(null,null)
q.w=6
q.x=b
q.as=c
return A.cF(a,q)},
o0(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.rl(a,b,r,c)
a.eC.set(r,s)
return s},
rl(a,b,c,d){var s,r
if(d){s=b.w
if(A.df(b)||b===t.K)return b
else if(s===1)return A.ft(a,"aH",[b])
else if(b===t.c||b===t.T)return t.gK}r=new A.bn(null,null)
r.w=7
r.x=b
r.as=c
return A.cF(a,r)},
ro(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.bn(null,null)
s.w=13
s.x=b
s.as=q
r=A.cF(a,s)
a.eC.set(q,r)
return r},
fs(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
rk(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
ft(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.fs(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.bn(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.cF(a,r)
a.eC.set(p,q)
return q},
me(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.fs(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.bn(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.cF(a,o)
a.eC.set(q,n)
return n},
o2(a,b,c){var s,r,q="+"+(b+"("+A.fs(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.bn(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.cF(a,s)
a.eC.set(q,r)
return r},
o_(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.fs(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.fs(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.rk(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.bn(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.cF(a,p)
a.eC.set(r,o)
return o},
mf(a,b,c,d){var s,r=b.as+("<"+A.fs(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.rm(a,b,c,r,d)
a.eC.set(r,s)
return s},
rm(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.kq(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.dc(a,b,r,0)
m=A.dR(a,c,r,0)
return A.mf(a,n,m,c!==m)}}l=new A.bn(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.cF(a,l)},
r7(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
rd(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.r9(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.nS(a,r,l,k,!1)
else if(q===46)r=A.nS(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.d3(a.u,a.e,k.pop()))
break
case 94:k.push(A.ro(a.u,k.pop()))
break
case 35:k.push(A.fu(a.u,5,"#"))
break
case 64:k.push(A.fu(a.u,2,"@"))
break
case 126:k.push(A.fu(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.rb(a,k)
break
case 38:A.ra(a,k)
break
case 63:p=a.u
k.push(A.o1(p,A.d3(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.o0(p,A.d3(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.r8(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.nT(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.re(a.u,a.e,o)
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
return A.d3(a.u,a.e,m)},
r9(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
nS(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.rs(s,o.x)[p]
if(n==null)A.k('No "'+p+'" in "'+A.qy(o)+'"')
d.push(A.fv(s,o,n))}else d.push(p)
return m},
rb(a,b){var s,r=a.u,q=A.nR(a,b),p=b.pop()
if(typeof p=="string")b.push(A.ft(r,p,q))
else{s=A.d3(r,a.e,p)
switch(s.w){case 11:b.push(A.mf(r,s,q,a.n))
break
default:b.push(A.me(r,s,q))
break}}},
r8(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.nR(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.d3(p,a.e,o)
q=new A.hq()
q.a=s
q.b=n
q.c=m
b.push(A.o_(p,r,q))
return
case-4:b.push(A.o2(p,b.pop(),s))
return
default:throw A.b(A.fA("Unexpected state under `()`: "+A.G(o)))}},
ra(a,b){var s=b.pop()
if(0===s){b.push(A.fu(a.u,1,"0&"))
return}if(1===s){b.push(A.fu(a.u,4,"1&"))
return}throw A.b(A.fA("Unexpected extended operation "+A.G(s)))},
nR(a,b){var s=b.splice(a.p)
A.nT(a.u,a.e,s)
a.p=b.pop()
return s},
d3(a,b,c){if(typeof c=="string")return A.ft(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.rc(a,b,c)}else return c},
nT(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.d3(a,b,c[s])},
re(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.d3(a,b,c[s])},
rc(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.b(A.fA("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.b(A.fA("Bad index "+c+" for "+b.E(0)))},
oO(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.ao(a,b,null,c,null)
r.set(c,s)}return s},
ao(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.df(d))return!0
s=b.w
if(s===4)return!0
if(A.df(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.ao(a,c[b.x],c,d,e))return!0
q=d.w
p=t.c
if(b===p||b===t.T){if(q===7)return A.ao(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.ao(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.ao(a,b.x,c,d,e))return!1
return A.ao(a,A.m2(a,b),c,d,e)}if(s===6)return A.ao(a,p,c,d,e)&&A.ao(a,b.x,c,d,e)
if(q===7){if(A.ao(a,b,c,d.x,e))return!0
return A.ao(a,b,c,A.m2(a,d),e)}if(q===6)return A.ao(a,b,c,p,e)||A.ao(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Y)return!0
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
if(!A.ao(a,j,c,i,e)||!A.ao(a,i,e,j,c))return!1}return A.on(a,b.x,c,d.x,e)}if(q===11){if(b===t.dY)return!0
if(p)return!1
return A.on(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.t0(a,b,c,d,e)}if(o&&q===10)return A.t6(a,b,c,d,e)
return!1},
on(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.ao(a3,a4.x,a5,a6.x,a7))return!1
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
if(!A.ao(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.ao(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.ao(a3,k[h],a7,g,a5))return!1}f=s.c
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
if(!A.ao(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
t0(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.fv(a,b,r[o])
return A.oa(a,p,null,c,d.y,e)}return A.oa(a,b.y,null,c,d.y,e)},
oa(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.ao(a,b[s],d,e[s],f))return!1
return!0},
t6(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.ao(a,r[s],c,q[s],e))return!1
return!0},
dW(a){var s=a.w,r=!0
if(!(a===t.c||a===t.T))if(!A.df(a))if(s!==6)r=s===7&&A.dW(a.x)
return r},
df(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.iD},
o6(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
kq(a){return a>0?new Array(a):v.typeUniverse.sEA},
bn:function bn(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
hq:function hq(){this.c=this.b=this.a=null},
kk:function kk(a){this.a=a},
ho:function ho(){},
dL:function dL(a){this.a=a},
qV(){var s,r,q
if(self.scheduleImmediate!=null)return A.tz()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.dU(new A.iX(s),1)).observe(r,{childList:true})
return new A.iW(s,r,q)}else if(self.setImmediate!=null)return A.tA()
return A.tB()},
qW(a){self.scheduleImmediate(A.dU(new A.iY(t.O.a(a)),0))},
qX(a){self.setImmediate(A.dU(new A.iZ(t.O.a(a)),0))},
qY(a){t.O.a(a)
A.ri(0,a)},
ri(a,b){var s=new A.kh()
s.iE(a,b)
return s},
kD(a){return new A.hf(new A.a0($.a2,a.i("a0<0>")),a.i("hf<0>"))},
kt(a,b){a.$2(0,null)
b.b=!0
return b.a},
d8(a,b){A.rB(a,b)},
ks(a,b){var s,r=b.$ti
r.i("1/").a(a)
s=b.a
if(r.i("aH<1>").b(a))s.eT(a)
else s.f5(a)},
kr(a,b){var s=A.aG(a),r=A.de(a),q=A.om(s,r)
s=new A.b6(s,r)
r=b.b
q=b.a
if(r)q.ci(s)
else q.de(s)},
rB(a,b){var s,r,q=new A.ku(b),p=new A.kv(b)
if(a instanceof A.a0)a.he(q,p,t.z)
else{s=t.z
if(a instanceof A.a0)a.eu(q,p,s)
else{r=new A.a0($.a2,t._)
r.a=8
r.c=a
r.he(q,p,s)}}},
kU(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.a2
return r.dF(r,t.lD.a(new A.kV(s)),t.H,t.S,t.z)},
nX(a,b,c){return 0},
lK(a,b){var s
b.a(a)
s=new A.a0($.a2,b.i("a0<0>"))
s.dd(a)
return s},
om(a,b){var s=$.a2
if(s===B.p)return null
s.jd(s,a,b)
return null},
rX(a,b){if($.a2!==B.p)A.om(a,b)
if(t.fz.b(a)){b=a.gcc()
if(b==null){A.qo(a,B.K)
b=B.K}}else b=B.K
return new A.b6(a,b)},
ma(a,b,c){var s,r,q,p,o,n={},m=n.a=a
for(s=t._;r=m.a,(r&4)!==0;m=a){a=s.a(m.c)
n.a=a}if(m===b){s=A.qC()
b.de(new A.b6(new A.bf(!0,m,null,"Cannot complete a future with itself"),s))
return}q=b.a&1
s=m.a=r|q
if((s&24)===0){p=t.F.a(b.c)
b.a=b.a&1|4
b.c=m
m.fS(p)
return}if(!c)if(b.c==null)m=(s&16)===0||q!==0
else m=!1
else m=!0
if(m){p=b.bX()
b.cg(n.a)
A.d1(b,p)
return}b.a^=2
o=b.b
o.bY(o,new A.jL(n,b))},
d1(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e={},d=e.a=a
for(s=t.v,r=t.F;;){q={}
p=d.a
o=(p&16)===0
n=!o
if(b==null){if(n&&(p&1)===0){m=s.a(d.c)
d=d.b
d.cs(d,m.a,m.b)}return}q.a=b
l=b.a
for(d=b;l!=null;d=l,l=k){d.a=null
A.d1(e.a,d)
q.a=l
k=l.a}j=e.a.c
q.b=n
q.c=j
if(o){p=d.c
p=(p&1)!==0||(p&15)===8}else p=!0
if(p){i=d.b.b
h=$.a2
if(h!==i)$.a2=i
else h=null
d=d.c
if((d&15)===8)new A.jP(q,e,n).$0()
else if(o){if((d&1)!==0)new A.jO(q,j).$0()}else if((d&2)!==0)new A.jN(e,q).$0()
if(h!=null)$.a2=h
d=q.c
if(d instanceof A.a0){p=q.a.$ti
p=p.i("aH<2>").b(d)||!p.y[1].b(d)}else p=!1
if(p){g=q.a.b
if((d.a&24)!==0){f=r.a(g.c)
g.c=null
b=g.cz(f)
g.a=d.a&30|g.a&1
g.c=d.c
e.a=d
continue}else A.ma(d,g,!0)
return}}g=q.a.b
f=r.a(g.c)
g.c=null
b=g.cz(f)
d=q.b
p=q.c
if(!d){g.$ti.c.a(p)
g.a=8
g.c=p}else{s.a(p)
g.a=g.a&1|16
g.c=p}e.a=g
d=g}},
tm(a,b){var s=t.U
if(s.b(a))return b.dF(b,s.a(a),t.z,t.K,t.l)
s=t.w
if(s.b(a))return b.cw(b,s.a(a),t.z,t.K)
throw A.b(A.dh(a,"onError",u.c))},
td(){var s,r
for(s=$.dO;s!=null;s=$.dO){$.fy=null
r=s.b
$.dO=r
if(r==null)$.fx=null
s.a.$0()}},
ts(){$.mi=!0
try{A.td()}finally{$.fy=null
$.mi=!1
if($.dO!=null)$.mN().$1(A.oE())}},
oB(a){var s=new A.hg(a),r=$.fx
if(r==null){$.dO=$.fx=s
if(!$.mi)$.mN().$1(A.oE())}else $.fx=r.b=s},
tp(a){var s,r,q,p=$.dO
if(p==null){A.oB(a)
$.fy=$.fx
return}s=new A.hg(a)
r=$.fy
if(r==null){s.b=p
$.dO=$.fy=s}else{q=r.b
s.b=q
$.fy=r.b=s
if(q==null)$.fx=s}},
ua(a){var s=$.a2
if(B.p===s){A.mp(B.p,a)
return}A.mp(s,s.cv(s,a,t.H))
return},
uD(a,b){A.mw(a,"stream",t.K)
return new A.hA(b.i("hA<0>"))},
mq(a){return},
qZ(a,b){if(b==null)b=A.tD()
if(t.b9.b(b))return a.dF(a,t.U.a(b),t.z,t.K,t.l)
if(t.i6.b(b))return a.cw(a,t.w.a(b),t.z,t.K)
throw A.b(A.a4("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
tg(a,b){var s=$.a2
s.cs(s,a,b)},
tf(){},
tn(a,b){A.tp(new A.kI(a,b))},
mp(a,b){if(B.p!==a)b=a.kF(b,t.H)
A.oB(b)},
iX:function iX(a){this.a=a},
iW:function iW(a,b,c){this.a=a
this.b=b
this.c=c},
iY:function iY(a){this.a=a},
iZ:function iZ(a){this.a=a},
kh:function kh(){},
ki:function ki(a,b){this.a=a
this.b=b},
hf:function hf(a,b){this.a=a
this.b=!1
this.$ti=b},
ku:function ku(a){this.a=a},
kv:function kv(a){this.a=a},
kV:function kV(a){this.a=a},
fq:function fq(a,b){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.$ti=b},
dK:function dK(a,b){this.a=a
this.$ti=b},
b6:function b6(a,b){this.a=a
this.b=b},
hk:function hk(){},
eV:function eV(a,b){this.a=a
this.$ti=b},
c8:function c8(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
a0:function a0(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
jI:function jI(a,b){this.a=a
this.b=b},
jM:function jM(a,b){this.a=a
this.b=b},
jL:function jL(a,b){this.a=a
this.b=b},
jK:function jK(a,b){this.a=a
this.b=b},
jJ:function jJ(a,b){this.a=a
this.b=b},
jP:function jP(a,b,c){this.a=a
this.b=b
this.c=c},
jQ:function jQ(a,b){this.a=a
this.b=b},
jR:function jR(a){this.a=a},
jO:function jO(a,b){this.a=a
this.b=b},
jN:function jN(a,b){this.a=a
this.b=b},
hg:function hg(a){this.a=a
this.b=null},
eJ:function eJ(){},
iJ:function iJ(a,b){this.a=a
this.b=b},
iK:function iK(a,b){this.a=a
this.b=b},
fn:function fn(){},
kf:function kf(a){this.a=a},
ke:function ke(a){this.a=a},
hh:function hh(){},
dz:function dz(a,b,c,d,e){var _=this
_.a=null
_.b=0
_.c=null
_.d=a
_.e=b
_.f=c
_.r=d
_.$ti=e},
dA:function dA(a,b){this.a=a
this.$ti=b},
dB:function dB(a,b,c,d,e,f){var _=this
_.w=a
_.a=b
_.c=c
_.d=d
_.e=e
_.r=_.f=null
_.$ti=f},
eW:function eW(){},
j0:function j0(a){this.a=a},
fp:function fp(){},
cx:function cx(){},
cY:function cY(a,b){this.b=a
this.a=null
this.$ti=b},
hl:function hl(){},
bs:function bs(a){var _=this
_.a=0
_.c=_.b=null
_.$ti=a},
k4:function k4(a,b){this.a=a
this.b=b},
hA:function hA(a){this.$ti=a},
iU:function iU(){},
iV:function iV(a,b,c){this.a=a
this.b=b
this.c=c},
kI:function kI(a,b){this.a=a
this.b=b},
pY(a,b){return new A.bh(a.i("@<0>").V(b).i("bh<1,2>"))},
pZ(a,b,c){return b.i("@<0>").V(c).i("lS<1,2>").a(A.tR(a,new A.bh(b.i("@<0>").V(c).i("bh<1,2>"))))},
C(a,b){return new A.bh(a.i("@<0>").V(b).i("bh<1,2>"))},
q_(a){return new A.br(a.i("br<0>"))},
nc(a){return new A.br(a.i("br<0>"))},
q0(a,b){return b.i("lT<0>").a(A.tS(a,new A.br(b.i("br<0>"))))},
mc(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
fR(a,b,c){var s=A.pY(b,c)
s.an(0,a)
return s},
q1(a,b){var s=t.bP
return J.mU(s.a(a),s.a(b))},
lU(a){var s,r
if(A.mA(a))return"{...}"
s=new A.b8("")
try{r={}
B.a.n($.b5,a)
s.a+="{"
r.a=!0
a.b_(0,new A.id(r,s))
s.a+="}"}finally{if(0>=$.b5.length)return A.a($.b5,-1)
$.b5.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
br:function br(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
b4:function b4(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
hv:function hv(a){this.a=a
this.c=this.b=null},
ca:function ca(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
D:function D(){},
K:function K(){},
ib:function ib(a){this.a=a},
ic:function ic(a){this.a=a},
id:function id(a,b){this.a=a
this.b=b},
c1:function c1(){},
fk:function fk(){},
th(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.aG(r)
q=A.u(String(s),null,null)
throw A.b(q)}q=A.kw(p)
return q},
kw(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.ht(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.kw(a[s])
return a},
ru(a,b,c){var s,r,q,p,o,n=c-b
if(n<=4096)s=$.pj()
else s=new Uint8Array(n)
for(r=a.length,q=0;q<n;++q){p=b+q
if(!(p<r))return A.a(a,p)
o=a[p]
if((o&255)!==o)o=255
s[q]=o}return s},
rt(a,b,c,d){var s=a?$.pi():$.ph()
if(s==null)return null
if(0===c&&d===b.length)return A.o5(s,b)
return A.o5(s,b.subarray(c,d))},
o5(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
rv(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
ht:function ht(a,b){this.a=a
this.b=b
this.c=null},
jW:function jW(a){this.a=a},
hu:function hu(a){this.a=a},
ko:function ko(){},
kn:function kn(){},
fD:function fD(){},
fG:function fG(){},
fP:function fP(){},
i5:function i5(a){this.a=a},
iT:function iT(){},
kp:function kp(a){this.b=0
this.c=a},
hG:function hG(a){this.a=a
this.b=16
this.c=0},
pN(a){var s=!0
if(typeof a!="number")s=typeof a=="string"
if(s)A.n2(a)},
n2(a){throw A.b(A.dh(a,"object","Expandos are not allowed on strings, numbers, bools, records or null"))},
oI(a){var s=A.it(a)
if(s!=null)return s
throw A.b(A.u("Invalid double",a,null))},
pL(a,b){a=A.ae(a,new Error())
if(a==null)a=A.cg(a)
a.stack=b.E(0)
throw a},
b7(a,b,c,d){var s,r=c?J.lO(a,d):J.lN(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
fS(a,b,c){var s,r=A.i([],c.i("r<0>"))
for(s=J.be(a);s.v();)B.a.n(r,c.a(s.gD()))
r.$flags=1
return r},
ac(a,b){var s,r
if(Array.isArray(a))return A.i(a.slice(0),b.i("r<0>"))
s=A.i([],b.i("r<0>"))
for(r=J.be(a);r.v();)B.a.n(s,r.gD())
return s},
bj(a,b){var s=A.fS(a,!1,b)
s.$flags=3
return s},
bp(a,b,c){var s,r
A.aO(b,"start")
s=c-b
if(s<0)throw A.b(A.aa(c,b,null,"end",null))
if(s===0)return""
r=A.qD(a,b,c)
return r},
qD(a,b,c){var s=a.length
if(b>=s)return""
return A.qn(a,b,c==null||c>s?s:c)},
h0(a){return new A.fN(a,A.na(a,!1,!0,!1,!1,""))},
nx(a,b,c){var s=J.be(b)
if(!s.v())return a
if(c.length===0){do a+=A.G(s.gD())
while(s.v())}else{a+=A.G(s.gD())
while(s.v())a=a+c+A.G(s.gD())}return a},
qC(){return A.de(new Error())},
lI(a,b,c){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(q.b===b)return q}throw A.b(A.dh(b,"name","No enum value with that name"))},
hZ(a){if(typeof a=="number"||A.bc(a)||a==null)return J.bA(a)
if(typeof a=="string")return JSON.stringify(a)
return A.nn(a)},
pM(a,b){A.mw(a,"error",t.K)
A.mw(b,"stackTrace",t.l)
A.pL(a,b)},
fA(a){return new A.dZ(a)},
a4(a,b){return new A.bf(!1,null,b,a)},
dh(a,b,c){return new A.bf(!0,a,b,c)},
hS(a,b,c){return a},
m0(a,b){return new A.eC(null,null,!0,a,b,"Value not in range")},
aa(a,b,c,d,e){return new A.eC(b,c,!0,a,d,"Invalid value")},
no(a,b,c,d){if(a<b||a>c)throw A.b(A.aa(a,b,c,d,null))
return a},
aP(a,b,c){if(0>a||a>c)throw A.b(A.aa(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.b(A.aa(b,a,c,"end",null))
return b}return c},
aO(a,b){if(a<0)throw A.b(A.aa(a,0,null,b,null))
return a},
i2(a,b,c,d){return new A.fJ(b,!0,a,d,"Index out of range")},
c6(a){return new A.eP(a)},
nJ(a){return new A.hb(a)},
at(a){return new A.c3(a)},
aN(a){return new A.fE(a)},
u(a,b,c){return new A.bC(a,b,c)},
pQ(a,b,c){var s,r
if(A.mA(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.i([],t.s)
B.a.n($.b5,a)
try{A.ta(a,s)}finally{if(0>=$.b5.length)return A.a($.b5,-1)
$.b5.pop()}r=A.nx(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
lM(a,b,c){var s,r
if(A.mA(a))return b+"..."+c
s=new A.b8(b)
B.a.n($.b5,a)
try{r=s
r.a=A.nx(r.a,a,", ")}finally{if(0>=$.b5.length)return A.a($.b5,-1)
$.b5.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
ta(a,b){var s,r,q,p,o,n,m,l=a.gK(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.v())return
s=A.G(l.gD())
B.a.n(b,s)
k+=s.length+2;++j}if(!l.v()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gD();++j
if(!l.v()){if(j<=4){B.a.n(b,A.G(p))
return}r=A.G(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gD();++j
for(;l.v();p=o,o=n){n=l.gD();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.a.n(b,"...")
return}}q=A.G(p)
r=A.G(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.a.n(b,m)
B.a.n(b,q)
B.a.n(b,r)},
nh(a,b,c,d,e){return new A.bQ(a,b.i("@<0>").V(c).V(d).V(e).i("bQ<1,2,3,4>"))},
cq(a,b,c,d,e,f){var s
if(B.i===c){s=J.a7(a)
b=J.a7(b)
return A.eL(A.al(A.al($.dX(),s),b))}if(B.i===d){s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
return A.eL(A.al(A.al(A.al($.dX(),s),b),c))}if(B.i===e){s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
d=J.a7(d)
return A.eL(A.al(A.al(A.al(A.al($.dX(),s),b),c),d))}if(B.i===f){s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
d=J.a7(d)
e=J.a7(e)
return A.eL(A.al(A.al(A.al(A.al(A.al($.dX(),s),b),c),d),e))}s=J.a7(a)
b=J.a7(b)
c=J.a7(c)
d=J.a7(d)
e=J.a7(e)
f=J.a7(f)
f=A.eL(A.al(A.al(A.al(A.al(A.al(A.al($.dX(),s),b),c),d),e),f))
return f},
ey(a){var s,r,q=$.dX()
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.a6)(a),++r)q=A.al(q,J.a7(a[r]))
return A.eL(q)},
hn:function hn(){},
a_:function a_(){},
dZ:function dZ(a){this.a=a},
c4:function c4(){},
bf:function bf(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
eC:function eC(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
fJ:function fJ(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
eP:function eP(a){this.a=a},
hb:function hb(a){this.a=a},
c3:function c3(a){this.a=a},
fE:function fE(a){this.a=a},
fV:function fV(){},
eI:function eI(){},
jp:function jp(a){this.a=a},
bC:function bC(a,b,c){this.a=a
this.b=b
this.c=c},
l:function l(){},
aj:function aj(a,b,c){this.a=a
this.b=b
this.$ti=c},
ay:function ay(){},
f:function f(){},
hD:function hD(){},
iI:function iI(){this.b=this.a=0},
b8:function b8(a){this.a=a},
fI:function fI(a,b,c){this.a=a
this.b=b
this.$ti=c},
im:function im(a){this.a=a},
rC(a,b,c){t.Y.a(a)
if(A.j(c)>=1)return a.$1(b)
return a.$0()},
cI(a,b,c,d){return d.a(a[b].apply(a,c))},
hM(a,b){var s=new A.a0($.a2,b.i("a0<0>")),r=new A.eV(s,b.i("eV<0>"))
a.then(A.dU(new A.lc(r,b),1),A.dU(new A.ld(r),1))
return s},
lc:function lc(a,b){this.a=a
this.b=b},
ld:function ld(a){this.a=a},
hV(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.aP(b,c,B.b.a4(a.byteLength,s))
return J.pp(B.o.gaR(a),a.byteOffset+b*s,(c-b)*s)},
eO(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.aP(b,c,B.b.a4(a.byteLength,s))
return J.ps(J.pu(a),a.byteOffset+b*s,(c-b)*s)},
qS(a,b,c){var s=a.BYTES_PER_ELEMENT,r=(A.aP(b,c,B.b.a4(a.byteLength,s))-b)*s
if(B.b.ac(r,4)!==0)throw A.b(A.a4(u.i,null))
return J.mT(B.k.gaR(a),a.byteOffset+b*s,B.b.S(r,4))},
n4(a,b,c){var s=a.BYTES_PER_ELEMENT,r=(A.aP(b,c,B.b.a4(a.byteLength,s))-b)*s
if(B.b.ac(r,4)!==0)throw A.b(A.a4(u.i,null))
return J.pq(B.e.gaR(a),a.byteOffset+b*s,B.b.S(r,4))},
fH:function fH(){},
md(a,b){var s=b>0&&b<=1024?A.b7(b,null,!1,t.l7):null
return new A.hy(a,b,s,b<=0||b>1024?A.C(t.S,t.nS):null)},
di(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
mW(a,b){return(B.b.dJ(a,b)|B.b.ca(a,32-b))>>>0},
hU(a,b,c,d){var s=A.mW(A.di((a^c)>>>0,2246822519),13),r=A.mW(A.di((b^d)>>>0,3266489917),17)
s=A.di(s+r>>>0,668265263)
return new A.w(s,A.di((r^s>>>16)>>>0,374761393))},
mX(a,b,c){var s=a^c,r=b+A.di(c,2654435761)>>>0
s=A.di((s^s>>>15)>>>0,2246822519)
s=(s^s>>>13)>>>0
r=A.di((r^r>>>16)>>>0,3266489917)
r=(r^r>>>15)>>>0
return new A.w(s,s===0&&r===0?1:r)},
pA(a,b,c){var s,r,q,p,o,n,m,l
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
r&2&&A.c(c)
if(!(p<c.length))return A.a(c,p)
c[p]=(o|n<<8|m<<16|l<<24)>>>0
q+=4}},
pB(a,b,c){var s,r,q,p,o,n,m
for(s=a.length,r=c.$flags|0,q=0,p=0;p<b;++p){if(!(p<s))return A.a(a,p)
o=a[p]
r&2&&A.c(c)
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
d4:function d4(a,b){this.a=a
this.b=b},
k6:function k6(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=0},
eB:function eB(a){this.a=a},
d5:function d5(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.w=_.r=null},
hy:function hy(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.z=_.y=_.x=_.f=_.e=0},
hT:function hT(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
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
ia:function ia(a,b){this.a=a
this.b=b
this.c=0},
ar(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
db(a,b){return(B.b.dJ(a,b)|B.b.ca(a,32-b))>>>0},
h2(a,b,c){var s,r,q,p,o,n
if(c<=0)return
if(c<=8){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.c(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=0}return}p=$.p0()
s=b+c
for(o=b;o<s;o=n){n=o+16384
B.k.A(a,o,n<s?n:s,p)}},
h1(a,b,c){var s,r,q,p,o,n
if(c<=0)return
if(c<=16){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.c(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=0}return}p=$.p_()
s=b+c
for(o=b;o<s;o=n){n=o+65536
B.o.A(a,o,n<s?n:s,p)}},
ns(a,b,c,d){var s,r,q,p,o,n,m
if(c<=12){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.c(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=d}return}a.$flags&2&&A.c(a)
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
nr(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=d&255,h=d>>>8&255,g=d>>>16&255,f=d>>>24&255,e=c<<2>>>0
if(c<=8){s=b+e
for(r=a.$flags|0,q=b;q<s;){r&2&&A.c(a)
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
r&2&&A.c(a)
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
qs(a,b,c){var s,r,q,p,o,n=c-3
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
qr(a,b,c,d){var s,r,q,p=c-3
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
cV(a,b,c,d,e,f,g,h,i){var s,r,q,p,o,n,m=3266489917,l=(h&65535|(i&65535)<<16)>>>0,k=A.ar(A.db(((2654435761^(d&65535|(e&65535)<<16))>>>0)+A.ar(l,m)>>>0,13),668265263),j=A.ar(A.db(((2246822519^(f&65535|(g&65535)<<16))>>>0)+A.ar(l,374761393)>>>0,17),2654435761)
if(a!=null&&h>0&&i>0)for(s=a.length,r=0;r<i;++r){q=b+(g+r)*c+f
p=q+h
for(o=q;o<p;++o){if(!(o>=0&&o<s))return A.a(a,o)
n=a[o]
k=A.ar(A.db(k+A.ar(n,m)>>>0,17),668265263)
j=A.ar(A.db((j^A.ar(n,374761393))>>>0,13),2246822507)}}return A.nq(k,j)},
nq(a,b){var s=3266489917
a=A.ar((a^a>>>15)>>>0,2246822519)
a=A.ar((a^a>>>13)>>>0,s)
a=(a^a>>>16)>>>0
b=A.ar((b^b>>>16)>>>0,s)
b=A.ar((b^b>>>13)>>>0,668265263)
b=(b^b>>>15)>>>0
return new A.w(a,a===0&&b===0?1:b)},
qv(b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4=3266489917,b5=c4*c5,b6=c7<b5?c7:b5
if(c8){s=(c4&65535|(c5&65535)<<16)>>>0
r=A.ar(A.db(((2654435761^(c0&65535|(c1&65535)<<16))>>>0)+A.ar(s,b4)>>>0,13),668265263)
q=A.ar(A.db(((2246822519^(c2&65535|(c3&65535)<<16))>>>0)+A.ar(s,374761393)>>>0,17),2654435761)}else{r=0
q=0}for(p=b7.length,o=c6.length,n=0,m=-1,l=-1,k=0,j=!1,i=0;i<c5;++i){h=b8+(c3+i)*b9+c2
g=h+c4
if(c8)for(f=h;f<g;++f){if(!(f>=0&&f<p))return A.a(b7,f)
e=b7[f]
r=A.ar(A.db(r+A.ar(e,b4)>>>0,17),668265263)
q=A.ar(A.db((q^A.ar(e,374761393))>>>0,13),2246822507)}if(!j){d={}
j=!0
c=h>=0&&g<=p
d.a=h
for(;;){b=d.a
if(!(b<g)){j=!1
break}A:{if(!(b>=0&&b<p))return A.a(b7,b)
a=b7[b]
if(a===0){a0=c?A.qs(b7,b+1,g):new A.iC(d,g,b7).$0()
b=d.a
a1=a0-b
if(a1<2)a2=m!==2&&a1>=1
else a2=!0
if(a2){if(m===0){if(!(l>=0&&l<o))return A.a(c6,l)
b=c6[l]
c6.$flags&2&&A.c(c6)
c6[l]=b+a1}else{a3=n+1
if(a3>=b6)break
c6.$flags&2&&A.c(c6)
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
if(a2){a0=c?A.qr(b7,b+3,g,a):new A.iD(d,g,b7,a).$0()
a1=a0-d.a
if(m===1&&k===a){if(!(l>=0&&l<o))return A.a(c6,l)
b=c6[l]
c6.$flags&2&&A.c(c6)
c6[l]=b+a1}else{if(n+2>=b6)break
a3=n+1
c6.$flags&2&&A.c(c6)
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
c6.$flags&2&&A.c(c6)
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
c6.$flags&2&&A.c(c6)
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
m=2}}}}}b2=c8?A.nq(r,q):B.X
b3=j||n>=b5?-1:n
return new A.fe(b2.a,b2.b,b3)},
qt(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5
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
if(k===0){if(p)A.h2(a8,i,j)
o=m}else if(k===1){if(m>=a7)return!1
o=m+1
if(!(m>=0&&m<q))return A.a(a6,m)
A.ns(a8,i,j,a6[m])}else if(k===2){if(j>a7-m)return!1
if(j<=8)for(h=a8.$flags|0,g=0;g<j;++g){f=i+g
e=m+g
if(!(e>=0&&e<q))return A.a(a6,e)
e=a6[e]
h&2&&A.c(a8)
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
b=a0}else{a1=B.b.a4(a0,b3)
a2=a0-a1*b3
i+=a+a1*d
b=a2}}else while(a>0){a3=b3-b
a4=a<a3?a:a3
A.h2(a8,i,a4)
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
A.ns(a8,i,a4,a5)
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
p&2&&A.c(a8)
if(!(h>=0&&h<a8.length))return A.a(a8,h)
a8[h]=f}else B.k.T(a8,i,i+a4,a6,o)
o+=a4
i+=a4
b+=a4
a-=a4
if(b===b3){i+=d
b=0}}}else return!1}return c===s},
qu(a,b,c,d,e,f,g,h,i,j,k,l){if(b<=0||b>a.length||f<0||h<=0||i<=0||e<f+h)return!1
if(d+(g+i-1)*e+f+h<<2>>>0>c.length)return!1
if(j&&l>0)A.h1(c,d<<2>>>0,l)
return A.qq(a,b,c,d,e,f,g,h,i,j||k)},
qw(a,b,c,d,e,f,g,h,i,a0){var s,r,q,p,o,n,m,l,k,j
if(i&&a0>0)A.h1(b,c<<2>>>0,a0)
for(s=a.length,r=b.$flags|0,q=0,p=0;p<h;++p){o=c+(f+p)*d+e<<2>>>0
for(n=0;n<g;++n,q=m){m=q+1
if(!(q>=0&&q<s))return A.a(a,q)
l=a[q]
r&2&&A.c(b)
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
qq(a8,a9,b0,b1,b2,b3,b4,b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=b5*b6,a7=b1+b4*b2+b3
if(b3===0&&b2===b5){for(s=a8.length,r=!b7,q=b0.$flags|0,p=0,o=0;p<a9;){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
m=a8[p]
l=m>>>30
k=m&1073741823
if(k<=0||k>a6-o)return!1
j=a7+o<<2>>>0
if(l===0){if(r)A.h1(b0,j,k<<2>>>0)
p=n}else if(l===1){if(n>=a9)return!1
p=n+1
if(!(n>=0&&n<s))return A.a(a8,n)
A.nr(b0,j,k,a8[n])}else if(l===2){if(k>a9-n)return!1
i=n+k
for(h=j,p=n;p<i;p=n){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
g=a8[p]
q&2&&A.c(b0)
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
b=a0}else{a1=B.b.a4(a0,b5)
a2=a0-a1*b5
j+=q+a1*d
b=a2}}else while(a>0){a3=b5-b
a4=a<a3?a:a3
q=a4<<2>>>0
A.h1(b0,j,q)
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
A.nr(b0,j,a4,a5)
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
r&2&&A.c(b0)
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
iC:function iC(a,b,c){this.a=a
this.b=b
this.c=c},
iD:function iD(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bJ(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d
while(a instanceof A.O)a=a.a
if(a instanceof A.M){s=a.c
if((s.z&8)===0){r=a7.fo(a9)
A.bL(s,b,c,a0,a1,a2,a3,a4,r,0)
q=r[0]
p=r[1]
o=r[2]
n=r[3]
m=r[4]
l=r[5]}else{l=a4
m=a3
n=a2
o=a1
p=a0
q=c}for(k=a.gaq()-1,s=a9+1,j=t.t,i=t.j,h=t.u;k>=0;--k){g=a.a
A.bJ(i.b(g)?J.I(h.a(g),k):j.a(g),b,q,p,o,n,m,l,a5,a6,a7,a8,s)}return}if(a instanceof A.bw){f=A.rK(a.a,a.b,b,A.mk(c,a0,a1,a2,a5),a7,a8,a9)
if(f!=null&&f.r>0)a6.aK(f,c,a0,a1,a2,a3,a4)
return}if(a instanceof A.ba){s=a.a
j=s.length
if(j===0)return
i=a.b
if(i===1){for(k=0;k<s.length;++k)A.bJ(s[k],b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9)
return}if(j===1){if(i===3||i===4)return
if(0>=j)return A.a(s,0)
A.bJ(s[0],b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9)
return}if(a.gau())e=a7.kg(a,b,a8,a9)
else{e=A.dv(a7.x1,a9)
A.o8(a,b,A.mk(c,a0,a1,a2,a5),e,a7,a8,a9)}if(e.r>0)a6.aK(e,c,a0,a1,a2,a3,a4)
return}if(a.gau()){a6.aK(a7.dM(a,b),c,a0,a1,a2,a3,a4)
return}if(c===1&&a0===0&&a1===0&&a2===1&&a3===0&&a4===0)A.d9(a,b,a5,a6)
else{d=a7.gfj()
d.p(0)
A.d9(a,b,A.mk(c,a0,a1,a2,a5),d)
a6.aK(d,c,a0,a1,a2,a3,a4)}},
mk(a,b,c,d,e){var s=Math.max(a*a+b*b,c*c+d*d)
return s<=1e-12?e:e/s},
ok(a,b,c,d,e,f,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i=a.c,h=i.k(b),g=h.length/6|0
if(g===0)return
s=a.d
r=a.e
q=r.length
if(q!==0){p=i.b
o=p.a.a
n=p.e
if(!(n>=0&&n<o.length))return A.a(o,n)
if(b<=o[n]){m=B.a.ga0(r).a
s=m}else if(b>=p.gd3()){m=B.a.ga8(r).a
s=m}else{i=i.f
if(!(i<q))return A.a(r,i)
l=r[i]
k=l.a
j=l.b
m=k&&j
s=k}}else m=s
A.oM(h,g,s,m,a.f,c,d,e,f,a0,a1,a2,a3,a4,!1)},
o8(a8,a9,b0,b1,b2,b3,b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7
b1.p(0)
s=a8.a
r=s.length
if(r===0)return
if(0>=r)return A.a(s,0)
r=b4+1
A.bJ(s[0],a9,1,0,0,1,0,0,b0,b1,b2,b3,r)
if(s.length===1){s=a8.b
if(s===3||s===4)b1.p(0)
return}q=A.dv(b2.to,b4)
p=A.dv(b2.x2,b4)
o=b2.xr
if(o==null){n=new Float64Array(256)
m=new Float64Array(256)
l=new Float64Array(256)
k=new Float64Array(256)
j=new Float64Array(256)
i=new Float64Array(256)
h=new Uint16Array(256)
g=new Uint16Array(256)
f=new Int8Array(256)
e=new Uint8Array(256)
d=t.X
c=A.i([],d)
b=new Int32Array(256)
a=new Float64Array(256)
a0=A.i([],t.iP)
a1=new Float64Array(0)
a2=new Float64Array(0)
a3=new Float64Array(0)
a4=new Int32Array(0)
a5=new Int32Array(0)
a6=t.n
o=b2.xr=new A.ir(n,m,l,k,j,i,h,g,f,e,c,b,a,a0,a1,a2,a3,a4,a5,new Int32Array(0),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],a6),A.i([],a6),A.i([],a6),A.i([],d))}for(n=a8.b,m=n!==3,l=n===4,k=n!==2,j=n===5,a7=1;a7<s.length;++a7){if(b1.r===0)i=!m||l
else i=!1
if(i)break
q.x=q.w=q.r=q.f=0
q.y=!1
A.bJ(s[a7],a9,1,0,0,1,0,0,b0,q,b2,b3,r)
p.x=p.w=p.r=p.f=0
p.y=!1
if(!A.tE(b1,q,n,p,o)){if(!k||j)b1.aK(q,1,0,0,1,0,0)
continue}b1.x=b1.w=b1.r=b1.f=0
b1.y=!1
b1.aK(p,1,0,0,1,0,0)}},
rO(a,b,c,d){var s
d.aa(!0)
s=new A.kA(d)
a.fl(b,s,s,new A.kz(d,c),d.gkU())},
d9(a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(a3 instanceof A.cz){a3.ef(a4,a5,a6)
return}if(a3 instanceof A.cc){a3.ef(a4,a5,a6)
return}if(a3 instanceof A.aq){A.ok(a3,a4,a5,a6,!1,1,0,0,1,0,0)
return}if(a3 instanceof A.bt){A.rO(a3,a4,a5,a6)
return}if(a3 instanceof A.aJ){s=a3.d.k(a4)
r=a3.e.k(a4)
q=s.length
if(0>=q)return A.a(s,0)
p=s[0]
if(1>=q)return A.a(s,1)
o=s[1]
q=r.length
if(0>=q)return A.a(r,0)
n=r[0]*0.5
if(1>=q)return A.a(r,1)
m=r[1]*0.5
if(a3.b){l=n*0.5522847498307936
k=m*0.5522847498307936
a6.aa(!0)
q=o-m
a6.t(p,q)
j=p+l
i=p+n
h=o-k
g=o+k
f=o+m
e=p-l
d=p-n
if(!a3.c){a6.X(p,q,j,q,i,h,i,o,a5)
a6.X(i,o,i,g,j,f,p,f,a5)
a6.X(p,f,e,f,d,g,d,o,a5)
a6.X(d,o,d,h,e,q,p,q,a5)}else{a6.X(p,q,e,q,d,h,d,o,a5)
a6.X(d,o,d,g,e,f,p,f,a5)
a6.X(p,f,j,f,i,g,i,o,a5)
a6.X(i,o,i,h,j,q,p,q,a5)}a6.a7()
return}q=a3.f.k(a4)
if(0>=q.length)return A.a(q,0)
c=B.c.B(q[0],0,Math.min(Math.abs(n),Math.abs(m)))
if(c<=0.0001){a6.aa(!0)
q=p+n
j=o-m
a6.t(q,j)
i=o+m
h=p-n
if(!a3.c){a6.t(q,i)
a6.t(h,i)
a6.t(h,j)}else{a6.t(h,j)
a6.t(h,i)
a6.t(q,i)}a6.a7()
return}b=c*0.5522847498307936
a6.aa(!0)
q=p+n
j=o-m
i=j+c
a6.t(q,i)
h=o+m
g=q-c
f=p-n
e=i-b
d=h-c
a=g+b
a0=f+c
if(!a3.c){a6.t(q,d)
a1=d+b
a6.X(q,d,q,a1,a,h,g,h,a5)
a6.t(a0,h)
a2=a0-b
a6.X(a0,h,a2,h,f,a1,f,d,a5)
a6.t(f,i)
a6.X(f,i,f,e,a2,j,a0,j,a5)
a6.t(g,j)
a6.X(g,j,a,j,q,e,q,i,a5)}else{a6.X(q,i,q,e,a,j,g,j,a5)
a6.t(a0,j)
a1=a0-b
a6.X(a0,j,a1,j,f,e,f,i,a5)
a6.t(f,d)
i=d+b
a6.X(f,d,f,i,a1,h,a0,h,a5)
a6.t(g,h)
a6.X(g,h,a,h,q,i,q,d,a5)}a6.a7()}},
rK(a,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=a.a,b=c.length
if(a0>=b)return null
s=a.b.k(a1)
if(0>=s.length)return A.a(s,0)
r=B.c.B(s[0],0,100)/100
s=a.c.k(a1)
if(0>=s.length)return A.a(s,0)
q=B.c.B(s[0],0,100)/100
p=Math.abs(q-r)
if(p<0.000001)return null
if(!(a0<c.length))return A.a(c,a0)
o=c[a0]
n=A.dv(a3.rx,a4)
s=a4+1
A.bJ(o,a1,1,0,0,1,0,0,a2,n,a3,s,a5)
if(p>=0.999999)return n
m=Math.min(r,q)
l=a.d.k(a1)
if(0>=l.length)return A.a(l,0)
k=B.c.ac(m+l[0]/360,1)
j=k+p
if(!a.e){i=A.ot(o,a1,a2,a3,n,s,a5)
h=0}else{g=a3.jm(a4,a,a1,a2)
if(g==null){g=a3.iG(a4,b+1)
g.$flags&2&&A.c(g)
m=g.length
if(0>=m)return A.a(g,0)
g[0]=0
for(f=0,e=0;e<b;){if(!(e<c.length))return A.a(c,e)
l=c[e]
f+=A.ot(l,a1,a2,a3,e===a0?n:null,s,a5);++e
if(!(e<m))return A.a(g,e)
g[e]=f}a3.jO(a4,a,a1,a2)}c=g.length
if(!(b<c))return A.a(g,b)
i=g[b]
if(!(a0<c))return A.a(g,a0)
h=g[a0]}d=A.dv(a3.ry,a4)
A.oK(n,k*i-h,Math.min(j,1)*i-h,d,a3.gcl())
if(j>1)A.oK(n,-h,(j-1)*i-h,d,a3.gcl())
return d},
ot(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j,i,h
if(a.gau()){s=d.jo(a)
if(s!=null)return s}r=A.bH()
if(e!=null)r.see(e)
else{r.see(A.dv(d.y1,f))
A.bJ(a,b,1,0,0,1,0,0,c,r.a3(),d,f,g)}q=0
p=0
for(;;){o=r.b
if(o===r)A.k(A.x(""))
if(!(p<o.r))break
A:{n=o.c
if(!(p<n.length))return A.a(n,p)
m=n[p]
o=o.d
if(!(p<o.length))return A.a(o,p)
l=o[p]
if(l-m<2)break A
for(k=m+1;k<l;++k){o=r.b
if(o===r)A.k(A.x(""))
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
if(o===r)A.k(A.x(""))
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
q+=Math.sqrt(n*n+o*o)}}++p}if(a.gau()){o=d.cT
o.M(0,a)
if(o.a>=256)o.M(0,new A.ai(o,o.$ti.i("ai<1>")).ga0(0))
n=d.k1
n.toString
o.j(0,a,new A.au(n,q,t.hN))}return q},
o9(a,b,c,d,e){var s,r,q,p,o,n=b.a,m=n.length,l=b.c
for(s=0,r=0;r<m;++r){q=(r&1)===0?0.01:0.1
if(!(r<n.length))return A.a(n,r)
p=n[r].k(c)
if(0>=p.length)return A.a(p,0)
o=Math.max(q,p[0])
l.$flags&2&&A.c(l)
if(!(r<l.length))return A.a(l,r)
l[r]=o
s+=o}if(s<=0)return
n=b.b.k(c)
if(0>=n.length)return A.a(n,0)
A.tL(a,l,s,n[0],d,e)},
fT(a,b,c,d,e,f){var s=e==null?new A.f():e
return new A.dr(c,s,f,a,b,a.b)},
q9(a,b,c,d,e,f){var s,r,q,p=null,o=b.c||b.b.gbo()?new A.hx(A.i([],t.hr),A.C(t.ia,t.nC),A.i([],t.s),new A.Z(t.kP)):p,n=b.b,m=A.eY(b,A.oe(e,n))
m.kH(a,f,o,p)
if(o!=null){o.a!==$&&A.uh()
o.a=m
o.e.p(0)}n=n.gbo()?o.hw(b,e):m
if(!0)s=B.O
else{s=[]
for(r=new A.aZ(p,A.a5(null).i("aZ<1,2>")).gK(0);r.v();){q=r.d
s.push(new A.ea(q.a,q.b))}s=A.bj(s,t.fn)}return A.fT(n,s,d,e,o,p)},
nf(a,b,c,d,e){var s,r,q,p,o,n=null,m=A.u9(a),l=!b.c,k=!l||b.b.gbo()||m?n:A.tw(a,b,B.ag)
if(k!=null){if(e==null)return k
return A.fT(k.gbT(),B.O,d,e,n,n)}l=!(!l||b.b.gbo())&&!m
s=new Float32Array(256)
r=new Float64Array(64)
q=a.length
p=new A.k1(a,q,l,s,r,A.C(t.S,t.K),new DataView(new ArrayBuffer(8)))
if(q>=3&&a[0]===239&&a[1]===187&&a[2]===191)p.d=3
p.G()
o=p.aZ(n)
p.G()
l=p.d
if(l!==q)A.k(A.u("Unexpected trailing character at "+l,n,n))
if(!t.P.b(o))A.k(B.aM)
l=$.mQ()
l.$ti.i("1?").a(m)
l.a.set(o,m)
return A.q9(o,b,!1,d,e,B.ag)},
dv(a,b){var s
if(a.length<=b)B.a.sm(a,b+1)
if(!(b<a.length))return A.a(a,b)
s=a[b]
if(s==null){s=A.bE(32,512)
B.a.j(a,b,s)}s.p(0)
return s},
eD(a){var s,r,q
if(a.length>2)B.a.sm(a,2)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.a6)(a),++r){q=a[r]
if(q!=null)q.a2()}},
bF(a,b){var s
if(a.length<=b)B.a.sm(a,b+1)
if(!(b<a.length))return A.a(a,b)
s=a[b]
if(s==null){s=new A.cU(2048)
s.bS(2048)
s=new A.b1(s)
B.a.j(a,b,s)}s.p(0)
return s},
m1(a){var s,r,q
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.a6)(a),++r){q=a[r]
if(q!=null)q.a.a_()}B.a.p(a)},
np(a,b){var s,r=a*16777619,q=b.length
for(s=0;s<q;++s)r=(r*16777619^B.c.ga1(b[s]))&1073741823
return r},
mo(a,b,c,d,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Raster output is too small"
if(d<0||a0<0||d>65535||a0>65535)throw A.b(A.a4("Raster dimensions "+d+"x"+a0+" must be in 0..65535",f))
s=d
r=d*a0
if(s>=d)n=a0>0&&s>B.b.a4(c.gu().length,a0)
else n=!0
if(n)throw A.b(A.a4(e,f))
m=s*a0
if(m>c.gu().length)throw A.b(A.a4(e,f))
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
j===$&&A.F()
if(j>0){k=a.d
k===$&&A.F()
k=k>0}}if(k)if(!n.as&&l){n.as=!0
n.gbL()
n.ax=null}if(n.b)A.bO(c,m)
else A.bG(c.gu(),m)
l=!0
if(d>0)if(a0>0){k=a.c
k===$&&A.F()
if(!(k<=0)){l=a.d
l===$&&A.F()
l=l<=0}}if(l)return
l=a.c
l===$&&A.F()
q=d/l
l=a.d
l===$&&A.F()
p=a0/l
o=a1.k1
a1.k1=a
a1.j1(r)
try{A.hJ(a,b,255,c,0,0,s,0,0,d,a0,q,0,0,p,0,0,f,a1,0,!0,n.b)
if(a1.r)a1.jk()
i=Math.max(r,a1.c2)
a1.c2=0
h=i<=65536&&!n.z
n.z=!1
if(h){if(++a1.cR>=16){a1.cR=0
a1.lK()}}else a1.cR=0}catch(g){a1.bE()
throw g}finally{if(a1.r){a1.r=!1
a1.y=null}a1.k1=o
if(o==null)a1.f8()}},
hJ(l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4=null
if(m2>=m4||m3>=m5||l7<=0)return
i7=l5.ok
s=i7==null?l5.ok=A.r1(l5):i7
r=s.r
if(r===0)return
q=n6?l8:l4
if((Math.abs(m7)>=1e-9||Math.abs(m8)>=1e-9)&&s.at.length!==0){p=n3.aL
o=l5.ax
if(o)n3.aL=n3.dD(l5.x.length)
else n3.aL=null
try{n=l5.x
for(m=n.length-1;m>=0;--m){i8=n
i9=m
if(!(i9>=0&&i9<i8.length))return A.a(i8,i9)
l=i8[i9]
if(!l.cy){i8=l
if(!i8.e)i8=(i8.b!=null||i8.f!=null||i8.r!=null)&&l6>=i8.c&&l6<i8.d
else i8=!1
i8=!i8}else i8=!0
if(i8)continue
A.mm(l,l6,l7,l8,q,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6)}}finally{if(o)--n3.cZ
n3.aL=p}return}k=s.a>0
j=k?n3.dD(s.a):l4
i=n3.aL
h=s.cy&&l5.ax
g=h?n3.dD(l5.x.length):l4
f=s.w
e=s.x
d=s.y
c=s.z
b=s.Q
a=s.as
a0=s.at
a1=s.ax
a2=s.ay
a3=s.ch
a4=s.cx
a5=n3.l_
a6=n3.l0
a7=n3.l1
a8=n3.l2
try{a9=s.db.length>=3?s.l6(l6):-1
b0=s.dy
if(a9<0)j0=0
else{i8=s.dx
i9=a9
if(!(i9>=0&&i9<i8.length))return A.a(i8,i9)
j0=i8[i9]}b1=j0
if(a9<0)j1=2
else{i8=s.dx
i9=a9+1
if(!(i9>=0&&i9<i8.length))return A.a(i8,i9)
j1=i8[i9]}b2=j1
for(b3=b1,i8=n4+1;b3<b2;b3+=2){if(a9<0)j2=0
else{i9=b0
j3=b3
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
j2=i9[j3]}b4=j2
if(a9<0)j4=r
else{i9=b0
j3=b3+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
j4=i9[j3]}b5=j4
b6=l6
b7=l7
b8=l7
b9=m2
c0=m3
c1=m4
c2=m5
c3=b4
A:while(c3<b5){c4=c3*4
i9=f
j3=c4+3
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c5=i9[j3]
switch(c5&7){case 0:i9=f
j3=c4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c6=i9[j3]
i9=b6
j3=e
j5=c6
if(!(j5>=0&&j5<j3.length))return A.a(j3,j5)
if(!(i9<j3[j5])){i9=b6
j3=d
j5=c6
if(!(j5>=0&&j5<j3.length))return A.a(j3,j5)
j5=i9>=j3[j5]
i9=j5}else i9=!0
if(i9){i9=f
j3=c4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c3=i9[j3]
continue A}c7=c5>>>3
if((c7&1)!==0){i9=c
j3=c6
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
j3=i9[j3].k(b6)
if(0>=j3.length)return A.a(j3,0)
c8=A.aK(j3[0])
b8=B.b.B(B.c.N(b7*c8/100),0,255)}else{i9=f
j3=c4+2
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c9=i9[j3]
b8=c9===255?b7:B.b.B(B.c.N(b7*c9/255),0,255)}if(b8===0){i9=f
j3=c4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c3=i9[j3]
continue A}++c3
break
case 1:i9=f
j3=c4+2
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
d0=i9[j3]
j3=a5
i9=d0
j5=b8
j3.$flags&2&&A.c(j3)
if(!(i9>=0&&i9<65))return A.a(j3,i9)
j3[i9]=j5
j5=b
i9=f
j3=c4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
j3=i9[j3]
if(!(j3>=0&&j3<j5.length))return A.a(j5,j3)
j3=j5[j3].k(b6)
if(0>=j3.length)return A.a(j3,0)
d1=A.aK(j3[0])
b8=B.b.B(B.c.R(b8*d1/100),0,255)
if(b8===0){i9=a5
j3=d0
if(!(j3>=0&&j3<65))return A.a(i9,j3)
b8=i9[j3]
j3=f
i9=c4+1
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
c3=j3[i9]
continue A}++c3
break
case 2:i9=a5
j3=f
j5=c4
if(!(j5>=0&&j5<j3.length))return A.a(j3,j5)
j5=j3[j5]
if(!(j5>=0&&j5<65))return A.a(i9,j5)
b8=i9[j5];++c3
break
case 3:i9=f
j3=c4+2
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
d2=i9[j3]
if(d2===255)j6=b8
else{j7=b8*d2+128
j6=B.b.J(j7+B.b.J(j7,8),8)}d3=j6
if(d3!==0){i9=f
j3=c4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
d4=i9[j3]
d5=null
d6=null
d7=null
d8=null
d9=null
e0=null
if(d4<0){d5=m6
d6=m7
d7=m8
d8=m9
d9=n0
e0=n1}else{i9=j
i9.toString
e1=s.cq(d4,l6,m6,m7,m8,m9,n0,n1,i9)
e2=j.a
i9=e2
j3=e1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
d5=i9[j3]
j3=e2
i9=e1+1
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
d6=j3[i9]
i9=e2
j3=e1+2
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
d7=i9[j3]
j3=e2
i9=e1+3
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
d8=j3[i9]
i9=e2
j3=e1+4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
d9=i9[j3]
j3=e2
i9=e1+5
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
e0=j3[i9]}e3=n5&&(c5>>>3&1)!==0
i9=a1
j3=f
j5=c4
if(!(j5>=0&&j5<j3.length))return A.a(j3,j5)
j5=j3[j5]
if(!(j5>=0&&j5<i9.length))return A.a(i9,j5)
A.ox(i9[j5],b6,d3,l8,l9,m0,m1,b9,c0,c1,c2,d5,d6,d7,d8,d9,e0,n2,n3,e3,n6,0)}++c3
break
case 7:if(b8!==0){i9=f
j3=c4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
e4=i9[j3]
e5=null
e6=null
e7=null
e8=null
e9=null
f0=null
if(e4<0){e5=m6
e6=m7
e7=m8
e8=m9
e9=n0
f0=n1}else{i9=j
i9.toString
f1=s.cq(e4,l6,m6,m7,m8,m9,n0,n1,i9)
f2=j.a
i9=f2
j3=f1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
e5=i9[j3]
j3=f2
i9=f1+1
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
e6=j3[i9]
i9=f2
j3=f1+2
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
e7=i9[j3]
j3=f2
i9=f1+3
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
e8=j3[i9]
i9=f2
j3=f1+4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
e9=i9[j3]
j3=f2
i9=f1+5
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
f0=j3[i9]}i9=a2
j3=f
j5=c4
if(!(j5>=0&&j5<j3.length))return A.a(j3,j5)
j5=j3[j5]
if(!(j5>=0&&j5<i9.length))return A.a(i9,j5)
A.ow(i9[j5],b8,l8,l9,m0,m1,b9,c0,c1,c2,e5,e6,e7,e8,e9,f0,n2,n3,n6,0)}++c3
break
case 5:i9=f
j3=c4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
f3=i9[j3]
f4=f3*6
j3=a
i9=f4
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
f5=j3[i9]
i9=a
j3=f4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
f6=i9[j3]
if(b6<f5||b6>=f6){i9=f
j3=c4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c3=i9[j3]
continue A}f7=c5>>>3
f8=(f7&1)!==0
f9=f7>>>1&127
g0=f7>>>8
g1=null
if(f8){i9=a0
j3=f3
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
j3=i9[j3].k(b6)
if(0>=j3.length)return A.a(j3,0)
g2=A.aK(j3[0])
g1=B.b.B(B.c.N(b7*g2/100),0,255)}else g1=g0===255?b7:B.b.B(B.c.N(b7*g0/255),0,255)
if(g1===0){i9=f
j3=c4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c3=i9[j3]
continue A}i9=a
j3=f4+4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
g3=i9[j3]
j3=a
i9=f4+5
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
g4=j3[i9]
i9=f
j3=c4+2
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
g5=i9[j3]
g6=null
g7=null
g8=null
g9=null
if(g5<0){g6=m6
g7=m9
g8=n0
g9=n1}else{i9=j
i9.toString
h0=s.cq(g5,l6,m6,m7,m8,m9,n0,n1,i9)
h1=j.a
i9=h1
j3=h0
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
g6=i9[j3]
j3=h1
i9=h0+3
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
g7=j3[i9]
i9=h1
j3=h0+4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
g8=i9[j3]
j3=h1
i9=h0+5
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
g9=j3[i9]}i9=g6
if(typeof i9!=="number")return i9.b7()
if(i9>=0)j8=g8
else{i9=g6
if(typeof i9!=="number")return i9.b1()
j3=g8
if(typeof j3!=="number")return A.R(j3)
j8=i9*g3+j3}h2=j8
i9=g6
if(typeof i9!=="number")return i9.b7()
if(i9>=0){i9=g6
if(typeof i9!=="number")return i9.b1()
j3=g8
if(typeof j3!=="number")return A.R(j3)
j9=i9*g3+j3}else j9=g8
h3=j9
i9=g7
if(typeof i9!=="number")return i9.b7()
if(i9>=0)k0=g9
else{i9=g7
if(typeof i9!=="number")return i9.b1()
j3=g9
if(typeof j3!=="number")return A.R(j3)
k0=i9*g4+j3}h4=k0
i9=g7
if(typeof i9!=="number")return i9.b7()
if(i9>=0){i9=g7
if(typeof i9!=="number")return i9.b1()
j3=g9
if(typeof j3!=="number")return A.R(j3)
k1=i9*g4+j3}else k1=g9
h5=k1
h6=A.U(h2,b9,c1,0)
h7=A.T(h3,b9,c1,0)
h8=A.U(h4,c0,c2,0)
h9=A.T(h5,c0,c2,0)
if(h6>=h7||h8>=h9){i9=f
j3=c4+1
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
c3=i9[j3]
continue A}i9=a6
j3=f9
j5=b6
i9.$flags&2&&A.c(i9)
if(!(j3<32))return A.a(i9,j3)
i9[j3]=j5
j5=a7
j3=f9
i9=b7
j5.$flags&2&&A.c(j5)
if(!(j3<32))return A.a(j5,j3)
j5[j3]=i9
i0=f9*4
i9=a8
j3=i0
j5=b9
i9.$flags&2&&A.c(i9)
if(!(j3<128))return A.a(i9,j3)
i9[j3]=j5
j5=a8
j3=i0+1
i9=c0
j5.$flags&2&&A.c(j5)
if(!(j3<128))return A.a(j5,j3)
j5[j3]=i9
i9=a8
j3=i0+2
j5=c1
i9.$flags&2&&A.c(i9)
if(!(j3<128))return A.a(i9,j3)
i9[j3]=j5
j5=a8
j3=i0+3
i9=c2
j5.$flags&2&&A.c(j5)
if(!(j3<128))return A.a(j5,j3)
j5[j3]=i9
b9=h6
c0=h8
c1=h7
c2=h9
i9=b6
j3=a
j5=f4+2
if(!(j5>=0&&j5<j3.length))return A.a(j3,j5)
j5=j3[j5]
j3=a
k2=f4+3
if(!(k2>=0&&k2<j3.length))return A.a(j3,k2)
b6=(i9-j5)*j3[k2]
b7=g1
b8=g1;++c3
break
case 6:i9=f
j3=c4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
i1=i9[j3]
j3=a6
i9=i1
if(!(i9>=0&&i9<32))return A.a(j3,i9)
b6=j3[i9]
i9=a7
j3=i1
if(!(j3>=0&&j3<32))return A.a(i9,j3)
b7=i9[j3]
b8=b7
i2=i1*4
j3=a8
i9=i2
if(!(i9>=0&&i9<128))return A.a(j3,i9)
b9=j3[i9]
i9=a8
j3=i2+1
if(!(j3>=0&&j3<128))return A.a(i9,j3)
c0=i9[j3]
j3=a8
i9=i2+2
if(!(i9>=0&&i9<128))return A.a(j3,i9)
c1=j3[i9]
i9=a8
j3=i2+3
if(!(j3>=0&&j3<128))return A.a(i9,j3)
c2=i9[j3];++c3
break
case 4:i9=f
j3=c4
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
i3=i9[j3]
j3=a4
i9=i3
if(!(i9>=0&&i9<j3.length))return A.a(j3,i9)
i4=j3[i9]
if(i4>=0){i9=j
i9.toString
i5=s.cq(i4,l6,m6,m7,m8,m9,n0,n1,i9)
i6=j.a
n3.aL=null
i9=a3
j3=i3
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
j3=i9[j3]
i9=b6
j5=b7
k2=b9
k3=c0
k4=c1
k5=c2
k6=i6
k7=i5
if(!(k7>=0&&k7<k6.length))return A.a(k6,k7)
k7=k6[k7]
k6=i6
k8=i5+1
if(!(k8>=0&&k8<k6.length))return A.a(k6,k8)
k8=k6[k8]
k6=i6
k9=i5+2
if(!(k9>=0&&k9<k6.length))return A.a(k6,k9)
k9=k6[k9]
k6=i6
l0=i5+3
if(!(l0>=0&&l0<k6.length))return A.a(k6,l0)
l0=k6[l0]
k6=i6
l1=i5+4
if(!(l1>=0&&l1<k6.length))return A.a(k6,l1)
l1=k6[l1]
k6=i6
l2=i5+5
if(!(l2>=0&&l2<k6.length))return A.a(k6,l2)
l2=k6[l2]
if(n5){k6=s.c
l3=i4
if(!(l3>=0&&l3<k6.length))return A.a(k6,l3)
l3=(k6[l3]&2)!==0
k6=l3}else k6=!1
A.mm(j3,i9,j5,l8,q,l9,m0,m1,k2,k3,k4,k5,k7,k8,k9,l0,l1,l2,n2,n3,i8,k6,n6)}else{if(g!=null){i9=s.CW
j3=i3
if(!(j3>=0&&j3<i9.length))return A.a(i9,j3)
j3=i9[j3]===l5
i9=j3}else i9=!1
n3.aL=i9?g:l4
j3=a3
j5=i3
if(!(j5>=0&&j5<j3.length))return A.a(j3,j5)
A.mm(j3[j5],b6,b7,l8,q,l9,m0,m1,b9,c0,c1,c2,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6)}++c3
break}}}}finally{if(h)--n3.cZ
if(k)--n3.cZ
n3.aL=i}},
mm(b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null
if(!b1.d4(b2))return
if(d0.r&&b4===d0.y)d0.aE()
if(b1.hN(b2,b3)===0)return
s=b1.cx
r=b1.as
q=b1.z
p=q===2||q===4
o=b1.CW?255:b3
n=s!=null
m=n&&s.d4(b2)&&s.hN(b2,o)>0
if(n&&!m&&!p)return
if(!m){if(r===0)A.bM(b1,b2,b3,b4,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,0,!0,!1,!1,!1,!0,!0,!0)
else{l=d0.aF
if(b1.aN(b2,l,d0.aG)){k=A.U(A.aU(l,c3,c5,c7),b9,c1,-1)
j=A.U(A.aV(l,c4,c6,c8),c0,c2,-1)
i=A.T(A.aS(l,c3,c5,c7),b9,c1,1)
h=A.T(A.aT(l,c4,c6,c8),c0,c2,1)
g=i-k
f=h-j
if(g>0&&f>0){if(b1.f==null){q=b1.b
e=q==null?b0:q.geK()}else e=b0
q=!1
if(e!=null){n=e.w
if(n!=null){if(b5!=null){q=$.t
q=q!=null&&!n.geh()}}else q=!0}if(q){A.bM(b1,b2,b3,b4,b6,b7,b8,k,j,i,h,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,r,!0,!1,!1,!1,!0,!0,!0)
return}q=g*f
d=d0.aY(d1*2,q)
if(d3)A.bO(d,q)
else A.bG(d.gu(),q)
A.bM(b1,b2,b3,d,k,j,g,k,j,i,h,c3,c4,c5,c6,c7,c8,c9,d0,d1+1,d2,d3,0,!0,!0,!1,!1,!0,!0,!0)
if(!(b5!=null&&A.oP(b5,(j-b7)*b8+k-b6,b8,d,g,f,r)))A.m6(b4.gu(),k-b6,j-b7,b8,d.gu(),0,0,g,g,f,r,255)}}}return}c=q===3||q===4
b=d0.aF
q=d0.aG
if(!b1.aN(b2,b,q))return
a=A.U(A.aU(b,c3,c5,c7),b9,c1,-1)
a0=A.U(A.aV(b,c4,c6,c8),c0,c2,-1)
a1=A.T(A.aS(b,c3,c5,c7),b9,c1,1)
a2=A.T(A.aT(b,c4,c6,c8),c0,c2,1)
if(a>=a1||a0>=a2)return
if(s.aN(b2,b,q)){a3=A.U(A.aU(b,c3,c5,c7),a,a1,-1)
a4=A.U(A.aV(b,c4,c6,c8),a0,a2,-1)
a5=A.T(A.aS(b,c3,c5,c7),a,a1,1)
a6=A.T(A.aT(b,c4,c6,c8),a0,a2,1)}else{a6=c0
a5=b9
a4=a6
a3=a5}a7=a3<a5&&a4<a6
if(!p&&!a7)return
if(p&&!a7&&r===0&&c9==null){A.bM(b1,b2,b3,b4,b6,b7,b8,a,a0,a1,a2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,0,!0,!1,!1,!1,!0,!0,!0)
return}k=p?a:a3
j=p?a0:a4
i=p?a1:a5
h=p?a2:a6
g=i-k
f=h-j
a8=g*f
q=d1*2
d=d0.aY(q,a8)
if(d3)A.bO(d,a8)
else A.bG(d.gu(),a8)
n=d1+1
A.bM(b1,b2,b3,d,k,j,g,k,j,i,h,c3,c4,c5,c6,c7,c8,b0,d0,n,d2,d3,0,!0,!0,!1,!1,!0,!0,!0)
a9=d0.aY(q+1,a8)
if(d3)A.bO(a9,a8)
else A.bG(a9.gu(),a8)
if(a7)A.bM(s,b2,o,a9,k,j,g,a3,a4,a5,a6,c3,c4,c5,c6,c7,c8,b0,d0,n,d2,d3,0,!0,!0,!c,!1,!0,!0,!0)
if(c9!=null)A.tI(b4.gu(),b6,b7,b8,d.gu(),a9.gu(),g,f,k,j,p,c,r,c9)
else if(r===0&&d3&&A.u5(b4,b6,b7,b8,d,a9,g,f,k,j,p,c))++d0.a.y
else A.tH(b4.gu(),b6,b7,b8,d.gu(),a9.gu(),g,f,k,j,p,c,r)},
aU(a,b,c,d){var s=b>=0?a[0]:a[2],r=c>=0?a[1]:a[3]
return b*s+c*r+d},
aV(a,b,c,d){var s=b>=0?a[0]:a[2],r=c>=0?a[1]:a[3]
return b*s+c*r+d},
aS(a,b,c,d){var s=b>=0?a[2]:a[0],r=c>=0?a[3]:a[1]
return b*s+c*r+d},
aT(a,b,c,d){var s=b>=0?a[2]:a[0],r=c>=0?a[3]:a[1]
return b*s+c*r+d},
U(a,b,c,d){var s,r
if(isNaN(a)||a<=b-d)return b
if(a>=c-d)return c
s=B.c.aC(a)+d
if(s<b)r=b
else r=s>c?c:s
return r},
T(a,b,c,d){var s,r
if(isNaN(a)||a<=b-d)return b
if(a>=c-d)return c
s=B.c.aA(a)+d
if(s<b)r=b
else r=s>c?c:s
return r},
bL(a,b,c,d,e,f,g,h,a0,a1){var s,r,q,p,o,n,m,l,k,j,i=a.z
if((i&8)!==0){a0.$flags&2&&A.c(a0)
i=a0.length
if(!(a1>=0&&a1<i))return A.a(a0,a1)
a0[a1]=c
s=a1+1
if(!(s<i))return A.a(a0,s)
a0[s]=d
s=a1+2
if(!(s<i))return A.a(a0,s)
a0[s]=e
s=a1+3
if(!(s<i))return A.a(a0,s)
a0[s]=f
s=a1+4
if(!(s<i))return A.a(a0,s)
a0[s]=g
s=a1+5
if(!(s<i))return A.a(a0,s)
a0[s]=h
return}if((i&2)!==0){a.dn(b)
r=a.as
q=a.at
a0.$flags&2&&A.c(a0)
i=a0.length
if(!(a1>=0&&a1<i))return A.a(a0,a1)
a0[a1]=c
s=a1+1
if(!(s<i))return A.a(a0,s)
a0[s]=d
s=a1+2
if(!(s<i))return A.a(a0,s)
a0[s]=e
s=a1+3
if(!(s<i))return A.a(a0,s)
a0[s]=f
s=a1+4
if(!(s<i))return A.a(a0,s)
a0[s]=g+c*r+e*q
s=a1+5
if(!(s<i))return A.a(a0,s)
a0[s]=h+d*r+f*q
return}p=a.ep(b)
o=p[0]
n=p[1]
m=p[2]
l=p[3]
k=p[4]
j=p[5]
a0.$flags&2&&A.c(a0)
i=a0.length
if(!(a1>=0&&a1<i))return A.a(a0,a1)
a0[a1]=c*o+e*n
s=a1+1
if(!(s<i))return A.a(a0,s)
a0[s]=d*o+f*n
s=a1+2
if(!(s<i))return A.a(a0,s)
a0[s]=c*m+e*l
s=a1+3
if(!(s<i))return A.a(a0,s)
a0[s]=d*m+f*l
s=a1+4
if(!(s<i))return A.a(a0,s)
a0[s]=c*k+e*j+g
s=a1+5
if(!(s<i))return A.a(a0,s)
a0[s]=d*k+f*j+h},
rF(a,b,c,d,e,f,g,h,a0,a1){var s,r,q,p,o,n,m,l,k,j=a0.aL,i=a0.hS
for(s=a.fr,r=j!=null,q=0;s!=null;s=s.fr,q=l){if(r){p=j.b
o=s.dx
if(!(o<p.length))return A.a(p,o)
o=p[o]===j.c
p=o}else p=!1
if(p){n=s.dx*6
m=j.a
p=m.length
if(!(n<p))return A.a(m,n)
c=m[n]
o=n+1
if(!(o<p))return A.a(m,o)
d=m[o]
o=n+2
if(!(o<p))return A.a(m,o)
e=m[o]
o=n+3
if(!(o<p))return A.a(m,o)
f=m[o]
o=n+4
if(!(o<p))return A.a(m,o)
g=m[o]
o=n+5
if(!(o<p))return A.a(m,o)
h=m[o]
break}if(q===i.length)B.a.n(i,null)
l=q+1
B.a.j(i,q,s)}while(q>0){--q
if(!(q<i.length))return A.a(i,q)
p=i[q]
p.toString
B.a.j(i,q,null)
A.bL(p.a,b,c,d,e,f,g,h,a1,0)
c=a1[0]
d=a1[1]
e=a1[2]
f=a1[3]
g=a1[4]
h=a1[5]
if(r){p=p.dx
n=p*6
m=j.a
m.$flags&2&&A.c(m)
o=m.length
if(!(n<o))return A.a(m,n)
m[n]=c
k=n+1
if(!(k<o))return A.a(m,k)
m[k]=d
k=n+2
if(!(k<o))return A.a(m,k)
m[k]=e
k=n+3
if(!(k<o))return A.a(m,k)
m[k]=f
k=n+4
if(!(k<o))return A.a(m,k)
m[k]=g
k=n+5
if(!(k<o))return A.a(m,k)
m[k]=h
k=j.b
o=j.c
k.$flags&2&&A.c(k)
if(!(p<k.length))return A.a(k,p)
k[p]=o}}A.bL(a.a,b,c,d,e,f,g,h,a1,0)},
bM(o5,o6,o7,o8,o9,p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,q0,q1,q2,q3,q4,q5,q6,q7,q8,q9,r0,r1,r2,r3,r4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1,o2,o3,o4=null
if(!o5.d4(o6))return
g=q6?o8:o4
f=r1?255:o5.i5(o6,o7)
e=q8?o5.cb(o6):255
if(f===0||e===0)return
d=r3&&!r1&&!r0?o5.ch:o4
if(d!=null){c=d.hQ(o6).a
b=c[0]
a=c[1]
a0=c[2]
a1=c[3]
a2=A.az((a1>>>24)*A.az(f*e))
if(a2>0){a3=q3.aF
if(o5.aN(o6,a3,q3.aG)){a4=a0*Math.sqrt(p6*p6+p7*p7)
a5=a0*Math.sqrt(p8*p8+p9*p9)
a6=B.c.aA(B.c.B(a4*3,0,512))
a7=B.c.aA(B.c.B(a5*3,0,512))
a8=A.U(A.aU(a3,p6,p8,q0),p2,p4,-1)
a9=A.U(A.aV(a3,p7,p9,q1),p3,p5,-1)
b0=A.T(A.aS(a3,p6,p8,q0),p2,p4,1)
b1=A.T(A.aT(a3,p7,p9,q1),p3,p5,1)
if(a8<b0&&a9<b1){b2=Math.max(0,a8-a6)
b3=Math.max(0,a9-a7)
b4=b0+a6
b5=b1+a7
b6=b4-b2
b7=b5-b3
if(b6>0&&b7>0&&b6*b7<=16777216){c=b6*b7
b8=q3.aY(q4*2+1,c)
if(q6)A.bO(b8,c)
else A.bG(b8.gu(),c)
A.bM(o5,o6,255,b8,b2,b3,b6,b2,b3,b4,b5,p6,p7,p8,p9,q0+(p6*b+p8*a),q1+(p7*b+p9*a),o4,q3,q4+1,q5,q6,0,!0,!0,!0,!1,r2,!1,r4)
b9=a1>>>16&255
c0=a1>>>8&255
c1=a1&255
c2=b8.gu()
for(c3=c2.$flags|0,c4=c2.length,c5=0;c5<c;++c5){if(!(c5<c4))return A.a(c2,c5)
c6=c2[c5]>>>24
if(c6===0)continue
c7=c6*a2+128
c8=c7+(c7>>>8)>>>8
if(c8===0){c3&2&&A.c(c2)
c2[c5]=0}else{c7=b9*c8+128
c9=c0*c8+128
d0=c1*c8+128
c3&2&&A.c(c2)
c2[c5]=(c8<<24|c7+(c7>>>8)>>>8<<16|c9+(c9>>>8)>>>8<<8|d0+(d0>>>8)>>>8)>>>0}}if(!(a4>0||a5>0)||A.oF(A.ni(b6,b7,b8,b6),a4,a5,Math.max(b6,p4),Math.max(b7,p5),q3.geO(),q3.hX,q6,q3.hY)){if(q3.r&&o8===q3.y)q3.aE()
A.of(o8,o9,p0,p1,b8,b2,b3,b6,a8,a9,b0,b1,q2,q7===0?o5.as:q7)}}}}}if(d.w)return
A.bM(o5,o6,o7,o8,o9,p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,q0,q1,q2,q3,q4,q5,q6,q7,q8,q9,r0,r1,r2,!1,r4)
return}d1=r4&&!r1?o5.ay:o4
if(d1!=null){d2=d1.eJ(o6)
d3=d2.a*Math.sqrt(p6*p6+p7*p7)
d4=d2.b*Math.sqrt(p8*p8+p9*p9)
if(d3>0||d4>0){a3=q3.aF
if(!o5.aN(o6,a3,q3.aG))return
a8=A.U(A.aU(a3,p6,p8,q0),p2,p4,-1)
a9=A.U(A.aV(a3,p7,p9,q1),p3,p5,-1)
b0=A.T(A.aS(a3,p6,p8,q0),p2,p4,1)
b1=A.T(A.aT(a3,p7,p9,q1),p3,p5,1)
if(a8>=b0||a9>=b1)return
a6=B.c.aA(B.c.B(d3*3,0,512))
a7=B.c.aA(B.c.B(d4*3,0,512))
b2=Math.max(0,a8-a6)
b3=Math.max(0,a9-a7)
b4=b0+a6
b5=b1+a7
b6=b4-b2
b7=b5-b3
if(b6>0&&b7>0&&b6*b7<=16777216){c=b6*b7
d5=q3.aY(q4*2,c)
if(q6)A.bO(d5,c)
else A.bG(d5.gu(),c)
A.bM(o5,o6,o7,d5,b2,b3,b6,b2,b3,b4,b5,p6,p7,p8,p9,q0,q1,o4,q3,q4+1,q5,q6,0,q8,!0,r0,r1,r2,!1,!1)
if(A.oF(A.ni(b6,b7,d5,b6),d3,d4,Math.max(b6,p4),Math.max(b7,p5),q3.geO(),q3.hX,q6,q3.hY)){if(q3.r&&o8===q3.y)q3.aE()
A.of(o8,o9,p0,p1,d5,b2,b3,b6,a8,a9,b0,b1,q2,q7===0?o5.as:q7)}return}}}if(!r1)c=r0&&f===255&&e===255
else c=!0
d6=c?o4:o5.at
if(d6!=null){a3=q3.aF
if(!o5.aN(o6,a3,q3.aG))return
c=p2-65537
c3=p4+65537
d7=A.U(A.aU(a3,p6,p8,q0),c,c3,-1)
c4=p3-65537
d8=p5+65537
d9=A.U(A.aV(a3,p7,p9,q1),c4,d8,-1)
e0=A.T(A.aS(a3,p6,p8,q0),c,c3,1)
e1=A.T(A.aT(a3,p7,p9,q1),c4,d8,1)
e2=Math.max(d7,p2)
e3=Math.max(d9,p3)
e4=Math.min(e0,p4)
e5=Math.min(e1,p5)
if(e2>=e4||e3>=e5)return
c=d6.a
c3=d6.b
e6=p6*c+p8*c3
e7=p7*c+p9*c3
b=isFinite(e6)?B.c.B(e6,-65537,65537):0
a=isFinite(e7)?B.c.B(e7,-65537,65537):0
e8=B.c.R(b*256)
e9=B.c.R(a*256)
c=-e8
f0=B.b.bN(B.b.J(c,8),32)
c3=-e9
f1=B.b.bN(B.b.J(c3,8),32)
f2=c&255
f3=c3&255
f4=Math.min(e2,e2+f0)
f5=Math.min(e3,e3+f1)
c=f2===0?0:1
f6=Math.max(e4,e4+f0+c)
c=f3===0?0:1
f7=Math.max(e5,e5+f1+c)
f8=Math.min(e2,Math.max(d7,f4))
f9=Math.min(e3,Math.max(d9,f5))
g0=Math.max(e4,Math.min(e0,f6))
g1=Math.max(e5,Math.min(e1,f7))
if(g0-f8>65535){f8=Math.max(f8,e4-65535)
g0=Math.min(g0,f8+65535)}if(g1-f9>65535){f9=Math.max(f9,e5-65535)
g1=Math.min(g1,f9+65535)}if(f8>=0&&g0>65535)g0=65535
if(f9>=0&&g1>65535)g1=65535
if((g0-f8)*(g1-f9)>16777216){g1=e5
g0=e4
f9=e3
f8=e2}s=f8<0?-f8:0
r=f9<0?-f9:0
q=f8+s
p=f9+r
o=g0+s
n=g1+r
m=q9&&q2==null&&s===0&&r===0&&f8===e2&&f9===e3&&g0===e4&&g1===e5
g2=o-q
g3=n-p
l=m?o8:q3.aY(q4*2,g2*g3)
k=m?o9:q
j=m?p0:p
g4=m?o9:f8
g5=m?p0:f9
i=m?p1:g2
if(!m){c=g2*g3
if(q3.a.b)A.bO(l,c)
else A.bG(l.gu(),c)}h=q3.aL
q3.aL=null
try{c=m?q4:q4+1
c3=m?q6:q3.a.b
A.bM(o5,o6,255,l,k,j,i,q,p,o,n,p6,p7,p8,p9,q0+s,q1+r,o4,q3,c,q5,c3,0,!1,!1,!1,!0,!0,!0,!0)}finally{q3.aL=h}g6=A.az(f*e)
if(!r0)g7=e8===0&&e9===0
else g7=!0
c=!1
if(!g7)if(q2==null)if(q7===0)if(g!=null)if(i===g2)if(g4===f8)if(g5===f9)c=(!m||g6===255)&&A.u7(g,(e3-p0)*p1+e2-o9,p1,l,g2,g3,e2-f8,e3-f9,e4-e2,e5-e3,f0,f1,f2,f3,(255-d6.e0(16)<<16|255-d6.e0(8)<<8|255-d6.e0(0))>>>0,g6)
if(c)return
A.tG(d6.c,g6,q7,l.gu(),g4,g5,i,new A.bv([f8,f9,g0,g1]),o8.gu(),o9,p0,p1,new A.bv([e2,e3,e4,e5]),f0,f1,f2,f3,m,g7,q2)
return}g8=r2?o5.ax:o4
if(g8==null)g9=o4
else{h0=g8.a.k(o6)
c=g8.b.k(o6)
if(0>=c.length)return A.a(c,0)
c=A.ci(c[0])
c3=h0.length
if(0>=c3)return A.a(h0,0)
c4=A.ci(h0[0])
if(1>=c3)return A.a(h0,1)
d8=A.ci(h0[1])
if(2>=c3)return A.a(h0,2)
g9=(c<<24|c4<<16|d8<<8|A.ci(h0[2]))>>>0}a1=r0&&g9!=null&&g9>>>24===255?o4:g9
if(e!==255||a1!=null){c=a1==null
g6=c?e:A.az((a1>>>24)*e)
if(g6===0)return
a3=q3.aF
if(!o5.aN(o6,a3,q3.aG))return
e2=A.U(A.aU(a3,p6,p8,q0),p2,p4,-1)
e3=A.U(A.aV(a3,p7,p9,q1),p3,p5,-1)
e4=A.T(A.aS(a3,p6,p8,q0),p2,p4,1)
e5=A.T(A.aT(a3,p7,p9,q1),p3,p5,1)
g2=e4-e2
g3=e5-e3
if(g2<=0||g3<=0)return
c3=g2*g3
l=q3.aY(q4*2,c3)
if(q6)A.bO(l,c3)
else A.bG(l.gu(),c3)
A.bM(o5,o6,o7,l,e2,e3,g2,e2,e3,e4,e5,p6,p7,p8,p9,q0,q1,q2,q3,q4+1,q5,q6,0,!1,!1,r0,!1,!1,!0,!0)
h1=l.gu()
h2=o8.gu()
h3=(e3-p0)*p1+e2-o9
for(c3=h2.length,c4=q7===0,d8=h1.length,h4=h2.$flags|0,h5=0;h5<g3;++h5,h3+=p1)for(h6=h5*g2,h7=0;h7<g2;++h7){h8=h6+h7
if(!(h8>=0&&h8<d8))return A.a(h1,h8)
h9=h1[h8]
if(h9===0)continue
if(c)i0=A.P(h9,g6)
else{c7=(h9>>>24)*g6+128
i0=A.P((a1&16777215|4278190080)>>>0,B.b.J(c7+B.b.J(c7,8),8))}c5=h3+h7
if(c4){if(!(c5>=0&&c5<c3))return A.a(h2,c5)
h8=A.y(i0,h2[c5])}else{if(!(c5>=0&&c5<c3))return A.a(h2,c5)
h8=A.b9(i0,h2[c5],q7)}h4&2&&A.c(h2)
if(!(c5>=0&&c5<c3))return A.a(h2,c5)
h2[c5]=h8}return}if((o5.gaO()&8)!==0){i1=o5.fr
i2=q3.ha(q4)
if(i1==null)A.bL(o5.a,o6,p6,p7,p8,p9,q0,q1,i2,0)
else A.rF(o5,o6,p6,p7,p8,p9,q0,q1,q3,i2)
i3=i2[0]
i4=i2[1]
i5=i2[2]
i6=i2[3]
i7=i2[4]
i8=i2[5]}else{i8=q1
i7=q0
i6=p9
i5=p8
i4=p7
i3=p6}i9=q5&&(o5.gaO()&2)===0
j0=o5.Q
c=j0!=null
if(c&&o5.geg()){j1=i9&&o5.glb()
j2=j1?q3.h2(o5,i3,i4,i5,i6,i7,i8,p2,p3,p4,p5):o4
if(j2==null){j3=A.bF(q3.e9,q4)
A.tk(j0,o6,i3,i4,i5,i6,i7,i8,p2,p3,p4,p5,j3,q3)
if(j1)q3.dG(o5,i3,i4,i5,i6,i7,i8,p2,p3,p4,p5,j3)}else j3=j2
if(j3.b===0)return
if(q2!=null){j4=A.bF(q3.ea,q4)
A.h3(j3,q2,j4)
if(j4.b===0)return
j5=j4}else j5=j3
j6=Math.max(p2,j5.c)
j7=Math.max(p3,j5.d)
j8=Math.min(p4,j5.e)
j9=Math.min(p5,j5.f)
if(j6>=j8||j7>=j9)return}else{j9=p5
j8=p4
j7=p3
j6=p2
j5=q2}k0=o5.b
k1=o5.f
k2=o5.r
c3=k0==null
k3=!1
if(c3)if(k2==null){if(k1!=null)c4=!(Math.abs(i4)<1e-9&&Math.abs(i5)<1e-9)
else c4=k3
k3=c4}k4=!k3&&j5!=null&&c&&o5.geg()&&o5.ju(o6)
if(k4){g2=j8-j6
c=g2*(j9-j7)
k5=q3.aY(q4*2,c)
if(q6)A.bO(k5,c)
else A.bG(k5.gu(),c)
k6=o4
k7=g2
j=j7
k=j6
k8=0}else{k6=j5
k8=q7
k7=p1
j=p0
k=o9
k5=o8}if(!c3)A.mn(k0,o6,f,k5,k,j,k7,j6,j7,j8,j9,i3,i4,i5,i6,i7,i8,k6,q3,q4+1,i9,q6,k8)
if(k2!=null)A.ow(k2,f,k5,k,j,k7,j6,j7,j8,j9,i3,i4,i5,i6,i7,i8,k6,q3,q6,k8)
if(k1!=null){k9=o5.hE(o6)
c=k1.c
c===$&&A.F()
c3=k1.d
c3===$&&A.F()
l0=k1.gei()
c4=Math.abs(i4)<1e-9&&Math.abs(i5)<1e-9
l1=q3.aF
if(c4){if(l0)l2=k1.aN(k9,l1,q3.aG)
else{l1.$flags&2&&A.c(l1)
l1[0]=0
l1[1]=0
l1[2]=c
l1[3]=c3
l2=!0}if(l2){l3=l0?1:0
c=-l3
l4=A.U(A.aU(l1,i3,i5,i7),j6,j8,c)
l5=A.T(A.aS(l1,i3,i5,i7),j6,j8,l3)
l6=A.U(A.aV(l1,i4,i6,i8),j7,j9,c)
l7=A.T(A.aT(l1,i4,i6,i8),j7,j9,l3)
if(l4<l5&&l6<l7)if(!l0)A.hJ(k1,k9,f,k5,k,j,k7,l4,l6,l5,l7,i3,i4,i5,i6,i7,i8,k6,q3,q4+1,i9,q6)
else{b6=l5-l4
b7=l7-l6
l8=k4?q4+1:q4
c=b6*b7
l9=q3.aY(l8*2,c)
if(q6)A.bO(l9,c)
else A.bG(l9.gu(),c)
A.hJ(k1,k9,255,l9,l4,l6,b6,l4,l6,l5,l7,i3,i4,i5,i6,i7,i8,o4,q3,l8+1,i9,q6)
if(k6!=null){m0=l9.gu()
h2=k5.gu()
m1=k6.b*2
m2=k6.a.gu()
for(c=h2.length,c3=k8===0,c4=f!==255,d8=m0.length,h4=m2.length,h6=h2.$flags|0,m3=0;m3<m1;m3+=2){if(!(m3<h4))return A.a(m2,m3)
m4=m2[m3]
h8=m3+1
if(!(h8<h4))return A.a(m2,h8)
m5=m2[h8]
h5=m4>>>16
if(h5<l6||h5>=l7)continue
h7=m4&65535
m6=h7<l4?l4:h7
m7=h7+(m5>>>8)
if(m7>l5)m7=l5
if(m6>=m7)continue
m8=(m5&255)+1
m9=(h5-l6)*b6-l4
n0=(h5-j)*k7-k
for(h8=m8===256,n1=m6;n1<m7;++n1){n2=m9+n1
if(!(n2>=0&&n2<d8))return A.a(m0,n2)
h9=m0[n2]
if(h9===0)continue
n3=h8?h9:A.af(h9,m8)
if(c4)n3=A.P(n3,f)
if(n3===0)continue
c5=n0+n1
if(c3){if(!(c5>=0&&c5<c))return A.a(h2,c5)
n2=A.y(n3,h2[c5])}else{if(!(c5>=0&&c5<c))return A.a(h2,c5)
n2=A.b9(n3,h2[c5],k8)}h6&2&&A.c(h2)
if(!(c5>=0&&c5<c))return A.a(h2,c5)
h2[c5]=n2}}}else if(!q6||!A.u3(k5,(l6-j)*k7+(l4-k),k7,l9,b6,b7,k8,f))A.m6(k5.gu(),l4-k,l6-j,k7,l9.gu(),0,0,b6,b6,b7,k8,f)}}}else if(k1.ii(k9,l1,q3.aG,!1)){c4=l1[0]
if(c4>=0&&l1[1]>=0&&l1[2]<=c&&l1[3]<=c3&&!l0){n4=A.U(A.aU(l1,i3,i5,i7),j6,j8,-1)
n5=A.U(A.aV(l1,i4,i6,i8),j7,j9,-1)
n6=A.T(A.aS(l1,i3,i5,i7),j6,j8,1)
n7=A.T(A.aT(l1,i4,i6,i8),j7,j9,1)
if(n4<n6&&n5<n7)A.hJ(k1,k9,f,k5,k,j,k7,n4,n5,n6,n7,i3,i4,i5,i6,i7,i8,k6,q3,q4+1,i9,q6)}else{if(c4<0){l1.$flags&2&&A.c(l1)
l1[0]=0}if(l1[1]<0){l1.$flags&2&&A.c(l1)
l1[1]=0}if(l1[2]>c){l1.$flags&2&&A.c(l1)
l1[2]=c}if(l1[3]>c3){l1.$flags&2&&A.c(l1)
l1[3]=c3}if(l1[0]<l1[2]&&l1[1]<l1[3]){n4=A.U(A.aU(l1,i3,i5,i7),j6,j8,-1)
n5=A.U(A.aV(l1,i4,i6,i8),j7,j9,-1)
n6=A.T(A.aS(l1,i3,i5,i7),j6,j8,1)
n7=A.T(A.aT(l1,i4,i6,i8),j7,j9,1)
if(n4<n6&&n5<n7){b6=n6-n4
l8=k4?q4+1:q4
c4=b6*(n7-n5)
l9=q3.aY(l8*2,c4)
if(q6)A.bO(l9,c4)
else A.bG(l9.gu(),c4)
n8=l0?255:f
n9=l0?f:255
A.hJ(k1,k9,n8,l9,n4,n5,b6,n4,n5,n6,n7,i3,i4,i5,i6,i7,i8,o4,q3,l8+1,i9,q6)
c4=q3.gcu()
c4.p(0)
c4.aa(!0)
c4.t(i7,i8)
d8=i3*c
c=i4*c
c4.t(d8+i7,c+i8)
h4=i5*c3
c3=i6*c3
c4.t(d8+h4+i7,c+c3+i8)
c4.t(h4+i7,c3+i8)
c4.a7()
q3.a.bp(q3.gcu(),!1,q3.gdf(),n4,n5,n6,n7)
o0=q3.gdf()
if(k6!=null){A.h3(q3.gdf(),k6,q3.gbD())
o0=q3.gbD()}m1=o0.b*2
m2=o0.a.gu()
m0=l9.gu()
h2=k5.gu()
for(c=m0.length,c3=h2.length,c4=k8===0,d8=n9!==255,h4=m2.length,h6=h2.$flags|0,m3=0;m3<m1;m3+=2){if(!(m3<h4))return A.a(m2,m3)
m4=m2[m3]
h8=m3+1
if(!(h8<h4))return A.a(m2,h8)
m5=m2[h8]
h5=m4>>>16
h7=m4&65535
o1=m5>>>8
m8=(m5&255)+1
m9=(h5-n5)*b6+(h7-n4)
n0=(h5-j)*k7+(h7-k)
for(h8=m8===256,o2=0;o2<o1;++o2){n2=m9+o2
if(!(n2>=0&&n2<c))return A.a(m0,n2)
h9=m0[n2]
if(h9!==0){n3=h8?h9:A.af(h9,m8)
if(d8)n3=A.P(n3,n9)
if(n3===0)continue
c5=n0+o2
if(c4){if(!(c5>=0&&c5<c3))return A.a(h2,c5)
n2=A.y(n3,h2[c5])}else{if(!(c5>=0&&c5<c3))return A.a(h2,c5)
n2=A.b9(n3,h2[c5],k8)}h6&2&&A.c(h2)
if(!(c5>=0&&c5<c3))return A.a(h2,c5)
h2[c5]=n2}}}}}}}}if(k4){m2=j5.a.gu()
m1=j5.b*2
o3=k5.gu()
h2=o8.gu()
for(c=h2.length,c3=q7===0,c4=o3.length,d8=m2.length,h4=h2.$flags|0,m3=0;m3<m1;m3+=2){if(!(m3<d8))return A.a(m2,m3)
m4=m2[m3]
h6=m3+1
if(!(h6<d8))return A.a(m2,h6)
m5=m2[h6]
h5=m4>>>16
h7=m4&65535
o1=m5>>>8
m8=(m5&255)+1
m9=(h5-j)*k7+(h7-k)
n0=(h5-p0)*p1+(h7-o9)
for(h6=m8===256,o2=0;o2<o1;++o2){h8=m9+o2
if(!(h8>=0&&h8<c4))return A.a(o3,h8)
h9=o3[h8]
if(h9===0)continue
n3=h6?h9:A.af(h9,m8)
c5=n0+o2
if(c3){if(!(c5>=0&&c5<c))return A.a(h2,c5)
h8=A.y(n3,h2[c5])}else{if(!(c5>=0&&c5<c))return A.a(h2,c5)
h8=A.b9(n3,h2[c5],q7)}h4&2&&A.c(h2)
if(!(c5>=0&&c5<c))return A.a(h2,c5)
h2[c5]=h8}}}},
mj(a){var s
if(a<=0.000001)return 0.25
s=0.25/a
if(s<0.005)return 0.005
return s<1.5?s:1.5},
tk(a,b,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=b1.cP
if(c==null)c=b1.cP=A.bE(32,512)
s=A.mj(Math.max(Math.sqrt(a0*a0+a1*a1),Math.sqrt(a2*a2+a3*a3)))
r=b1.cQ
if(r==null)r=b1.cQ=A.bE(32,512)
q=new A.kG(r,c,b,s*s,a0,a1,a2,a3,a4,a5,b1,a6,a7,a8,a9,s)
if(a.length===1&&B.a.gap(a).gcJ())q.$2(B.a.gap(a),b0)
else{p=b1.bJ
o=A.bF(p,0)
n=A.bF(p,1)
m=A.bF(p,2)
for(p=a.length,l=a8-a6,k=!1,j=0;j<a.length;a.length===p||(0,A.a6)(a),++j){i=a[j]
h=i.b
if(h==="n")continue
switch(h){case"s":h=3
break
case"i":h=4
break
case"f":h=5
break
default:h=2
break}q.$2(i,o)
g=i.c.k(b)
if(0>=g.length)return A.a(g,0)
f=B.b.B(B.c.R(A.od(g[0])*2.56),0,256)
if(f!==256)o.iq(f)
g=i.d
if(!g)e=!k&&h===3
else e=!0
if(e){if(m.b===0)for(d=a7;d<a9;++d)m.c_(d,a6,l,256)
if(g){o.bw(n)
A.eE(m,n,o,3)}}g=!k
if(g&&h!==3)b0.bw(o)
else if(g)A.eE(m,o,b0,h)
else{b0.bw(n)
A.eE(n,o,b0,h)}k=!0}}},
rL(a,b,c,d,e){var s,r,q,p
for(s=a.r,r=a.e,q=r.$flags|0,p=0;p<s;++p){q&2&&A.c(r)
if(!(p<r.length))return A.a(r,p)
r[p]=1}A.oJ(a,Math.abs(b),2,2,4,c,d,e)},
mn(b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=b1.c,b0=a9.z
if((b0&32)!==0)s=b3
else{r=a9.e.k(b2)
if(0>=r.length)return A.a(r,0)
s=B.b.B(B.c.R(b3*A.aK(r[0])/100),0,255)}if(s===0)return
if((b0&8)===0){q=c9.ha(d0)
A.bL(a9,b2,c2,c3,c4,c5,c6,c7,q,0)
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=q[4]
k=q[5]}else{k=c7
l=c6
m=c5
n=c4
o=c3
p=c2}j=d1&&(b0&1)!==0
i=b1.gd8()
for(b0=J.z(i),h=b0.gm(i)-1,r=d0+1;h>=0;--h){g=b0.h(i,h)
if(g instanceof A.M)A.mn(g,b2,s,b4,b5,b6,b7,b8,b9,c0,c1,p,o,n,m,l,k,c8,c9,r,j,d2,d3)
else if(g instanceof A.bI){f=g.hK(b2)
if(f>0){e=g.c.k(b2)
if(0>=e.length)return A.a(e,0)
d=e[0]
c=g.x
b=j&&g.gP()
for(a=f-1,e=g.a,a0=g.r===1,a1=a;a1>=0;--a1){a2=g.hJ(b2,s,a1,f)
if(a2===0)continue
g.ih(b2,(a0?a1:a-a1)+d,c)
a3=c[0]
a4=c[1]
a5=c[2]
a6=c[3]
a7=c[4]
a8=c[5]
A.mn(e,b2,a2,b4,b5,b6,b7,b8,b9,c0,c1,p*a3+n*a4,o*a3+m*a4,p*a5+n*a6,o*a5+m*a6,p*a7+n*a8+l,o*a7+m*a8+k,c8,c9,r,b,d2,d3)}}}else if(g instanceof A.an)A.ox(g,b2,s,b4,b5,b6,b7,b8,b9,c0,c1,p,o,n,m,l,k,c8,c9,j,d2,d3)}},
ow(e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8
if(f0<=0)return
s=e9.glt()
if(s==null)return
r=e9.ghP()
q=e9.ghO()
if(r<=0||q<=0)return
p=f9*g2-g0*g1
if(!isFinite(p)||Math.abs(p)<1e-12)return
o=s.glq().a
n=o[2]
m=o[1]
if(n<=m||o[0]<=o[3])return
l=s.a
k=r/l
j=s.b
i=q/j
h=(m>0?m-1:0)*k
m=o[3]
g=(m>0?m-1:0)*i
f=(n<l?n+1:l)*k
o=o[0]
e=(o<j?o+1:j)*i
o=f9*h
n=g1*g
d=o+n+g3
m=g0*h
c=g2*g
b=m+c+g4
a=f9*f
a0=a+n+g3
n=g0*f
a1=n+c+g4
c=g1*e
a2=a+c+g3
a=g2*e
a3=n+a+g4
a4=o+c+g3
a5=m+a+g4
a6=a0<d?a0:d
a7=a0>d?a0:d
if(a2<a6)a6=a2
if(a2>a7)a7=a2
if(a4<a6)a6=a4
if(a4>a7)a7=a4
a8=a1<b?a1:b
a9=a1>b?a1:b
if(a3<a8)a8=a3
if(a3>a9)a9=a3
if(a5<a8)a8=a5
if(a5>a9)a9=a5
b0=A.U(a6,f5,f7,0)
b1=A.U(a8,f6,f8,0)
b2=A.T(a7,f5,f7,0)
b3=A.T(a9,f6,f8,0)
if(b0>=b2||b1>=b3)return
b4=g6.gaQ()
b4.p(0)
b4.aa(!0)
b4.t(d,b)
b4.t(a0,a1)
b4.t(a2,a3)
b4.t(a4,a5)
b4.a7()
g6.a.bp(b4,!1,g6.gbb(),b0,b1,b2,b3)
b5=g6.gbb()
if(g5!=null){A.h3(b5,g5,g6.gbD())
b5=g6.gbD()}if(b5.b===0)return
if(g6.r&&f1===g6.y)g6.aE()
b6=1/p
b7=g2*b6
b8=-g0*b6
b9=-g1*b6
c0=f9*b6
c1=l/r
c2=j/q
c3=b7*c1
c4=b8*c2
c5=b9*c1
c6=c0*c2
c7=-(b7*g3+b9*g4)*c1
c8=-(b8*g3+c0*g4)*c2
o=A.qz(new A.hR(c3,c4,c5,c6,c7,c8))
c9=new A.iF(s,B.an,B.an,B.aI,o)
if(o<0.5){o=c9.r=c9.f=s.lp(o)
c9.w=0
n=o}else{c9.r=c9.f=s
c9.w=0
n=s
o=n}c9.x=o.a/l
c9.y=o.b/j
c9.z=n.a/l
c9.Q=n.b/j
d0=f1.gu()
d1=b5.a.gu()
for(o=d0.length,n=g8===0,m=d1.length,l=f0===255,j=d0.$flags|0,d2=0;d2<b5.b*2;d2+=2){if(!(d2<m))return A.a(d1,d2)
d3=d1[d2]
c=d2+1
if(!(c<m))return A.a(d1,c)
d4=d1[c]
d5=d3>>>16&65535
d6=d3&65535
d7=(d4&255)+1
d8=(d5-f3)*f4-f2
d9=d5+0.5
c=d6+0.5
e0=c3*c+c5*d9+c7
e1=c4*c+c6*d9+c8
e2=d6+(d4>>>8)
if(n)if(d7===256&&l)for(e3=d6;e3<e2;++e3){e4=c9.bP(e0,e1)
if(e4!==0){c=d8+e3
if(e4>>>24===255)a=e4
else{if(!(c>=0&&c<o))return A.a(d0,c)
a=A.y(e4,d0[c])}j&2&&A.c(d0)
if(!(c>=0&&c<o))return A.a(d0,c)
d0[c]=a}e0+=c3
e1+=c4}else{e5=B.b.J(f0*d7+128,8)
if(e5===0)continue
for(c=e5===255,e3=d6;e3<e2;++e3){e6=c9.bP(e0,e1)
if(e6!==0){e4=c?e6:A.P(e6,e5)
if(e4!==0){a=d8+e3
if(!(a>=0&&a<o))return A.a(d0,a)
e7=A.y(e4,d0[a])
j&2&&A.c(d0)
d0[a]=e7}}e0+=c3
e1+=c4}}else{e5=d7===256?f0:B.b.J(f0*d7+128,8)
if(e5===0)continue
for(c=e5===255,e3=d6;e3<e2;++e3){e6=c9.bP(e0,e1)
if(e6!==0){e4=c?e6:A.P(e6,e5)
if(e4!==0){e8=d8+e3
if(!(e8>=0&&e8<o))return A.a(d0,e8)
a=A.b9(e4,d0[e8],g8)
j&2&&A.c(d0)
d0[e8]=a}}e0+=c3
e1+=c4}}}},
ox(f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9=null,f0=f1.c.k(f2)
if(0>=f0.length)return A.a(f0,0)
s=B.b.B(B.c.R(f3*A.aK(f0[0])/100),0,255)
if(s===0)return
f0=g8==null
r=f0&&f1.w==null&&h2===0
q=!1
if(f0){p=f1.w
if(p!=null){if(!p.geh())if(h2===0)p=$.t!=null
else p=q
else p=q
q=p}}if(g9.r)o=(r||q)&&h1&&f4===g9.y&&f5===0&&f6===0&&f8>=0&&f9>=0&&g0<=g9.Q&&g1<=g9.as
else o=!1
n=!o&&h0&&f1.gej()
f1.gej()
if(n)m=g9.h2(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1)
else m=e9
if(m==null){p=f1.f
if((p&1)===0){if((p&64)===0)f1.dt()
p=(f1.f&256)!==0}else p=!1
if(p){if(g9.r&&f4===g9.y)g9.aE()
l=g9.aF
if(!f1.aM(f2,l,g9.aG))return
k=A.U(A.aU(l,g2,g4,g6),f8,g0,-2)
j=A.U(A.aV(l,g3,g5,g7),f9,g1,-2)
i=A.T(A.aS(l,g2,g4,g6),f8,g0,2)
h=A.T(A.aT(l,g3,g5,g7),f9,g1,2)
if(k>=i||j>=h)return
m=g9.gbb()
if(f1.gaq()===1)A.dP(f1.bv(0),f2,g2,g3,g4,g5,g6,g7,k,j,i,h,(f1.f&2)!==0,m,g9,0)
else{p=f1.a
p=t.j.b(p)?t.u.a(p):A.i([t.t.a(p)],t.o)
A.ml(p,0,f1.gaq(),f2,g2,g3,g4,g5,g6,g7,k,j,i,h,(f1.f&2)!==0,m,g9,0)}}else{g=o&&!n
if(g9.r&&!g&&f4===g9.y)g9.aE()
if(r&&h1&&!n){f=f1.geM()
if(f!=null){l=g9.aF
if(!f1.aM(f2,l,g9.aG))return
e=A.U(A.aU(l,g2,g4,g6),f8,g0,-2)
d=A.U(A.aV(l,g3,g5,g7),f9,g1,-2)
c=A.T(A.aS(l,g2,g4,g6),f8,g0,2)
b=A.T(A.aT(l,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
a=g9.dM(f,f2)
if(a.r===0)return
a0=A.dQ(f1,f2,s)
p=f1.f&2
if(g?g9.hf(a,g2,g3,g4,g5,g6,g7,p!==0,e,d,c,b,a0):g9.a.lA(a,g2,g3,g4,g5,g6,g7,p!==0,e,d,c,b,f4,f5,f6,f7,a0))return
if(g)g9.aE()}}a1=f1.gkT()
p=!1
if(a1!=null)if(r)if(h1)p=!n
if(p){p=a1.c
a2=p.k(f2)
a3=a2.length/6|0
if(a3>=1&&a3<=128&&f1.aM(f2,g9.aF,g9.aG)){l=g9.aF
e=A.U(A.aU(l,g2,g4,g6),f8,g0,-2)
d=A.U(A.aV(l,g3,g5,g7),f9,g1,-2)
c=A.T(A.aS(l,g2,g4,g6),f8,g0,2)
b=A.T(A.aT(l,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
a4=a1.d
a5=a1.e
a6=a5.length
if(a6!==0){a7=p.b
a8=a7.a.a
a9=a7.e
if(!(a9>=0&&a9<a8.length))return A.a(a8,a9)
if(f2<=a8[a9])a4=B.a.ga0(a5).a
else if(f2>=a7.gd3())a4=B.a.ga8(a5).a
else{p=p.f
if(!(p<a6))return A.a(a5,p)
b0=a5[p]
b1=b0.b
a4=b0.a&&b1}}a0=A.dQ(f1,f2,s)
p=f1.f&2
if(g?g9.kl(a2,a3,a4,g2,g3,g4,g5,g6,g7,0.0625,p!==0,e,d,c,b,a0):g9.a.dY(a2,a3,a4,g2,g3,g4,g5,g6,g7,0.0625,p!==0,e,d,c,b,f4,f5,f6,f7,a0))return
if(g)g9.aE()}}if((f1.f&1)!==0&&r&&h1&&!n&&g9.a.d){p=f1.d.k(f2)
if(0>=p.length)return A.a(p,0)
b2=p[0]
if(b2<=0)return
b3=g9.aF
if(!f1.aM(f2,b3,g9.aG))return
e=A.U(A.aU(b3,g2,g4,g6),f8,g0,-2)
d=A.U(A.aV(b3,g3,g5,g7),f9,g1,-2)
c=A.T(A.aS(b3,g2,g4,g6),f8,g0,2)
b=A.T(A.aT(b3,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
b4=A.mj(Math.max(Math.sqrt(g2*g2+g3*g3),Math.sqrt(g4*g4+g5*g5)))
b5=f1.gkE()
if(g&&b5!=null){p=b5.c
a2=p.k(f2)
a3=a2.length/6|0
b6=b5.d
a5=b5.e
a6=a5.length
if(a6!==0){a7=p.b
a8=a7.a.a
a9=a7.e
if(!(a9>=0&&a9<a8.length))return A.a(a8,a9)
if(f2<=a8[a9]){a4=B.a.ga0(a5).a
b6=a4}else if(f2>=a7.gd3()){a4=B.a.ga8(a5).a
b6=a4}else{p=p.f
if(!(p<a6))return A.a(a5,p)
b7=a5[p]
b8=b7.a
b1=b7.b
a4=b8&&b1
b6=b8}}else a4=b6
if(b6===a4&&a3>=1&&a3<=128){a0=A.dQ(f1,f2,s)
p=f1.f
if(g9.km(a2,a3,a4,b2*0.5,p>>>2&3,p>>>4&3,f1.r,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,a0))return}}if(g)p=f1.gej()
else p=!1
b9=p?g9.kh(f1,b4):e9
p=b9==null
c0=p?e9:b9.c
c1=g9.gcu()
if(c0==null){c2=b4*b4
c1.p(0)
for(c3=f1.gaq()-1,a5=t.t,a6=t.j,a8=t.u;c3>=0;--c3){a9=f1.a
A.bJ(a6.b(a9)?J.I(a8.a(a9),c3):a5.a(a9),f2,1,0,0,1,0,0,c2,c1,g9,0,0)}if(c1.r===0)return
c4=f1.x
if(c4!=null){c5=g9.ghn()
c5.p(0)
A.o9(c1,c4,f2,c5,g9.gcl())
if(c5.r===0)return
c1=c5}if(!p)c0=g9.jh(b9,f1,c1,b2*0.5)}a0=A.dQ(f1,f2,s)
if(c0!=null)c6=g9.hf(c0,g2,g3,g4,g5,g6,g7,!1,e,d,c,b,a0)
else{p=f1.f
a5=f1.r
a6=b2*0.5
a8=p>>>2
p=p>>>4
c6=g?g9.kp(c1,a6,a8&3,p&3,a5,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,a0):g9.a.ix(c1,a6,a8&3,p&3,a5,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,f4,f5,f6,f7,a0,g9.gcD())}if(c6)return
if(g)g9.aE()}if(!A.tj(f1,f2,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g9))return
e=g9.cV
d=g9.cW
c=g9.cX
b=g9.cY
p=f1.f
c7=(p&1)===0&&(p&2)!==0
if(q&&g){p=f1.w
p.toString
c8=g2*g5-g3*g4
if(Math.abs(c8)<=1e-12)return
c9=1/c8
d0=A.oh(p,f2,g9)
d1=p.d.k(f2)
d2=p.e.k(f2)
a5=g9.gaQ()
a6=d1.length
if(0>=a6)return A.a(d1,0)
a8=d1[0]
if(1>=a6)return A.a(d1,1)
a6=d1[1]
a9=d2.length
if(0>=a9)return A.a(d2,0)
d3=d2[0]
if(1>=a9)return A.a(d2,1)
g9.kn(a5,c7,e,d,c,b,d0,p.c.a!=null,s,p.w,g5*c9,-g3*c9,-g4*c9,g2*c9,(g4*g7-g5*g6)*c9,(g3*g6-g2*g7)*c9,a8,a6,d3,d2[1])
g9.aE()}if(r&&h1){a0=A.dQ(f1,f2,s)
if(g)d4=g9.ko(g9.gaQ(),c7,e,d,c,b,a0)
else{p=g9.gaQ()
a5=n?g9.gbb():e9
d4=g9.a.lz(p,c7,a5,e,d,c,b,f4,f5,f6,f7,a0)}if(d4){if(n&&g9.gbb().b>0)g9.dG(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1,g9.gbb())
return}if(g)g9.aE()}else if(r&&!h1&&!n){a0=A.dQ(f1,f2,s)
p=g9.a
a5=g9.gaQ()
a6=f4.gu()
a8=p.ay
if((a8==null?p.ay=A.n5(p.a):a8).ly(a5,c7,e,d,c,b,a6,f5,f6,f7,a0))return}g9.a.bp(g9.gaQ(),c7,g9.gbb(),e,d,c,b)
m=g9.gbb()}if(n&&m.b>0)g9.dG(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1,m)}if(!f0){A.h3(m,g8,g9.gbD())
m=g9.gbD()}if(m.b===0)return
if(g9.r&&f4===g9.y)g9.aE()
d5=h1?f4:e9
d6=f1.w
if(d6==null){a0=A.dQ(f1,f2,s)
if(h2===0)A.nE(f4.gu(),f5,f6,f7,m,a0,d5,e9,e9)
else A.qK(f4.gu(),f5,f6,f7,m,a0,h2,d5)}else{c8=g2*g5-g3*g4
if(Math.abs(c8)<=1e-12)return
c9=1/c8
d7=g5*c9
d8=-g3*c9
d9=-g4*c9
e0=g2*c9
e1=(g4*g7-g5*g6)*c9
e2=(g3*g6-g2*g7)*c9
d0=A.oh(d6,f2,g9)
d1=d6.d.k(f2)
d2=d6.e.k(f2)
if(d6.geh()){f0=d2.length
if(0>=f0)return A.a(d2,0)
p=d2[0]
a5=d1.length
if(0>=a5)return A.a(d1,0)
e3=p-d1[0]
if(1>=f0)return A.a(d2,1)
f0=d2[1]
if(1>=a5)return A.a(d1,1)
e4=f0-d1[1]
e5=d6.l8(f2,e3,e4)
e6=e5!=null
if(e6){e7=Math.max(0.001,Math.sqrt(e3*e3+e4*e4))
A.tQ(f4.gu(),f5,f6,f7,m,d0.gu(),s,h2,new A.fi([d7,d8,d9,e0,e1,e2]),d1[0],d1[1],e7,e5)}e8=e6}else e8=!1
f0=!1
if(!e8)if(d5!=null){p=$.t
if(p!=null){f0=m.a
p=m.b
a5=d6.w
a6=d1.length
if(0>=a6)return A.a(d1,0)
a8=d1[0]
if(1>=a6)return A.a(d1,1)
a6=d1[1]
a9=d2.length
if(0>=a9)return A.a(d2,0)
d3=d2[0]
if(1>=a9)return A.a(d2,1)
d3=A.u6(d5,f5,f6,f7,f0,p,d0,s,h2,a5,d7,d8,d9,e0,e1,e2,a8,a6,d3,d2[1])
f0=d3}}if(!(f0?!0:e8)){f0=d1.length
p=d2.length
if(d6.w){a5=f4.gu()
a6=d0.gu()
if(0>=f0)return A.a(d1,0)
a8=d1[0]
if(1>=f0)return A.a(d1,1)
f0=d1[1]
if(0>=p)return A.a(d2,0)
a9=d2[0]
if(1>=p)return A.a(d2,1)
A.qM(a5,f5,f6,f7,m,a6,s,d7,d8,d9,e0,e1,e2,a8,f0,a9,d2[1])}else{a5=f4.gu()
a6=d0.gu()
if(0>=f0)return A.a(d1,0)
a8=d1[0]
if(1>=f0)return A.a(d1,1)
f0=d1[1]
if(0>=p)return A.a(d2,0)
a9=d2[0]
if(1>=p)return A.a(d2,1)
A.qL(a5,f5,f6,f7,m,a6,s,d7,d8,d9,e0,e1,e2,a8,f0,a9,d2[1])}}}},
da(a){var s,r,q
t.t.a(a)
A:{if(a instanceof A.ba){s=a.c
if(s===$){r=a.b!==1||B.a.b6(a.a,A.u8())
a.c!==$&&A.aW()
a.c=r
s=r}q=s
break A}if(a instanceof A.M){if((a.d&1)===0)a.bC()
q=(a.d&4)!==0
break A}if(a instanceof A.O){q=A.da(a.a)
break A}q=!1
break A}return q},
ml(a,b,c,d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,a6,a7,a8){var s,r,q,p,o,n,m,l,k,j
if(c-b===1&&A.da(J.I(a,b))){A.dP(J.I(a,b),d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,a6,a7,a8)
return}s=a7.gaQ()
s.p(0)
for(r=J.z(a),q=b;q<c;++q){p=r.h(a,q)
if(!A.da(p))A.bJ(p,d,e,f,g,h,i,a0,0.0625,s,a7,0,0)}if(s.r===0)a6.p(0)
else a7.a.bp(s,a5,a6,a1,a2,a3,a4)
o=a8*2
for(n=a8+1,m=a7.bJ,l=o+1,q=b,k=null,j=null;q<c;++q){p=r.h(a,q)
if(!A.da(p))continue
if(a6.b===0)A.dP(p,d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,a6,a7,n)
else{if(k==null)k=A.bF(m,o)
A.dP(p,d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,k,a7,n)
if(j==null)j=A.bF(m,l)
j.bw(a6)
A.eE(j,k,a6,a5?5:2)}}},
dP(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
A:{s=a1 instanceof A.M
r=s?a1:null
if(s){s=r.c
if((s.z&8)===0){q=b5.fo(b6)
A.bL(s,a2,a3,a4,a5,a6,a7,a8,q,0)
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=q[4]
k=q[5]}else{k=a8
l=a7
m=a6
n=a5
o=a4
p=a3}s=b6+1
if(r.gaq()===1)A.dP(r.bv(0),a2,p,o,n,m,l,k,a9,b0,b1,b2,b3,b4,b5,s)
else A.ml(r.giv(),0,r.gaq(),a2,p,o,n,m,l,k,a9,b0,b1,b2,b3,b4,b5,s)
break A}s=a1 instanceof A.O
j=s?a1:null
if(s){A.dP(j.a,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6+1)
break A}s=a1 instanceof A.ba
i=s?a1:null
if(s){h=i.a
s=i.b
if(s===1){A.ml(h,0,h.length,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6+1)
return}g=h.length
if(g===0){b4.p(0)
return}f=new A.kF(a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b5,b6)
if(0>=g)return A.a(h,0)
f.$2(h[0],b4)
if(h.length===1){if(s===3||s===4)b4.p(0)
return}e=b6*2
g=b5.bJ
d=A.bF(g,e)
c=A.bF(g,e+1)
for(g=s!==3,b=s===4,a=1;a<h.length;++a){if(b4.b===0)a0=!g||b
else a0=!1
if(a0)return
f.$2(h[a],c)
d.bw(b4)
A.eE(d,c,b4,s)}break A}throw A.b(A.at("Expected a boolean path"))}},
tj(a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
if((a4.f&1)!==0){s=a4.d.k(a5)
if(0>=s.length)return A.a(s,0)
r=s[0]
if(r<=0)return!1}else r=0
q=b6.aF
if(!a4.aM(a5,q,b6.aG))return!1
p=A.U(A.aU(q,b0,b2,b4),a6,a8,-2)
o=A.U(A.aV(q,b1,b3,b5),a7,a9,-2)
n=A.T(A.aS(q,b0,b2,b4),a6,a8,2)
m=A.T(A.aT(q,b1,b3,b5),a7,a9,2)
if(p>=n||o>=m)return!1
l=a4.geM()
if(l!=null){k=b6.dM(l,a5)
if(k.r===0)return!1
s=b6.gaQ()
s.p(0)
s.aK(k,b0,b1,b2,b3,b4,b5)
b6.cV=p
b6.cW=o
b6.cX=n
b6.cY=m
return!0}if((a4.f&1)===0&&a4.x==null&&a4.gaq()===1){j=a4.bv(0)
while(j instanceof A.O)j=j.a
if(j instanceof A.aq&&!j.gP()){i=b6.gaQ()
i.p(0)
A.ok(j,a5,0.0625,i,!0,b0,b1,b2,b3,b4,b5);++b6.a.w
if(i.r===0)return!1
b6.cV=p
b6.cW=o
b6.cX=n
b6.cY=m
return!0}}h=A.mj(Math.max(Math.sqrt(b0*b0+b1*b1),Math.sqrt(b2*b2+b3*b3)))
g=h*h
f=b6.gcu()
f.p(0)
for(e=a4.gaq()-1,s=t.t,d=t.j,c=t.u;e>=0;--e){b=a4.a
A.bJ(d.b(b)?J.I(c.a(b),e):s.a(b),a5,1,0,0,1,0,0,g,f,b6,0,0)}if(f.r===0)return!1
a=a4.x
if(a!=null){a0=b6.ghn()
a0.p(0)
A.o9(f,a,a5,a0,b6.gcl())
if(a0.r===0)return!1
a1=a0}else a1=f
if((a4.f&1)!==0){a2=b6.gcD()
a2.p(0)
s=a4.f
A.oJ(a1,r*0.5,s>>>2&3,s>>>4&3,a4.r,h,a2,b6.gdN())
if(a2.r===0)return!1
a1=a2}a3=b6.gaQ()
a3.p(0)
a3.aK(a1,b0,b1,b2,b3,b4,b5)
b6.cV=p
b6.cW=o
b6.cX=n
b6.cY=m
return!0},
dQ(a,b,c){var s,r,q=a.b.k(b),p=q.length
if(0>=p)return A.a(q,0)
s=A.ci(q[0])
if(1>=p)return A.a(q,1)
r=A.ci(q[1])
if(2>=p)return A.a(q,2)
return A.nF(c,s,r,A.ci(q[2]))},
oh(a,b,c){var s,r,q,p,o,n,m,l=a.c
if(l.a!=null){s=c.ec
r=s.h(0,a)
if(r!=null)return r.b
if(s.a>=256){if(c.r)c.aE()
c.bE()
s.M(0,new A.ai(s,s.$ti.i("ai<1>")).ga0(0)).b.a_()}q=A.ik(1024)
p=c.k1
p.toString
s.j(0,a,new A.au(p,q,t.oU))
A.oj(a,l.k(b),q.gu())
return q}o=l.k(b)
l=a.a
n=c.jn(l,o)
if(n!=null)return n
if(c.c3>=128)c.fX()
q=A.ik(1024)
m=A.np(l,o)
s=c.cU
p=s.h(0,m)
if(p==null){p=A.i([],t.dq)
s.j(0,m,p)
s=p}else s=p
p=c.k1
p.toString
J.lC(s,new A.cZ(p,l,new Float32Array(A.aR(o)),q));++c.c3
A.oj(a,o,q.gu())
return q},
oj(c9,d0,d1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=c9.a,c7=c9.x,c8=c9.y
for(s=d0.length,r=c8.length,q=0;q<c6;++q){p=4*q
o=3*q
n=p+1
if(!(n<s))return A.a(d0,n)
n=A.m7(d0[n])
c7.$flags&2&&A.c(c7)
m=c7.length
if(!(o<m))return A.a(c7,o)
c7[o]=n
n=o+1
l=p+2
if(!(l<s))return A.a(d0,l)
l=A.m7(d0[l])
c7.$flags&2&&A.c(c7)
if(!(n<m))return A.a(c7,n)
c7[n]=l
l=o+2
n=p+3
if(!(n<s))return A.a(d0,n)
n=A.m7(d0[n])
c7.$flags&2&&A.c(c7)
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
c8.$flags&2&&A.c(c8)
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
else b5=b2>=1?255:B.c.N(b2*255+0.5)
if(b3<=0)b6=0
else b6=b3>=1?255:B.c.N(b3*255+0.5)
if(b4<=0)b7=0
else b7=b4>=1?255:B.c.N(b4*255+0.5)
s&2&&A.c(d1)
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
else c5=c1>=1?255:B.c.N(c1*255+0.5)
if(b2<=0)b5=0
else b5=b2>=1?255:B.c.N(b2*255+0.5)
if(b3<=0)b6=0
else b6=b3>=1?255:B.c.N(b3*255+0.5)
if(b4<=0)b7=0
else b7=b4>=1?255:B.c.N(b4*255+0.5)
c0=A.nF(c5,b5,b6,b7)
d1.$flags&2&&A.c(d1)
if(!(a3<d1.length))return A.a(d1,a3)
d1[a3]=c0}},
of(a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=a9.gu(),a4=a5.gu()
if(b7!=null){s=b7.a.gu()
r=b7.b*2
for(q=a4.length,p=b8===0,o=a3.length,n=s.length,m=0;m<r;m+=2){if(!(m<n))return A.a(s,m)
l=s[m]
k=m+1
if(!(k<n))return A.a(s,k)
j=s[k]
i=l>>>16
if(i<b4||i>=b6)continue
h=l&65535
g=h<b3?b3:h
f=h+(j>>>8)
if(f>b5)f=b5
if(g>=f)continue
e=(j&255)+1
d=(i-b1)*b2-b0
c=(i-a7)*a8-a6
for(k=e===256,b=g;b<f;++b){a=d+b
if(!(a>=0&&a<o))return A.a(a3,a)
a0=a3[a]
if(a0===0)continue
a1=k?a0:A.af(a0,e)
if(a1===0)continue
a2=c+b
if(p){if(!(a2>=0&&a2<q))return A.a(a4,a2)
a=A.y(a1,a4[a2])}else{if(!(a2>=0&&a2<q))return A.a(a4,a2)
a=A.b9(a1,a4[a2],b8)}a4.$flags&2&&A.c(a4)
if(!(a2>=0&&a2<q))return A.a(a4,a2)
a4[a2]=a}}return}A.m6(a4,b3-a6,b4-a7,a8,a3,b3-b0,b4-b1,b2,b5-b3,b6-b4,b8,255)},
oe(a,b){var s,r,q,p,o,n,m=a==null?null:a.a
if(m==null)m=B.w
s=b.b
r=s.length
if(r===0)return m
q=A.fR(m,t.N,t.A)
for(p=0;p<r;++p){o=s[p]
n=o.a
if(n.a===B.B&&o.b===B.r)q.j(0,B.a.gap(n.b),A.oy(o))}return q},
t5(a){if(typeof a!="string")return!1
return B.m.cd(a,"Pseudo/")||a==="ADBE Slider Control"||a==="ADBE Checkbox Control"||a==="ADBE Angle Control"||a==="ADBE Point Control"||a==="ADBE Point3D Control"||a==="ADBE Color Control"||a==="ADBE Dropdown Control"},
oq(a){var s,r,q,p,o,n,m,l,k,j=null,i=a.h(0,"ty"),h=a.h(0,"mn")
A:{s=21===i
if(s){r="ADBE Fill"===h
q=h}else{q=j
r=!1}if(r){r=B.ao
break A}if(28===i){if(s)r=q
else{r=h
q=r
s=!0}r="ADBE Set Matte3"===r}else r=!1
if(r){r=B.cq
break A}p=5===i
r=p
if(r){if(s)r=q
else{r=h
q=r
s=!0}r="ADBE Layer Control"===r}else r=!1
if(r){r=B.ap
break A}if(p){if(s)o=q
else{o=h
q=o
s=!0}r=A.t5(o)}else r=!1
if(r){r=B.aq
break A}n=29===i
r=n
if(r){if(s)r=q
else{r=h
q=r
s=!0}r="ADBE Gaussian Blur 2"===r}else r=!1
m=j
l=!1
if(!r)if(n){if(s)r=q
else{r=h
q=r
s=!0}m=r==null
r=m
l=!0}else r=!1
else r=!0
if(r){r=B.ar
break A}k=25===i
r=k
if(r){if(s)r=q
else{r=h
q=r
s=!0}r="ADBE Drop Shadow"===r}else r=!1
if(!r)if(k)if(l)r=m
else{m=(s?q:h)==null
r=m}else r=!1
else r=!0
if(r){r=B.as
break A}r=j
break A}return r},
nO(a){var s,r,q=A.i([],t.fa),p=t.mr,o=A.i([],p),n=A.i([],t.aQ)
p=A.i([],p)
s=$.mG()
r=$.lz()
return new A.jX(new A.cR(s,r,$.mH(),r,a),q,o,n,p)},
kd(){return new A.hz(A.C(t.S,t.K),new Float32Array(1))},
eY(a,b){return new A.c7(b,a,A.i([],t.k),B.b0,B.y)},
nM(a){var s,r={}
r.a=null
s=A.bH()
s.see(new A.ji(r,s,new A.jj(s)))
s.a3().$1(a)},
nL(a){var s,r,q,p,o,n
for(s=a.length,r=0;r<s;++r){q=a.charCodeAt(r)
p=q>=48&&q<=57
o=q>=65&&q<=70
n=q>=97&&q<=102
if(!p&&!o&&!n)return!1}return!0},
eZ(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
r1(b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0={},b1=b4.x,b2=b1.length,b3=Math.max(8,b2)
b0.a=new Int32Array(b3)
b0.b=new Uint32Array(b3)
b0.c=0
b0.d=new Float64Array(0)
b0.e=0
s=A.i([],t.jf)
r=new Float64Array(2)
r.$flags&2&&A.c(r)
r[0]=1
r[1]=0
b0.f=r
b0.r=2
b3=new A.jy(b0,s)
q=new Float64Array(6)
b0.w=0
b0.x=new Int32Array(0)
b0.y=new Float64Array(b2)
b0.z=new Float64Array(b2)
b0.Q=0
p=t.gP
o=A.i([],p)
n=A.i([],t.e)
b0.as=new Float64Array(0)
b0.at=0
m=A.i([],p)
l=A.i([],t.ml)
k=A.i([],t.mW)
p=t.k
j=A.i([],p)
i=A.i([],t.dz)
h=t.X
g=A.i([],h)
f=A.i([],p)
e=A.i([],h)
new A.jz(b0,new A.jx(b0,b3),new A.jF(),q,new A.jv(b3),n,new A.jE(b0),l,new A.jG(b0),o,k,f,e,new A.jw(b0),m,j,i,g).$8(b4,-1,!0,0,1,0,0,b1.length>=24)
d=A.r_(b4,f,e)
b1=b0.c
b3=b0.a
b3=b1===b3.length?b3:B.f.ad(b3,0,b1)
p=b0.c
h=b0.b
p=p===h.length?h:B.k.ad(h,0,p)
h=b0.e
c=b0.d
h=h===c.length?c:B.h.ad(c,0,h)
c=A.ac(s,t.iw)
c.$flags=1
b=b0.r
a=b0.f
b=b===a.length?a:B.h.ad(a,0,b)
a=b0.w
a0=b0.x
a1=a*4
a0=a0.length===a1?a0:B.f.ad(a0,0,a1)
a1=b0.Q
a2=b0.y
a1=a1===a2.length?a2:B.h.ad(a2,0,a1)
a2=b0.Q
a3=b0.z
a2=a2===a3.length?a3:B.h.ad(a3,0,a2)
a3=t.mc
a4=A.ac(o,a3)
a4.$flags=1
a5=A.ac(n,t.A)
a5.$flags=1
a6=b0.at
b0=b0.as
b0=a6===b0.length?b0:B.h.ad(b0,0,a6)
a3=A.ac(m,a3)
a3.$flags=1
a6=A.ac(l,t.r)
a6.$flags=1
a7=A.ac(k,t.b)
a7.$flags=1
a8=A.ac(j,t.C)
a8.$flags=1
a9=A.ac(i,t.d)
a9.$flags=1
return new A.jr(b1,b3,p,h,c,b,a,a0,a1,a2,a4,a5,b0,a3,a6,a7,a8,a9,new Int32Array(A.aR(g)),j.length!==0,d.a,d.b,d.c)},
r_(a,b,c){var s,r,q,p,o,n,m,l,k=a.e
k===$&&A.F()
s=a.f
s===$&&A.F()
if(b.length>=24&&s>k){r=A.q0([k,s],t.i)
for(q=b.length,p=0;p<b.length;b.length===q||(0,A.a6)(b),++p){o=b[p]
n=o.c
if(n>k&&n<s)r.n(0,n)
n=o.d
if(n>k&&n<s)r.n(0,n)
if(r.a>513)break}k=r.a
if(k>=3&&k<=513){k=A.ac(r,r.$ti.c)
m=new Float64Array(A.aR(k))
B.h.d9(m)
l=A.r0(m,b,c)
return new A.aQ(m,l.a,l.b)}}k=new Float64Array(0)
s=new Int32Array(0)
return new A.aQ(k,s,new Int32Array(0))},
r0(a,b,c){var s,r,q,p,o,n,m,l,k,j=a.length-1,i=j+1,h=new Int32Array(i),g=new Uint16Array(i),f=new A.jt(h,g,b,new A.js(a,j),c)
f.$1(null)
s=new Int32Array(i)
r=Math.max(16,B.b.a4(b.length*4,j))
for(q=0,p=0;p<j;p=o){q+=h[p]
o=p+1
n=s[p]
m=q>r
l=m?2:q
if(!(o<i))return A.a(s,o)
s[o]=n+l
n=m?-1:s[p]
if(!(p<i))return A.a(h,p)
h[p]=n}n=B.f.ga8(s)
k=new Int32Array(n)
if(!(j>=0&&j<i))return A.a(g,j)
g[j]=j
for(p=j-1;p>=0;--p)if(h[p]<0){m=s[p]+1
l=B.a.ga8(c)
if(!(m>=0&&m<n))return A.a(k,m)
k[m]=l
g[p]=g[p+1]}else{if(!(p<i))return A.a(g,p)
g[p]=p}f.$1(k)
return new A.w(s,k)},
tc(a,b){var s,r,q,p,o,n,m,l
for(s=a.x,r=s.length,q=b.x,p=0;p<r;++p){o=s[p]
n=o.dx
m=q.length
if(!(n<m))return A.a(q,n)
l=q[n]
n=o.fr
if(n!=null){n=n.dx
if(!(n<m))return A.a(q,n)
l.fr=q[n]}n=o.cx
if(n!=null){n=n.dx
if(!(n<m))return A.a(q,n)
l.cx=q[n]}}},
or(a,b,c){var s,r,q,p,o,n,m=b+c*4
for(s=a.length,r=a.$flags|0,q=b;q<m;q+=4){p=q+1
if(!(p>=0&&p<s))return A.a(a,p)
o=a[p]
n=$.lA()
o=B.c.R(B.c.B(o,0,1)*255)
if(!(o>=0&&o<256))return A.a(n,o)
o=n[o]
r&2&&A.c(a)
a[p]=o
o=q+2
if(!(o>=0&&o<s))return A.a(a,o)
p=B.c.R(B.c.B(a[o],0,1)*255)
if(!(p>=0&&p<256))return A.a(n,p)
a[o]=n[p]
p=q+3
if(!(p>=0&&p<s))return A.a(a,p)
o=B.c.R(B.c.B(a[p],0,1)*255)
if(!(o>=0&&o<256))return A.a(n,o)
a[p]=n[o]}},
mb(a,b,c,d,e,f,g){var s=a*4,r=Math.max(0,B.b.S(b.gbO()-s,2)),q=new Float32Array(a*3),p=new Float64Array(a),o=Math.max(0,B.b.S(b.gbO()-s,2))
new Float64Array(o)
o=Math.max(2,a+Math.max(0,B.b.S(b.gbO()-s,2)))
new Float64Array(o)
s=Math.max(2,a+Math.max(0,B.b.S(b.gbO()-s,2)))
new Uint32Array(s)
return new A.cy(a,r,b,c,d,f,g,e,q,p)},
r6(f5,f6,f7,f8,f9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9=f5.r,f0=f5.a,f1=f5.b,f2=f5.c,f3=f5.d,f4=f5.e
for(s=Math.abs(f6),r=s*4,q=f7===2,p=f7===1,o=f6<0,n=f0.length,m=f1.length,l=f2.length,k=f3.length,j=f4.length,i=0;i<e9;++i){if(!(i<l))return A.a(f2,i)
h=f2[i]
if(!(i<k))return A.a(f3,i)
g=f3[i]
if(!(i<j))return A.a(f4,i)
f=f4[i]===0
e=!f
d=g-h
if(d<2)continue
c=!1
if(e)if(d>2){if(!(h>=0&&h<n))return A.a(f0,h)
b=f0[h]
a=g-1
if(!(a>=0&&a<n))return A.a(f0,a)
if(Math.abs(b-f0[a])<0.000001){if(!(h<m))return A.a(f1,h)
c=f1[h]
if(!(a<m))return A.a(f1,a)
a=Math.abs(c-f1[a])<0.000001
c=a}}if(c)--d
if(e&&d<3)continue
if(e){for(a0=0,a1=0;a1<d;a1=a2){a2=a1+1
a3=B.b.ac(a2,d)
c=h+a1
if(!(c>=0&&c<n))return A.a(f0,c)
b=f0[c]
a=h+a3
if(!(a>=0&&a<m))return A.a(f1,a)
a4=f1[a]
if(!(a<n))return A.a(f0,a)
a=f0[a]
if(!(c<m))return A.a(f1,c)
a0+=b*a4-a*f1[c]}a5=a0<0?-1:1}else a5=1
a6=e?d:d-1
a7=new Float64Array(a6)
a8=new Float64Array(a6)
a9=new Float64Array(a6)
b0=new Float64Array(a6)
b1=new Float64Array(a6)
b2=new Float64Array(a6)
for(b3=0,a1=0;a1<a6;){b4=h+a1;++a1
b5=h+B.b.ac(a1,d)
if(!(b5>=0&&b5<n))return A.a(f0,b5)
c=f0[b5]
if(!(b4>=0&&b4<n))return A.a(f0,b4)
b6=c-f0[b4]
if(!(b5<m))return A.a(f1,b5)
c=f1[b5]
if(!(b4<m))return A.a(f1,b4)
b7=c-f1[b4]
b8=Math.sqrt(b6*b6+b7*b7)
if(b8<0.000001)continue
b9=a5/b8
c=f0[b4]
if(!(b3<a6))return A.a(a7,b3)
a7[b3]=c
c=f1[b4]
if(!(b3<a6))return A.a(a8,b3)
a8[b3]=c
c=f0[b5]
if(!(b3<a6))return A.a(a9,b3)
a9[b3]=c
c=f1[b5]
if(!(b3<a6))return A.a(b0,b3)
b0[b3]=c
if(!(b3<a6))return A.a(b1,b3)
b1[b3]=b7*b9
if(!(b3<a6))return A.a(b2,b3)
b2[b3]=-b6*b9;++b3}if(b3===0)continue
f9.aa(e)
if(f){if(0>=a6)return A.a(a7,0)
c=a7[0]
if(0>=a6)return A.a(b1,0)
b=b1[0]
if(0>=a6)return A.a(a8,0)
a=a8[0]
if(0>=a6)return A.a(b2,0)
f9.t(c+b*f6,a+b2[0]*f6)}c0=e?b3:b3-1
for(c=b3-1,a1=0;a1<c0;++a1){if(e)c1=a1===0?c:a1-1
else c1=a1
c2=e?a1:a1+1
if(!(c1>=0&&c1<a6))return A.a(b1,c1)
c3=b1[c1]
if(!(c1<a6))return A.a(b2,c1)
c4=b2[c1]
if(!(c2<a6))return A.a(b1,c2)
c5=b1[c2]
if(!(c2<a6))return A.a(b2,c2)
c6=b2[c2]
if(!(c1<a6))return A.a(a9,c1)
c7=a9[c1]
if(!(c1<a6))return A.a(b0,c1)
c8=b0[c1]
c9=c7+c3*f6
d0=c8+c4*f6
d1=c7+c5*f6
d2=c8+c6*f6
d3=c3*c6-c4*c5
d4=B.c.B(c3*c5+c4*c6,-1,1)
if(Math.abs(d3)<0.00001&&d4>0){f9.t((c9+d1)*0.5,(d0+d2)*0.5)
continue}if(d3*a5*f6>0)if(p){d5=Math.sqrt(Math.max(0,(1+d4)*0.5))
if(d5>0.00001&&1/d5<=f8){d6=c3+c5
d7=c4+c6
d8=Math.sqrt(d6*d6+d7*d7)
if(d8>0.000001){d9=f6/d5
f9.t(c7+d6/d8*d9,c8+d7/d8*d9)
continue}}f9.t(c9,d0)
f9.t(d1,d2)}else if(q){b=o?-1:1
a=o?-1:1
e0=Math.atan2(c4*b,c3*a)
b=o?-1:1
a=o?-1:1
e1=Math.atan2(c6*b,c5*a)-e0
if(e1>3.141592653589793)e1-=6.283185307179586
if(e1<-3.141592653589793)e1+=6.283185307179586
e2=Math.max(2,B.c.aA(Math.abs(e1)/0.2617993877991494))
for(e3=0;e3<=e2;++e3){e4=e0+e1*(e3/e2)
f9.t(c7+Math.cos(e4)*s,c8+Math.sin(e4)*s)}}else{f9.t(c9,d0)
f9.t(d1,d2)}else{e5=1+d4
if(e5>0.0001){e6=f6/e5
e7=c7+(c3+c5)*e6
e8=c8+(c4+c6)*e6
b=e7-c7
a=e8-c8
if(b*b+a*a<=r*r)f9.t(e7,e8)
else{f9.t(c9,d0)
f9.t(d1,d2)}}else{f9.t(c9,d0)
f9.t(d1,d2)}}}if(f){if(!(c>=0&&c<a6))return A.a(a9,c)
f=a9[c]
if(!(c<a6))return A.a(b1,c)
b=b1[c]
if(!(c<a6))return A.a(b0,c)
a=b0[c]
if(!(c<a6))return A.a(b2,c)
f9.t(f+b*f6,a+b2[c]*f6)}f9.a7()}},
nZ(a,b,c,d,e){return new A.ce(a,b,c,d,e,A.C(t.S,t.p3))},
m9(a,b){var s=a.length
return new A.f_(a,b,new Float64Array(s))},
rf(a,b){var s,r,q,p,o,n,m,l,k
for(s=J.z(b),r=a.length,q=0,p=0,o=-1,n=0;p<s.gm(b);){m=q<r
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
oy(a){var s,r,q,p,o,n,m,l,k,j,i=null,h=a.b,g=h===B.r,f=h===B.D||h===B.z,e=new A.kH(g,a,f,h===B.v||h===B.z?100:1)
h=a.e
s=h.length
if(s<2){h=new Float32Array(A.aR(e.$1(0)))
return new A.E(h,i,g?2:0)}r=e.$1(0)
q=J.z(r)
p=s*q.gm(r)
o=new Float32Array(p)
n=new Int32Array(s)
for(m=a.f,l=m.length,k=0;k<s;++k){B.e.ir(o,k*q.gm(r),e.$1(k))
if(!(k<l))return A.a(m,k)
j=m[k]?1:0
if(!(k<s))return A.a(n,k)
n[k]=j|8}h=new Float64Array(A.aR(h))
s=q.gm(r)
q=q.gm(r)
m=$.hO()
l=$.lz()
h=A.i7(new A.cR(h,o,n,l,m),!0,h.length,i,0,!1,q,-1,0,p,0,i,s)
return new A.E(i,h,(g?2:0)|0)},
os(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d=a.b
if(d==null){s=a.a
s.toString
r=new Float32Array(A.aR(s))
b.$2(r,0)
return new A.E(r,e,(a.c&2)!==0?2:0)}s=d.a
q=s.b
p=d.f
o=d.r
r=B.e.ad(q,p,p+o)
for(q=r.length,p=d.d,n=0;n<q;n+=p)b.$2(r,n)
if(q!==o)A.k(A.a4("Invalid sample count",e))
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
j=A.i7(new A.cR(q,r,m,l,s),(f&1)!==0,k,e,h,(f&4)!==0,p,g,i,o,0,e,j)
o=a.c
s=(o&1)!==0?1:0
return new A.E(e,j,s|((o&2)!==0?2:0))},
rT(a,b,c){var s,r,q,p,o,n,m,l,k,j=c.length
if(j!==b)throw A.b(A.a4("Expected "+b+" gradient colors",null))
s=b*3
r=new Float32Array(s)
for(q=0;q<b;++q){if(!(q<j))return A.a(c,q)
p=A.j(c[q])
for(o=q*3,n=0;n<3;++n){m=o+n
l=B.b.it(p,16-8*n)
k=$.lA()
l=B.c.R(B.c.B((l&255)/255,0,1)*255)
if(!(l>=0&&l<256))return A.a(k,l)
l=k[l]
if(!(m<s))return A.a(r,m)
r[m]=l}}return A.os(a,new A.kB(b,r))},
mu(a,b){var s,r,q,p,o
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
return new A.bm(s,r,q,p>o?p:o)},
od(a){if(isNaN(a)||a<=0)return 0
if(a>=100)return 100
return a},
aK(a){if(isNaN(a)||a<=0)return 0
if(a>=100)return 100
return B.c.R(a)},
ci(a){if(isNaN(a)||a<=0)return 0
if(a>=1)return 255
return B.c.N(a*255+0.5)},
tv(a,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b
if(a>=a0)return new A.w(a,a0)
s=a1.a
if(s!=null){if(0>=s.length)return A.a(s,0)
return s[0]<=0?new A.w(a,a):new A.w(a,a0)}r=a1.b
if(r==null||r.b===0)return new A.w(a,a0)
q=r.a
p=q.b
o=r.f
n=r.d
m=r.b
l=new A.kS(p,o,n)
k=new A.kT(l,r,new A.kR(r,p,o,m,l))
j=l.$1(0)
if(typeof j!=="number")return j.eF()
if(j<=0){j=q.a
i=r.e
if(!(i>=0&&i<j.length))return A.a(j,i)
h=j[i]
j=m-1
g=0
for(;;){if(!(g<j&&k.$1(g)))break;++g
f=q.a
e=i+g
if(!(e<f.length))return A.a(f,e)
h=f[e]}if(g===j){j=l.$1(g)
if(typeof j!=="number")return j.eF()
j=j<=0}else j=!1
if(j)return new A.w(a,a)
d=h>a?h:a}else d=a
c=m-1
j=l.$1(c)
if(typeof j!=="number")return j.eF()
if(j<=0){j=q.a
i=r.e
f=i+c
if(!(f>=0&&f<j.length))return A.a(j,f)
h=j[f]
g=c
for(;;){if(!(g>0&&k.$1(g-1)))break;--g
j=q.a
f=i+g
if(!(f>=0&&f<j.length))return A.a(j,f)
h=j[f]}b=h<a0?h:a0}else b=a0
return d>=b?new A.w(a,a):new A.w(d,b)},
hE(a,b,c,d,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e=a1==null
if(e&&a2==null)s=b.a!=null
else{r=e?f:a1.a!=null
if(r!==!1){r=a2==null?f:a2.a!=null
r=r!==!1
s=r}else s=!1}q=a5&&!s
p=!1
if(a.a!=null)if(s){if(c.a!=null)if(d.a!=null){r=a3==null?f:a3.a!=null
if(r!==!1){r=a4==null?f:a4.a!=null
r=r!==!1}else r=p}else r=p
else r=p
p=r}o=!q&&A.cd(d,0)&&A.cd(a3,0)
n=o&&A.fr(c,100,100)
m=!1
if(n)if(A.fr(a,0,0)){if(e&&a2==null)e=A.fr(b,0,0)
else e=A.cd(a1,0)&&A.cd(a2,0)
m=e}l=p&&a0.a!=null
k=A.cd(a0,100)
e=p?1:0
r=n?2:0
j=o?4:0
i=m?8:0
h=l?16:0
g=k?32:0
return new A.aB(a,b,c,d,a0,a1,a2,a3,a4,a5,e|r|j|i|h|g)},
nY(a,b,c,d,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e=a1==null
if(e&&a2==null)s=b.a!=null
else{r=e?f:a1.a!=null
if(r!==!1){r=a2==null?f:a2.a!=null
r=r!==!1
s=r}else s=!1}q=a5&&!s
p=!1
if(a.a!=null)if(s){if(c.a!=null)if(d.a!=null){r=a3==null?f:a3.a!=null
if(r!==!1){r=a4==null?f:a4.a!=null
r=r!==!1}else r=p}else r=p
else r=p
p=r}o=!q&&A.cd(d,0)&&A.cd(a3,0)
n=o&&A.fr(c,100,100)
m=!1
if(n)if(A.fr(a,0,0)){if(e&&a2==null)e=A.fr(b,0,0)
else e=A.cd(a1,0)&&A.cd(a2,0)
m=e}l=p&&a0.a!=null
k=A.cd(a0,100)
e=p?1:0
r=n?2:0
j=o?4:0
i=m?8:0
h=l?16:0
g=k?32:0
return e|r|j|i|h|g},
fr(a,b,c){var s,r=a.a,q=!1
if(r!=null){s=r.length
if(0>=s)return A.a(r,0)
if(r[0]===b){if(1>=s)return A.a(r,1)
r=r[1]===c}else r=q}else r=q
return r},
cd(a,b){var s
if(a!=null){s=a.a
if(s!=null){if(0>=s.length)return A.a(s,0)
s=s[0]===b}else s=!1}else s=!0
return s},
r5(a,b,c,d,e){return new A.aA(a,b,c,d,e)},
q2(){var s,r,q=new Int8Array(128)
B.ai.ar(q,0,128,-1)
for(s=0;s<26;++s){r=65+s
if(!(r<128))return A.a(q,r)
q[r]=s
r=97+s
if(!(r<128))return A.a(q,r)
q[r]=26+s}for(s=0;s<10;++s){r=48+s
if(!(r<128))return A.a(q,r)
q[r]=52+s}if(43>=128)return A.a(q,43)
q[43]=62
if(45>=128)return A.a(q,45)
q[45]=62
if(47>=128)return A.a(q,47)
q[47]=63
if(95>=128)return A.a(q,95)
q[95]=63
return q},
q8(a){var s,r,q,p,o,n,m,l,k=16777619,j=2246822507,i=a.length,h=A.eZ((2166136261^i)>>>0,k),g=A.eZ(2654435769+i>>>0,j),f=(i&4294967292)>>>0
for(s=0;s<f;){if(!(s<i))return A.a(a,s)
r=a[s]
q=s+1
if(!(q<i))return A.a(a,q)
q=a[q]
p=s+2
if(!(p<i))return A.a(a,p)
p=a[p]
o=s+3
if(!(o<i))return A.a(a,o)
n=(r|q<<8|p<<16|a[o]<<24)>>>0
h=A.eZ((h^n)>>>0,k)
g=A.eZ(g+n>>>0,j)
g=(g^g>>>16)>>>0
s+=4}for(;s<i;s=m){m=s+1
l=a[s]
h=A.eZ((h^l)>>>0,k)
g=A.eZ(g+l>>>0,j)}return new A.w(h,g)},
q7(a,b){var s,r,q,p,o,n,m,l,k,j=null,i=a.length,h=!0
if(b>=0)if(b<i){if(!(b>=0&&b<i))return A.a(a,b)
h=a[b]!==34}if(h)return j
s=b+1
for(;;){if(s<i){if(!(s>=0))return A.a(a,s)
h=a[s]
h=h===32||h===9||h===10||h===13}else h=!1
if(!h)break;++s}r=s+5
h=!0
if(r<=i){if(!(s>=0&&s<i))return A.a(a,s)
if((a[s]|32)===100){q=s+1
if(!(q<i))return A.a(a,q)
if((a[q]|32)===97){q=s+2
if(!(q<i))return A.a(a,q)
if((a[q]|32)===116){q=s+3
if(!(q<i))return A.a(a,q)
if((a[q]|32)===97){h=s+4
if(!(h<i))return A.a(a,h)
h=a[h]!==58}}}}}if(h)return j
s=r
for(;;){if(!(s<i)){p=-1
break}A:{if(!(s>=0))return A.a(a,s)
o=a[s]
if(o===34)return j
if(o===44){p=s
break}if(o===92){s+=2
break A}++s}}if(p<0)return j
if(!A.q4(a,r,p))return j
n=p+1
for(m=n,l=!1;m<i;){o=a[m]
if(o===34)break
if(o===92){m+=2
l=!0
continue}++m}if(m<i){if(!(m<i))return A.a(a,m)
h=a[m]!==34}else h=!0
if(h)return j
k=m-n
if(k<=0||k>22369749)return j
return A.q3(a,n,m,l)},
q4(a,b,c){var s,r,q,p
if(c-b<6)return!1
s=c-6
r=a.length
if(!(s>=0&&s<r))return A.a(a,s)
q=!0
if((a[s]|32)===98){p=s+1
if(!(p<r))return A.a(a,p)
if((a[p]|32)===97){p=s+2
if(!(p<r))return A.a(a,p)
if((a[p]|32)===115){p=s+3
if(!(p<r))return A.a(a,p)
if((a[p]|32)===101){p=s+4
if(!(p<r))return A.a(a,p)
if(a[p]===54){q=s+5
if(!(q<r))return A.a(a,q)
q=a[q]!==52}}}}}if(q)return!1
if(s!==b){q=s-1
if(!(q>=0&&q<r))return A.a(a,q)
q=a[q]===59
r=q}else r=!0
return r},
q3(a,b,c,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g=null,f=$.mJ(),e=B.b.S((c-b)*3,4)+3,d=new Uint8Array(e)
for(s=a.length,r=b,q=0,p=0,o=0,n=!1;r<c;){m=r+1
if(!(r>=0&&r<s))return A.a(a,r)
l=a[r]
if(a0&&l===92){if(m>=c)return g
r=m+1
if(!(m>=0&&m<s))return A.a(a,m)
k=a[m]
if(k!==47)if(k===110||k===114||k===116)continue
else return g
l=47}else r=m
if(l===32||l===9||l===10||l===13)continue
if(l===61){n=!0
continue}if(n||l>=128)return g
if(!(l<128))return A.a(f,l)
j=f[l]
if(j<0)return g
p=(p<<6|j)>>>0
o+=6
if(o>=8){o-=8
if(q>=16777216)return g
i=q+1
h=B.b.ca(p,o)
if(!(q<e))return A.a(d,q)
d[q]=h&255
q=i}}if(q===0||q>16777216)return g
return q===e?d:A.eO(d,0,q)},
q6(a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=null,b=B.m.ez(a0),a=b.length
if(a<5)return c
if(B.m.bR(b,0,5).toLowerCase()!=="data:")return c
s=B.m.lc(b,",",5)
if(s<0)return c
r=B.m.bR(b,5,s).toLowerCase()
if(!B.m.kW(r,";base64")&&r!=="base64")return c
q=s+1
p=a-q
if(p<=0||p>22369749)return c
o=$.mJ()
n=B.b.S(p*3,4)+3
m=new Uint8Array(n)
for(l=q,k=0,j=0,i=0,h=!1;l<a;++l){g=b.charCodeAt(l)
if(g===32||g===9||g===10||g===13)continue
if(g===61){h=!0
continue}if(h||g>=128)return c
if(!(g<128))return A.a(o,g)
f=o[g]
if(f<0)return c
j=(j<<6|f)>>>0
i+=6
if(i>=8){i-=8
if(k>=16777216)return c
e=k+1
d=B.b.ca(j,i)
if(!(k<n))return A.a(m,k)
m[k]=d&255
k=e}}if(k===0||k>16777216)return c
return k===n?m:A.eO(m,0,k)},
q5(a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=null,a1=a2.length
switch(a3.a){case 0:s=!0
if(a1>=24){if(12>=a1)return A.a(a2,12)
if(a2[12]===73){if(13>=a1)return A.a(a2,13)
if(a2[13]===72){if(14>=a1)return A.a(a2,14)
if(a2[14]===68){if(15>=a1)return A.a(a2,15)
s=a2[15]!==82}}}}if(s)return a0
if(16>=a1)return A.a(a2,16)
s=a2[16]
if(17>=a1)return A.a(a2,17)
r=a2[17]
if(18>=a1)return A.a(a2,18)
q=a2[18]
if(19>=a1)return A.a(a2,19)
p=a2[19]
if(20>=a1)return A.a(a2,20)
o=a2[20]
if(21>=a1)return A.a(a2,21)
n=a2[21]
if(22>=a1)return A.a(a2,22)
m=a2[22]
if(23>=a1)return A.a(a2,23)
return new A.w((s<<24|r<<16|q<<8|p)>>>0,(o<<24|n<<16|m<<8|a2[23])>>>0)
case 3:if(a1<10)return a0
return new A.w((a2[6]|a2[7]<<8)>>>0,(a2[8]|a2[9]<<8)>>>0)
case 4:if(a1<26)return a0
l=A.hV(a2,0,a0)
k=l.getInt32(18,!0)
j=l.getInt32(22,!0)
return new A.w(k,j<0?-j:j)
case 1:for(i=2;i+4<=a1;){if(!(i>=0&&i<a1))return A.a(a2,i)
if(a2[i]!==255)return a0
for(;;){if(!(i<a1&&a2[i]===255))break;++i}if(i>=a1)return a0
h=i+1
g=a2[i]
if(g===217||g===218)return a0
if(g!==1)s=g>=208&&g<=215
else s=!0
if(s){i=h
continue}if(h+2>a1)return a0
if(!(h<a1))return A.a(a2,h)
s=a2[h]
r=h+1
if(!(r<a1))return A.a(a2,r)
f=(s<<8|a2[r])>>>0
if(f<2||h+f>a1)return a0
if(g>=192&&g<=207&&g!==196&&g!==200&&g!==204){if(f<7)return a0
s=h+3
if(!(s<a1))return A.a(a2,s)
s=a2[s]
r=h+4
if(!(r<a1))return A.a(a2,r)
r=a2[r]
q=h+5
if(!(q<a1))return A.a(a2,q)
q=a2[q]
p=h+6
if(!(p<a1))return A.a(a2,p)
return new A.w((q<<8|a2[p])>>>0,(s<<8|r)>>>0)}i=h+f}return a0
case 2:if(a1<30)return a0
e=a2[12]
d=a2[13]
c=a2[14]
b=a2[15]
s=e===86
if(s&&d===80&&c===56&&b===32)return new A.w((a2[26]|a2[27]<<8)&16383,(a2[28]|a2[29]<<8)&16383)
if(s&&d===80&&c===56&&b===76){a=a2[21]|a2[22]<<8|a2[23]<<16|a2[24]<<24
return new A.w((a&16383)+1,(a>>>14&16383)+1)}if(s&&d===80&&c===56&&b===88)return new A.w(1+((a2[24]|a2[25]<<8|a2[26]<<16)>>>0),1+((a2[27]|a2[28]<<8|a2[29]<<16)>>>0))
return a0
default:return a0}},
ne(a,b,c){var s,r,q,p,o
if(a.gm(a)===0)return null
s=new A.i9()
r=b.length===0?c:b+"/"+c
q=A.i([s.$1(r),s.$1(c)],t.s)
p=!B.m.ae(r,"/")
if(p)q.push("images/"+A.G(s.$1(c)))
if(p)q.push("i/"+A.G(s.$1(c)))
for(p=q.length,o=0;o<q.length;q.length===p||(0,A.a6)(q),++o)a.h(0,q[o])
return null},
nd(a,b,c,d){var s,r,q,p,o,n=null,m=c.length
if(m===0||m>16777216)return n
s=A.qU(c)
if(s===B.a4||s===B.a3)return n
r=A.q5(c,s)
if(r==null)return n
q=r.a
p=r.b
if(q<=0||p<=0||q>4096||p>4096||q*p>16777216)return n
A.q8(c)
o=b>0?b:q
return new A.cS(o,a>0?a:p,s,c)},
nK(a){return a<=0?0:a*0.57735+0.5},
r2(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){return new A.am(a,b,c,d,e,h,k,o,p,q,n,m,f,l,j,g,i,r)},
hr(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
s=a[0]}else if(s===0)s=B.Q
else{s=A.ac(a,t.t)
s.$flags=1
s=s}return s},
jU(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
s=a[0]}else if(s===0)s=B.N
else{s=A.ac(a,t.p)
s.$flags=1
s=s}return s},
nU(a,b,c,d,e,f,g){var s=new Float64Array(6)
return new A.bI(a,b,c,d,e,f,g,s,new Float64Array(4))},
nQ(a,b){return new A.ba(a,b)},
kE(a,b,c){if(c>0)return new A.w(a,-b)
if(c<0)return new A.w(-a,b)
return B.bC},
cH(a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=null
while(a3 instanceof A.O)a3=a3.a
s=a3 instanceof A.b3
r=s?a3:a2
if(s)return r.ig(a4,a5)
s=a3 instanceof A.bw
q=s?a3:a2
if(s){s=q.a.a
p=q.b
if(!(p<s.length))return A.a(s,p)
return A.cH(s[p],a4,a5,a6)}s=a3 instanceof A.M
r=s?a3:a2
if(s){o=r.gaq()
for(s=t.t,p=t.j,n=t.u,m=!1,l=0,q=0,k=0,j=0,i=0;i<o;++i){h=r.a
if(!A.cH(p.b(h)?J.I(n.a(h),i):s.a(h),a4,a6,a5))continue
g=a6[0]
f=a6[1]
e=a6[2]
d=a6[3]
if(!m){j=d
k=e
q=f
l=g
m=!0}else{if(g<l)l=g
if(f<q)q=f
if(e>k)k=e
if(d>j)j=d}}if(!m)return!1
r.c.ey(l,q,k,j,a4,a5)
return!0}s=a3 instanceof A.ba
c=s?a3:a2
if(s){b=c.a
s=b.length
if(s===0)return!1
if(s===1){p=c.b
if(p===3||p===4)return!1
if(0>=s)return A.a(b,0)
return A.cH(b[0],a4,a5,a6)}p=c.b
if(p===3){if(0>=s)return A.a(b,0)
return A.cH(b[0],a4,a5,a6)}if(p===4){if(0>=s)return A.a(b,0)
if(!A.cH(b[0],a4,a6,a5))return!1
l=a6[0]
q=a6[1]
k=a6[2]
j=a6[3]
for(i=1;i<b.length;++i){if(!A.cH(b[i],a4,a6,a5))return!1
a=a6[0]
if(a>l)l=a
s=a6[1]
if(s>q)q=s
a0=a6[2]
if(a0<k)k=a0
a1=a6[3]
if(a1<j)j=a1
if(l>=k||q>=j)return!1}a5.$flags&2&&A.c(a5)
if(0>=4)return A.a(a5,0)
a5[0]=l
if(1>=4)return A.a(a5,1)
a5[1]=q
if(2>=4)return A.a(a5,2)
a5[2]=k
if(3>=4)return A.a(a5,3)
a5[3]=j
return!0}for(m=!1,l=0,q=0,k=0,j=0,i=0;i<b.length;++i){if(!A.cH(b[i],a4,a6,a5))continue
g=a6[0]
f=a6[1]
e=a6[2]
d=a6[3]
if(!m){j=d
k=e
q=f
l=g
m=!0}else{if(g<l)l=g
if(f<q)q=f
if(e>k)k=e
if(d>j)j=d}}if(!m)return!1
a5.$flags&2&&A.c(a5)
if(0>=4)return A.a(a5,0)
a5[0]=l
if(1>=4)return A.a(a5,1)
a5[1]=q
if(2>=4)return A.a(a5,2)
a5[2]=k
if(3>=4)return A.a(a5,3)
a5[3]=j
return!0}j=a3.aD(a4)
if(j==null)return!1
s=j.a
a5.$flags&2&&A.c(a5)
if(0>=4)return A.a(a5,0)
a5[0]=s
s=j.b
if(1>=4)return A.a(a5,1)
a5[1]=s
s=j.c
if(2>=4)return A.a(a5,2)
a5[2]=s
s=j.d
if(3>=4)return A.a(a5,3)
a5[3]=s
return!0},
nW(a,b,c,d,e,f,g,h,i,j,k,l){var s=A.hr(a),r=e?1:0
return new A.an(s,b,c,d,j,r|(f?2:0)|(g&3)<<2|(h&3)<<4,i,l,k)},
tw(a,b,c){var s,r,q=null,p=t.N,o=new Float32Array(256),n=new Float64Array(8),m=new Float64Array(8),l=new Float64Array(8),k=new Float64Array(8),j=new A.kg(a,a.length,b,c,A.C(p,t.b),o,n,m,l,k,new Float64Array(32),A.C(p,t.dd),A.C(t.ai,t.d),A.nc(p),A.i([],t.lj),A.i([],t.iu))
try{s=j.kI()
p=A.fT(s,B.O,q,q,q,q)
return p}catch(r){p=A.aG(r)
if(p instanceof A.hC)return q
else if(p instanceof A.bC)return q
else throw r}},
rh(a,b){var s,r=B.b.J(b,5)
if(!(r<a.length))return A.a(a,r)
s=a[r]
return(s&31)===(b&31)?s>>>5:0},
kA:function kA(a){this.a=a},
kz:function kz(a,b){this.a=a
this.b=b},
dr:function dr(a,b,c,d,e,f){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.r=null
_.w=e
_.x=f},
fZ:function fZ(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8){var _=this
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
_.RG=_.R8=_.p4=_.p3=_.p2=_.p1=_.ok=_.k4=null
_.rx=h
_.ry=i
_.to=j
_.x1=k
_.x2=l
_.xr=null
_.y1=m
_.y2=n
_.hS=o
_.cM=p
_.bI=q
_.e7=r
_.e8=s
_.cO=_.cN=null
_.bJ=a0
_.cQ=_.cP=null
_.e9=a1
_.ea=a2
_.eb=a3
_.cR=_.c2=0
_.cS=a4
_.cT=a5
_.ec=a6
_.cU=a7
_.c3=0
_.hT=null
_.hU=a8
_.aF=a9
_.aG=b0
_.l_=b1
_.l0=b2
_.l1=b3
_.l2=b4
_.cY=_.cX=_.cW=_.cV=0
_.hV=b5
_.cZ=0
_.hW=_.aL=null
_.l3=b6
_.l4=0
_.hX=b7
_.hY=b8
_.ed=null},
iv:function iv(a,b){this.a=a
this.b=b},
iw:function iw(a,b){this.a=a
this.b=b},
ix:function ix(a,b){this.a=a
this.b=b},
iy:function iy(a){this.a=a},
iz:function iz(a){this.a=a},
iA:function iA(a,b){this.a=a
this.b=b},
iB:function iB(a,b){this.a=a
this.b=b},
hw:function hw(a,b){this.a=a
this.b=b
this.c=0},
d7:function d7(a,b){var _=this
_.a=a
_.b=b
_.c=null
_.d=256
_.e=!1},
au:function au(a,b,c){this.a=a
this.b=b
this.$ti=c},
cX:function cX(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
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
cZ:function cZ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kG:function kG(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
kF:function kF(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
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
hj:function hj(a,b,c){this.a=a
this.b=b
this.c=c},
j3:function j3(a){this.a=a},
e:function e(a,b){this.a=a
this.b=b},
c9:function c9(a,b){this.a=a
this.b=b},
hm:function hm(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0},
jX:function jX(a,b,c,d,e){var _=this
_.a=a
_.b=null
_.c=b
_.d=c
_.e=d
_.f=e
_.y=_.x=_.w=_.r=0},
hz:function hz(a,b){this.a=a
this.b=b
this.c=$},
c7:function c7(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.r=_.f=_.e=_.d=_.c=$
_.x=c
_.y=1
_.Q=_.z=!1
_.at=null
_.ax=!1
_.ay=d
_.ch=e
_.cx=_.CW=$
_.ok=_.k4=_.k3=_.k2=_.k1=_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=null},
jl:function jl(){},
jm:function jm(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jh:function jh(a,b){this.a=a
this.b=b},
j6:function j6(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
j7:function j7(a,b,c){this.a=a
this.b=b
this.c=c},
j4:function j4(a){this.a=a},
j5:function j5(a){this.a=a},
jb:function jb(a,b,c){this.a=a
this.b=b
this.c=c},
je:function je(a,b,c){this.a=a
this.b=b
this.c=c},
jd:function jd(a){this.a=a},
jf:function jf(a,b){this.a=a
this.b=b},
jc:function jc(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jg:function jg(a,b,c){this.a=a
this.b=b
this.c=c},
j9:function j9(){},
ja:function ja(){},
jj:function jj(a){this.a=a},
ji:function ji(a,b,c){this.a=a
this.b=b
this.c=c},
j8:function j8(a,b){this.a=a
this.b=b},
jk:function jk(){},
jq:function jq(a,b){this.a=a
this.b=b},
kc:function kc(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jr:function jr(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3){var _=this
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
_.fr=0},
jw:function jw(a){this.a=a},
jy:function jy(a,b){this.a=a
this.b=b},
jx:function jx(a,b){this.a=a
this.b=b},
jv:function jv(a){this.a=a},
jF:function jF(){},
jE:function jE(a){this.a=a},
jG:function jG(a){this.a=a},
jz:function jz(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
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
_.CW=r},
jD:function jD(a,b){this.a=a
this.b=b},
jA:function jA(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jC:function jC(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
jB:function jB(a,b,c,d,e,f,g,h,i,j){var _=this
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
js:function js(a,b){this.a=a
this.b=b},
jt:function jt(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ju:function ju(a,b,c){this.a=a
this.b=b
this.c=c},
d0:function d0(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.e=d},
jH:function jH(a,b){this.a=a
this.b=b
this.c=1},
kb:function kb(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
cy:function cy(a,b,c,d,e,f,g,h,i,j){var _=this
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
cz:function cz(a,b,c,d,e,f){var _=this
_.b=a
_.c=b
_.d=c
_.e=d
_.f=e
_.r=f
_.x=0/0
_.a=null},
O:function O(a){this.a=a},
bw:function bw(a,b){this.a=a
this.b=b},
ce:function ce(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=$
_.as=f},
kj:function kj(){},
f_:function f_(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.e=$},
jn:function jn(){},
hx:function hx(a,b,c,d){var _=this
_.a=$
_.b=a
_.c=b
_.d=c
_.e=d},
k5:function k5(a,b){this.a=a
this.b=b},
kH:function kH(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kB:function kB(a,b){this.a=a
this.b=b},
cc:function cc(a,b){var _=this
_.b=a
_.c=b
_.f=_.e=_.d=null
_.w=0/0
_.x=!0
_.y=!1
_.a=null},
ka:function ka(a,b){this.a=a
this.b=b},
k8:function k8(a,b,c){this.a=a
this.b=b
this.c=c},
k9:function k9(){},
b2:function b2(){},
kS:function kS(a,b,c){this.a=a
this.b=b
this.c=c},
kR:function kR(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
kT:function kT(a,b,c){this.a=a
this.b=b
this.c=c},
aB:function aB(a,b,c,d,e,f,g,h,i,j,k){var _=this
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
_.Q=null
_.at=_.as=0
_.ax=0/0},
aA:function aA(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=$},
hs:function hs(a,b,c){this.a=a
this.b=b
this.c=c},
hp:function hp(a,b){this.a=a
this.b=b},
cS:function cS(a,b,c,d){var _=this
_.b=a
_.c=b
_.f=c
_.r=d
_.w=null
_.x=!1},
i9:function i9(){},
cm:function cm(a,b,c){this.a=a
this.b=b
this.c=c},
hi:function hi(a,b){this.a=a
this.b=b
this.c=$},
f0:function f0(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=$},
am:function am(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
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
_.cx=null
_.cy=!1
_.dx=_.db=0
_.fr=null
_.fx=0
_.k2=_.id=_.go=_.fy=$
_.ok=0/0
_.p1=!1
_.R8=_.p4=_.p3=_.p2=0},
jY:function jY(){},
jZ:function jZ(){},
k_:function k_(){},
k0:function k0(){},
jT:function jT(){this.d=null
this.f=0/0},
M:function M(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0
_.r=_.f=_.e=null
_.w=$},
bI:function bI(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=$
_.x=h
_.y=i},
ba:function ba(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=$
_.w=null
_.x=0/0},
k3:function k3(){},
k2:function k2(){},
jS:function jS(){this.c=null
this.d=0/0},
b3:function b3(){},
j_:function j_(){var _=this
_.a=0/0
_.e=_.d=_.c=_.b=0},
aq:function aq(a,b,c,d){var _=this
_.b=null
_.c=a
_.d=b
_.e=c
_.f=d
_.a=null},
aJ:function aJ(a,b,c,d,e){var _=this
_.b=a
_.c=b
_.d=c
_.e=d
_.f=e
_.a=null},
bt:function bt(a,b,c,d,e,f,g,h,i){var _=this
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
an:function an(a,b,c,d,e,f,g,h,i){var _=this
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
hC:function hC(){},
hB:function hB(a,b,c,d,e,f,g,h,i,j,k){var _=this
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
kg:function kg(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.r=_.f=0
_.w=1
_.x=f
_.y=0
_.z=g
_.Q=h
_.as=i
_.at=j
_.ax=k
_.ay=l
_.ch=m
_.CW=n
_.cx=null
_.cy=!1
_.db=$
_.dx=o
_.dy=p
_.fx=_.fr=null
_.fy=0},
rD(a,b,c){var s,r,q=b+1,p=q+1,o=p<c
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
to(a,b,c,d){var s,r
for(s=a.length,r=b;r<c;++r){if(!(r<s))return A.a(a,r)
if(a[r]===34&&A.rD(a,r,d))return!0}return!1},
u9(a){var s=a.length,r=s-4
if(r<=0)return!1
return A.to(a,0,r,s)},
r4(a,b,c){var s,r,q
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
r3(a,b,c){var s,r,q,p,o=null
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
aI:function aI(a,b,c){this.a=a
this.b=b
this.c=c},
ct:function ct(a,b,c){this.a=a
this.b=b
this.c=c},
bl:function bl(a,b){this.a=a
this.b=b},
cr:function cr(a,b,c,d,e,f,g,h,i,j,k){var _=this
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
cs:function cs(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
k1:function k1(a,b,c,d,e,f,g){var _=this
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
hd:function hd(a,b,c){this.a=a
this.b=b
this.c=c},
e8:function e8(a,b){this.a=a
this.b=b},
ea:function ea(a,b){this.a=a
this.b=b},
ck:function ck(a,b,c,d){var _=this
_.b=a
_.c=b
_.d=c
_.e=d},
hH(a,b){var s,r,q,p
if(a===b)return!0
s=a.length
r=b.length
if(s!==r)return!1
for(q=0;q<s;++q){p=a[q]
if(!(q<r))return A.a(b,q)
if(!J.p(p,b[q]))return!1}return!0},
ng(a,b,c,d,e,f){var s=A.bj(c,t.q),r=e.length===0?B.a9:A.bj(e,t.i)
s=new A.bZ(a,b,d,s,r,J.bz(f)?B.aa:A.bj(f,t.y))
s.iA(a,b,c,d,e,f)
return s},
n3(a){var s=a.length===0?B.ab:A.bj(a,t.g6)
return s.length===0?B.L:new A.e9(null,s)},
pO(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=null,a2=A.i([],t.E)
for(s=t.j,r=J.fz(a3,s),q=r.$ti,r=new A.bW(r,r.gm(0),q.i("bW<D.E>")),p=t.y,o=t.bB,n=t.q,m=t.ad,l=t.nK,k=t.N,q=q.i("D.E");r.v();){j=r.d
if(j==null)j=q.a(j)
i=J.z(j)
h=J.fz(s.a(i.h(j,1)),k)
switch(A.lI(B.aW,A.H(i.h(j,0)),l)){case B.B:if(h.gm(0)===0)A.k(A.ah())
if(h.gm(0)>1)A.k(A.ee())
g=h.h(0,0)
if(g.length===0)A.k(A.a4("Empty slot ID",a1))
f=A.fS([g],!1,k)
f.$flags=3
g=new A.bY(B.B,f,a1)
break
case B.V:g=B.b6
break
case B.T:if(h.gm(0)===0)A.k(A.a4("Empty key path",a1))
f=A.fS(h,!1,k)
f.$flags=3
g=new A.bY(B.T,f,a1)
break
case B.U:g=A.j(i.h(j,2))
if(g<0||g>16777215)A.k(A.aa(g,0,16777215,"rgb",a1))
g=new A.bY(B.U,B.ac,g)
break
default:g=a1}e=A.lI(B.aZ,A.H(i.h(j,3)),o)
d=J.fz(s.a(i.h(j,5)),n)
c=A.lI(B.b2,A.H(i.h(j,4)),m)
b=J.fz(s.a(i.h(j,6)),n)
a=b.$ti
a0=a.i("aw<D.E,h>")
b=A.ac(new A.aw(b,a.i("h(D.E)").a(new A.i_()),a0),a0.i("ap.E"))
B.a.n(a2,A.ng(g,e,d,c,b,J.fz(s.a(i.h(j,7)),p)))}return A.n3(a2)},
as:function as(a,b){this.a=a
this.b=b},
cn:function cn(a,b){this.a=a
this.b=b},
bX:function bX(a,b){this.a=a
this.b=b},
bY:function bY(a,b,c){this.a=a
this.b=b
this.c=c},
bZ:function bZ(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
e9:function e9(a,b){this.a=a
this.b=b},
i0:function i0(){},
i_:function i_(){},
pK(a){return new A.e3(a)},
i7(a,b,c,d,e,f,g,h,i,j,k,l,m){var s,r,q,p
if(l==null?A.lR(a.b,k,j):l)s=d==null?A.pU(a.e.a):d
else s=!1
r=b?1:0
q=s?2:0
p=h<0||m<2?null:A.b7(c,null,!1,t.oi)
return new A.i6(a,c,m,g,i,k,j,e,h,r|q|0,p)},
lR(a,b,c){var s,r,q,p,o,n,m,l,k,j=b+c,i=j-3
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
pU(a){var s,r,q=a.length
for(s=1;s<q;s+=2){r=a[s]
if(!isFinite(r)||Math.abs(r)>1e15)return!1}return!0},
pV(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=a.length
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
eN(a){if(a>34028234663852886e22)return 34028234663852886e22
if(a<-34028234663852886e22)return-34028234663852886e22
return isNaN(a)?0:a},
dw(a,b,c){var s
if(a===b)return a
s=a+(b-a)*c
if(s>34028234663852886e22)return 34028234663852886e22
if(s<-34028234663852886e22)return-34028234663852886e22
return isNaN(s)?a:s},
qR(a){var s,r,q,p,o=a.length
if(o===1){if(0>=o)return A.a(a,0)
s=a[0]
if(s===0)return $.W()
if(s===100)return $.aX()
if(s===1)return $.dg()}else if(o===2){if(0>=o)return A.a(a,0)
r=a[0]
if(1>=o)return A.a(a,1)
q=a[1]
if(r===0&&q===0)return $.bd()
if(r===100&&q===100)return $.cL()}p=new Float32Array(A.aR(a))
return new A.E(p,null,0)},
eM(a,b){return new A.E(a,null,b?2:0)},
qO(){var s,r,q,p=new Float32Array(256)
for(s=0;s<256;++s){r=s/255
q=r<=0.04045?r/12.92:Math.pow((r+0.055)/1.055,2.4)
if(!(s<256))return A.a(p,s)
p[s]=q}return p},
qN(){var s,r,q,p=new Float32Array(4097)
for(s=0;s<=4096;++s){r=s/4096
q=r<=0.0031308?r*12.92:Math.pow(r,0.4166666666666667)*1.055-0.055
if(!(s<4097))return A.a(p,s)
p[s]=q}return p},
m7(a){var s,r,q,p
if(a<=0)return 0
if(a>=1)return 1
if(a<=0.0031308)return a*12.92
s=a*4096
r=B.c.aC(s)
if(r>=4096)return 1
q=$.mM()
if(!(r>=0))return A.a(q,r)
p=q[r]
return p+(q[r+1]-p)*(s-r)},
nH(a){var s
if(!(a>0))s=0
else s=a>=1?1:a
return s},
nG(a,b,c,d,e){var s,r,q
for(s=a.length;d+1<e;){r=B.b.J(d+e,1)
q=b+r
if(!(q>=0&&q<s))return A.a(a,q)
if(a[q]<=c)d=r
else e=r}return d},
qQ(a,b,c,d,e,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=e-3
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
r&2&&A.c(b)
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
r&2&&A.c(b)
if(!(o<b.length))return A.a(b,o)
b[o]=g+(m-g)*a0}},
qP(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=e-3
for(s=a.length,r=b.$flags|0,q=d,p=c,o=0;o<j;){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
n=A.dw(n,a[q],f)
r&2&&A.c(b)
m=b.length
if(!(o<m))return A.a(b,o)
b[o]=n
n=o+1
l=p+1
if(!(l<s))return A.a(a,l)
l=a[l]
k=q+1
if(!(k<s))return A.a(a,k)
k=A.dw(l,a[k],f)
if(!(n<m))return A.a(b,n)
b[n]=k
k=o+2
n=p+2
if(!(n<s))return A.a(a,n)
n=a[n]
l=q+2
if(!(l<s))return A.a(a,l)
l=A.dw(n,a[l],f)
if(!(k<m))return A.a(b,k)
b[k]=l
l=o+3
k=p+3
if(!(k<s))return A.a(a,k)
k=a[k]
n=q+3
if(!(n<s))return A.a(a,n)
n=A.dw(k,a[n],f)
if(!(l<m))return A.a(b,l)
b[l]=n
o+=4
p+=4
q+=4}for(;o<e;++o,++p,++q){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
n=A.dw(n,a[q],f)
r&2&&A.c(b)
if(!(o<b.length))return A.a(b,o)
b[o]=n}},
e3:function e3(a){var _=this
_.a=a
_.b=-1
_.d=_.c=0},
cR:function cR(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null},
i6:function i6(a,b,c,d,e,f,g,h,i,j,k){var _=this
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
E:function E(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=null
_.f=0
_.r=0/0},
fl:function fl(a,b){this.a=a
this.b=b},
kZ(a){var s,r,q,p,o,n,m=[],l=[]
for(s=a.length,r=t.D,q=t.a,p=0;p<a.length;a.length===s||(0,A.a6)(a),++p){o=a[p]
A:{if(r.b(o)){m.push(q.a(o.buffer))
n=o
break A}if(A.n(o)){n=o
break A}if(typeof o=="number"){n=o
break A}if(typeof o=="string"){n=o
break A}if(A.bc(o)){n=o
break A}if(o==null){n=null
break A}n=A.k(A.a4("Unsupported raster worker field",null))}l.push(n)}return new A.w(l,m)},
tN(f5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4=null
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
p=A.n(r)
if(p){A.j(r)
q=b5[2]
n=typeof q=="string"
if(n){A.H(q)
o=b5[7]
b8=t.D
if(b8.b(o)){b8.a(o)
b9=b5[11]
l=A.bc(b9)
if(l){A.aC(b9)
m=b5[1]
j=A.n(m)
if(j){A.j(m)
k=b5[12]
h=A.n(k)
if(h){A.j(k)
i=b5[8]
f=A.n(i)
if(f){A.j(i)
g=b5[6]
d=A.n(g)
if(d){A.j(g)
e=b5[5]
b=A.n(e)
if(b){A.j(e)
c=b5[10]
a0=A.n(c)
if(a0){A.j(c)
a=b5[3]
a2=A.n(a)
if(a2){A.j(a)
a1=b5[4]
b4=A.n(a1)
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
b7=d3}if(A.n(b5)){if(b7)b5=r
else{r=f5.a[14]
b5=r
b7=d3}A.j(b5)
if(p)b8=q
else{q=f5.a[7]
b8=q
p=d4}if(typeof b8=="string"){if(p)b8=q
else{q=f5.a[7]
b8=q
p=d4}A.H(b8)
d6=f5.a
d7=d6[18]
if(A.n(d7)){A.j(d7)
d8=d6[16]
if(A.n(d8)){A.j(d8)
if(n)d9=o
else{o=d6[12]
d9=o
n=!0}e0=t.D
if(e0.b(d9)){a5=e0.a(n?o:d6[12])
e1=d6[22]
if(A.n(e1)){A.j(e1)
e2=d6[1]
if(A.n(e2)){A.j(e2)
if(l)d9=m
else{m=d6[6]
d9=m
l=!0}if(A.n(d9)){a7=A.j(l?m:d6[6])
if(j)d9=k
else{k=d6[23]
d9=k
j=d5}if(A.n(d9)){if(j)d9=k
else{k=d6[23]
d9=k
j=d5}A.j(d9)
e3=d6[19]
if(A.n(e3)){A.j(e3)
e4=d6[17]
if(A.n(e4)){A.j(e4)
if(h)e0=i
else{i=d6[13]
e0=i
h=!0}if(A.n(e0)){a9=A.j(h?i:d6[13])
if(f)e0=g
else{g=d6[11]
e0=g
f=!0}if(A.n(e0)){b0=A.j(f?g:d6[11])
if(d)e0=e
else{e=d6[10]
e0=e
d=!0}if(A.n(e0)){b1=A.j(d?e:d6[10])
if(b)e0=c
else{c=d6[20]
e0=c
b=!0}if(A.n(e0)){b2=A.j(b?c:d6[20])
if(a0)e0=a
else{a=d6[8]
e0=a
a0=!0}if(A.n(e0)){b3=A.j(a0?a:d6[8])
if(a2)e0=a1
else{a1=d6[9]
e0=a1
a2=!0}if(A.n(e0)){c7=A.j(a2?a1:d6[9])
e5=d6[4]
if(A.n(e5)){A.j(e5)
e6=d6[5]
if(A.n(e6)){A.j(e6)
e7=d6[3]
if(A.n(e7)){A.j(e7)
e8=d6[2]
if(A.n(e8)){A.j(e8)
e9=d6[21]
c1=A.n(e9)
if(c1){A.j(e9)
c0=d6[15]
b4=t.nh.b(c0)
d2=e9}d1=e8}d0=e7}c9=e6}c8=e5}}}}}}}c6=e4}c5=e3}a8=d9}}c4=e2}a6=e1}}c3=d8}c2=d7}a4=b8}a3=b5}}}if(b4){b4=c1?c0:f5.a[15]
b4=[4,a3,a4,c2,c3,a5,a6,c4,a7,a8,c5,c6,a9,b0,b1,b2,b3,c7,c8,c9,d0,d1,d2,t.nh.a(b4)]
break A}f0=f4
f1=!1
a3=f4
b4=!1
if(t.e2.b(f5)){d3=!0
if(s)b5=b6
else{b6=f5.a
b5=b6
s=!0}if(1===b5){if(b7)b5=r
else{r=f5.c
b5=r
b7=d3}f1=A.n(b5)
if(f1){if(b7)b5=r
else{r=f5.c
b5=r
b7=d3}A.j(b5)
f0=f5.b
b4=typeof f0=="string"
a3=b5}}}if(b4){b4=[1,a3,A.H(f1?f0:f5.b)]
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
b7=!0}f3=A.n(b5)
if(f3){a3=A.j(b7?r:f5.c)
f2=f5.b
b4=typeof f2=="string"}}}if(b4){b4=[3,a3,A.H(f3?f2:f5.b)]
break A}a4=f4
b4=!1
if(t.b1.b(f5))if(2===(s?b6:f5.a)){if(p)b5=q
else{q=f5.b
b5=q
p=!0}if(typeof b5=="string"){a4=A.H(p?q:f5.b)
if(j)b4=k
else{k=f5.c
b4=k
j=!0}b4=A.n(b4)}}if(b4){b4=[2,a4,A.j(j?k:f5.c)]
break A}b4=A.k(A.a4("Unsupported raster worker reply",f4))}return A.kZ(b4)},
eU:function eU(a){this.a=a},
mC(a,b,c){var s
if(c<=0||b<=1)return 0
s=b-1
return B.b.B(B.c.aC(Math.min(a*c,s)),0,s)},
oC(a,b,c,d,e,f){var s=Math.max(0,c-1),r=Math.max(0,d-1),q=Math.min(a,e+2),p=Math.min(b,f+2),o=a<=64?8:32,n=b<=64?8:32,m=Math.min(a,B.b.a4(q-s+o-1,o)*o),l=Math.min(b,B.b.a4(p-r+n-1,n)*n)
return new A.fg([l,m,Math.min(s,a-m),Math.min(r,b-l)])},
uc(c0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1={},b2=t.S,b3=A.i([],t.fK),b4=t.k2,b5=A.i([],b4),b6=A.i([],b4),b7=A.i([],b4),b8=A.i([],b4),b9=A.i([],b4)
b4=A.i([],b4)
s=t.fa
r=A.i([],s)
q=A.i([],t.n1)
p=A.i([],t.mQ)
o=A.i([],t.fe)
n=t.n
m=A.i([],n)
n=A.i([],n)
l=t.ff
k=A.i([],l)
j=A.i([],l)
l=A.i([],l)
i=A.i([],t.dI)
s=A.i([],s)
h=new Float64Array(4)
g=new Float64Array(4)
f=new Uint8Array(65)
e=new Float64Array(32)
d=new Int32Array(32)
c=new Int32Array(128)
b=A.i([],t.gs)
a=new Int32Array(4)
a0=new Float64Array(64)
a1=$.t!=null
a2=new A.fZ(new A.iH(256,a1,!1,!1),null,new A.Z(t.ng),A.C(b2,t.fd),4194304,b3,new A.Z(t.bR),b5,b6,b7,b8,b9,b4,r,q,p,o,m,n,k,j,l,i,new A.Z(t.hf),new A.Z(t.dl),new A.Z(t.eG),A.C(b2,t.pi),s,h,g,f,e,d,c,b,A.C(b2,t.hG),a,a0)
b3=t.N
a3=A.C(b3,b3)
b4=new Uint8Array(36)
b5=new Uint8Array(16)
b6=new Uint8Array(65536)
b7=new Uint32Array(0)
b8=new Uint8Array(0)
b9=new Uint32Array(0)
s=new Uint8Array(0)
a4=new A.hT(null,6,A.C(b3,t.aP),A.nc(b3),A.C(b3,t.jg),b4,b5,b6,b7,b8,b9,s)
b4=new Int32Array(16384)
a5=new A.ia(b4,new Uint8Array(131072))
a6=A.C(b3,t.i3)
b1.a=b1.b=null
a7=A.C(b3,t.hs)
a8=A.C(b3,b2)
a9=new A.iI()
$.mK()
b2=$.m_.$0()
a9.a=b2
a9.b=null
b0=A.ik(65536)
b1.c=new Uint32Array(0)
b1.d=b1.e=b1.f=0
b1.r=new Uint8Array(0)
b1.w=new Uint32Array(0)
b1.x=null
b2=new A.li(a9)
b3=new A.lh(b1,b0)
b4=new A.lk(b0)
b5=new A.ll(b1,b0)
b6=new A.lx(a6,a8,a7)
b7=new A.lo(a6,a7,a4,a8,a2)
b8=new A.lw(a3,c0)
b9=c0.a
new A.dA(b9,A.m(b9).i("dA<1>")).li(new A.le(b1,a4,a6,a7,a8,a2,b0,c0,new A.ln(a6,a2,a7,a8,a3),a3,b6,b3,b4,b5,b7,b8,a9,b2,a5,new A.lq(c0,a4,new A.lg(),new A.lj(),b5,b7,b3,b0,b6,a6,b8,a5,a9,a2,b2,b4),new A.lv(b1,new Int32Array(7),new A.lm(b1,a2),c0,b0,new A.lp(b1,a6,a7,a8,a2),a4,b3,a6,b8,b6,a9,a2,b5)))},
li:function li(a){this.a=a},
lh:function lh(a,b){this.a=a
this.b=b},
lk:function lk(a){this.a=a},
lg:function lg(){},
lj:function lj(){},
ll:function ll(a,b){this.a=a
this.b=b},
lm:function lm(a,b){this.a=a
this.b=b},
lp:function lp(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lx:function lx(a,b,c){this.a=a
this.b=b
this.c=c},
ly:function ly(a,b){this.a=a
this.b=b},
lo:function lo(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ln:function ln(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lw:function lw(a,b){this.a=a
this.b=b},
lv:function lv(a,b,c,d,e,f,g,h,i,j,k,l,m,n){var _=this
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
lq:function lq(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
lu:function lu(a){this.a=a},
ls:function ls(a,b,c,d,e,f,g,h,i,j,k){var _=this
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
lr:function lr(a,b,c,d,e,f,g,h,i,j){var _=this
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
lt:function lt(a,b,c,d,e,f,g,h,i,j,k){var _=this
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
le:function le(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1){var _=this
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
lf:function lf(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
qf(a,b,c,d,e,f){var s=$.ou
$.ou=s+1
return new A.fW(a,b,s,d,e,c)},
qg(a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=a5.a,b=a5.b,a=a5.d,a0=a5.f,a1=Math.max(1,B.b.J(c,1)),a2=Math.max(1,B.b.J(b,1)),a3=a1*a2,a4=new Uint32Array(a3)
for(s=c-1,r=a0.length,q=b-1,p=0;p<a2;++p){o=Math.min(p*2,q)
n=o*a
m=Math.min(o+1,q)*a
l=p*a1
for(k=0;k<a1;++k){j=Math.min(k*2,s)
i=Math.min(j+1,s)
h=n+j
if(!(h>=0&&h<r))return A.a(a0,h)
g=a0[h]
h=n+i
if(!(h>=0&&h<r))return A.a(a0,h)
f=a0[h]
h=m+j
if(!(h>=0&&h<r))return A.a(a0,h)
e=a0[h]
h=m+i
if(!(h>=0&&h<r))return A.a(a0,h)
d=a0[h]
h=l+k
if(!(h>=0&&h<a3))return A.a(a4,h)
a4[h]=((g&16711935)+(f&16711935)+(e&16711935)+(d&16711935)+131074>>>2&16711935|((g>>>8&16711935)+(f>>>8&16711935)+(e>>>8&16711935)+(d>>>8&16711935)+131074>>>2&16711935)<<8)>>>0}}return A.qf(a1,a2,a4,a1,a5.e,null)},
eb:function eb(a,b){this.a=a
this.b=b},
fW:function fW(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.w=_.r=null},
qU(a){var s,r,q,p,o=a.length
if(o>=8&&a[0]===137&&a[1]===80&&a[2]===78&&a[3]===71&&a[4]===13&&a[5]===10&&a[6]===26&&a[7]===10)return B.aC
s=o>=3
if(s&&a[0]===255&&a[1]===216&&a[2]===255)return B.aD
if(o>=12&&a[0]===82&&a[1]===73&&a[2]===70&&a[3]===70&&a[8]===87&&a[9]===69&&a[10]===66&&a[11]===80)return B.aE
r=!1
if(o>=6)if(a[0]===71)if(a[1]===73)if(a[2]===70)if(a[3]===56){r=a[4]
r=(r===55||r===57)&&a[5]===97}if(r)return B.aF
if(o>=2&&a[0]===66&&a[1]===77)return B.aG
q=s&&a[0]===239&&a[1]===187&&a[2]===191?3:0
for(;;){s=q<o
if(s){r=a[q]
r=r===32||r===9||r===10||r===13}else r=!1
if(!r)break;++q}if(s&&a[q]===60){p=q+256
if(B.m.ae(A.bp(a,q,o<p?o:p).toLowerCase(),"<svg"))return B.a3}return B.a4},
bB:function bB(a,b){this.a=a
this.b=b},
ha:function ha(a,b){this.a=a
this.b=b},
bm:function bm(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hR:function hR(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
oM(a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
if(a5===0)return
b0.aa(a6)
s=a7?a5:a5-1
if(!a8){r=a4.length
if(b1){if(0>=r)return A.a(a4,0)
q=a4[0]
if(1>=r)return A.a(a4,1)
p=a4[1]
b0.t(b2*q+b4*p+b6,b3*q+b5*p+b7)
for(o=1;o<=s;++o,p=f,q=g){n=(o-1)*6
m=(o===a5?0:o)*6
l=n+4
if(!(l>=0&&l<r))return A.a(a4,l)
k=a4[l]
l=n+5
if(!(l>=0&&l<r))return A.a(a4,l)
j=a4[l]
l=m+2
if(!(l<r))return A.a(a4,l)
i=a4[l]
l=m+3
if(!(l<r))return A.a(a4,l)
h=a4[l]
if(!(m<r))return A.a(a4,m)
g=a4[m]
l=m+1
if(!(l<r))return A.a(a4,l)
f=a4[l]
l=Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001
e=b2*g+b4*f
d=b3*g+b5*f
if(l)b0.t(e+b6,d+b7)
else{if(!(n>=0&&n<r))return A.a(a4,n)
c=a4[n]+k
l=n+1
if(!(l<r))return A.a(a4,l)
b=a4[l]+j
a=g+i
a0=f+h
b0.X(b2*q+b4*p+b6,b3*q+b5*p+b7,b2*c+b4*b+b6,b3*c+b5*b+b7,b2*a+b4*a0+b6,b3*a+b5*a0+b7,e+b6,d+b7,a9)}}}else{if(0>=r)return A.a(a4,0)
q=a4[0]
if(1>=r)return A.a(a4,1)
p=a4[1]
b0.t(q,p)
for(o=1;o<=s;++o,p=f,q=g){n=(o-1)*6
m=(o===a5?0:o)*6
l=n+4
if(!(l>=0&&l<r))return A.a(a4,l)
k=a4[l]
l=n+5
if(!(l>=0&&l<r))return A.a(a4,l)
j=a4[l]
l=m+2
if(!(l<r))return A.a(a4,l)
i=a4[l]
l=m+3
if(!(l<r))return A.a(a4,l)
h=a4[l]
if(!(m<r))return A.a(a4,m)
g=a4[m]
l=m+1
if(!(l<r))return A.a(a4,l)
f=a4[l]
if(Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001)b0.t(g,f)
else{if(!(n>=0&&n<r))return A.a(a4,n)
l=a4[n]
e=n+1
if(!(e<r))return A.a(a4,e)
b0.X(q,p,l+k,a4[e]+j,g+i,f+h,g,f,a9)}}}}else if(b1){r=(a7?0:a5-1)*6
l=a4.length
if(!(r>=0&&r<l))return A.a(a4,r)
q=a4[r];++r
if(!(r<l))return A.a(a4,r)
p=a4[r]
b0.t(b2*q+b4*p+b6,b3*q+b5*p+b7)
for(o=1;o<=s;++o,p=f,q=g){a1=a5-o
if(a7){a2=B.b.ac(a1+1,a5)
a3=B.b.ac(a1,a5)
a1=a2}else a3=a1-1
n=a1*6
m=a3*6
r=n+2
if(!(r>=0&&r<l))return A.a(a4,r)
k=a4[r]
r=n+3
if(!(r>=0&&r<l))return A.a(a4,r)
j=a4[r]
r=m+4
if(!(r>=0&&r<l))return A.a(a4,r)
i=a4[r]
r=m+5
if(!(r>=0&&r<l))return A.a(a4,r)
h=a4[r]
if(!(m>=0&&m<l))return A.a(a4,m)
g=a4[m]
r=m+1
if(!(r<l))return A.a(a4,r)
f=a4[r]
r=Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001
e=b2*g+b4*f
d=b3*g+b5*f
if(r)b0.t(e+b6,d+b7)
else{if(!(n>=0&&n<l))return A.a(a4,n)
c=a4[n]+k
r=n+1
if(!(r<l))return A.a(a4,r)
b=a4[r]+j
a=g+i
a0=f+h
b0.X(b2*q+b4*p+b6,b3*q+b5*p+b7,b2*c+b4*b+b6,b3*c+b5*b+b7,b2*a+b4*a0+b6,b3*a+b5*a0+b7,e+b6,d+b7,a9)}}}else{r=(a7?0:a5-1)*6
l=a4.length
if(!(r>=0&&r<l))return A.a(a4,r)
q=a4[r];++r
if(!(r<l))return A.a(a4,r)
p=a4[r]
b0.t(q,p)
for(o=1;o<=s;++o,p=f,q=g){a1=a5-o
if(a7){a2=B.b.ac(a1+1,a5)
a3=B.b.ac(a1,a5)
a1=a2}else a3=a1-1
n=a1*6
m=a3*6
r=n+2
if(!(r>=0&&r<l))return A.a(a4,r)
k=a4[r]
r=n+3
if(!(r>=0&&r<l))return A.a(a4,r)
j=a4[r]
r=m+4
if(!(r>=0&&r<l))return A.a(a4,r)
i=a4[r]
r=m+5
if(!(r>=0&&r<l))return A.a(a4,r)
h=a4[r]
if(!(m>=0&&m<l))return A.a(a4,m)
g=a4[m]
r=m+1
if(!(r<l))return A.a(a4,r)
f=a4[r]
if(Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001)b0.t(g,f)
else{if(!(n>=0&&n<l))return A.a(a4,n)
r=a4[n]
e=n+1
if(!(e<l))return A.a(a4,e)
b0.X(q,p,r+k,a4[e]+j,g+i,f+h,g,f,a9)}}}b0.a7()},
oK(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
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
k=a7.bd(l+1)
k.$flags&2&&A.c(k)
q=k.length
if(0>=q)return A.a(k,0)
k[0]=0
for(j=0;j<l;j=h){i=p+j
h=j+1
g=p+B.b.ac(h,n)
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
k.$flags&2&&A.c(k)
if(!(h<q))return A.a(k,h)
k[h]=f+c}if(!(l<q))return A.a(k,l)
a=k[l]
a0=Math.max(0,a4-s)
a1=Math.min(a,a5-s)
if(a1>a0+1e-7)if(m&&a0<=1e-7&&a1>=a-1e-7){a6.aa(!0)
for(a2=p;a2<o;++a2){q=a3.a
if(!(a2>=0&&a2<q.length))return A.a(q,a2)
q=q[a2]
f=a3.b
if(!(a2<f.length))return A.a(f,a2)
a6.t(q,f[a2])}a6.a7()}else A.ky(a3,p,n,m,k,l,a0,a1,a6,!1,!1)
s+=a
if(s>=a5)break}},
ky(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a5-1
for(s=a4.length,r=0;r<a;){q=B.b.J(r+a,1)
p=q+1
if(!(p<s))return A.a(a4,p)
if(a4[p]<=a6)r=p
else a=q}if(!a9)a8.aa(!1)
o=a1+r
p=r+1
n=a1+B.b.ac(p,a2)
if(!(p>=0&&p<s))return A.a(a4,p)
p=a4[p]
if(!(r>=0&&r<s))return A.a(a4,r)
m=a4[r]
l=p-m
k=l<=1e-12?0:B.c.B((a6-m)/l,0,1)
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
a8.t(j+(p-j)*k,h+(m[n]-h)*k)
for(g=r;g<a5;g=f){f=g+1
if(!(f<s))return A.a(a4,f)
e=a4[f]
d=a1+g
c=a1+B.b.ac(f,a2)
if(a7<=e+1e-9){if(!(g<s))return A.a(a4,g)
p=a4[g]
b=e-p
s=b<=1e-12?0:B.c.B((a7-p)/b,0,1)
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
a8.t(j+(p-j)*s,h+(m[c]-h)*s)
break}p=a0.a
if(!(c>=0&&c<p.length))return A.a(p,c)
p=p[c]
m=a0.b
if(!(c<m.length))return A.a(m,c)
a8.t(p,m[c])}if(!b0)a8.a7()},
tL(b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=b2.length
if(b0===0||!isFinite(b3)||b3<=0||!isFinite(b4))return
s=B.c.ac(b4,b3)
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
h=b6.bd(i+1)
h.$flags&2&&A.c(h)
r=h.length
if(0>=r)return A.a(h,0)
h[0]=0
for(g=0;g<i;g=e){f=m+g
e=g+1
d=m+B.b.ac(e,k)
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
if((a3&1)===0)if(a7>a4+1e-7)if(j&&a4===0){if(a7===a1){b5.aa(!0)
for(a8=m;a8<l;++a8){r=b1.a
if(!(a8>=0&&a8<r.length))return A.a(r,a8)
r=r[a8]
o=b1.b
if(!(a8<o.length))return A.a(o,a8)
b5.t(r,o[a8])}b5.a7()
break}a5=a7}else{a9=a5>0&&a7===a1
A.ky(b1,m,k,j,h,i,a4,a7,b5,!1,a9)
if(a9){A.ky(b1,m,k,!0,h,i,0,a5,b5,!0,!1)
a5=0}}if(a7<=a4){++a6
if(a6>=b0)break}else{a4=a7
a6=0}a3=(a3+1)%b0
a2=b2[a3]
if(!isFinite(a2)||a2<0)a2=0}if(a5>0)A.ky(b1,m,k,!0,h,i,0,a5,b5,!1,!1)}},
bN(a,b,c,d,e,f,g,h,i,j){var s,r,q=f+h,p=g+i,o=q*q+p*p
if(o>1e-12&&j<5){s=1/Math.sqrt(o)
q*=s
p*=s
if(b*(1-(f*q+g*p))>c){r=j+1
A.bN(a,b,c,d,e,f,g,q,p,r)
a.t(d+b*q,e+b*p)
A.bN(a,b,c,d,e,q,p,h,i,r)
return}}if(j===0)a.t(d+b*h,e+b*i)},
ms(a,b,c,d,e,f,g,h,i){A.bN(a,b,c,d,e,f,g,h,i,0)
a.t(d+b*h,e+b*i)},
kQ(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a8?-1:1,d=b.length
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
if(Math.abs(k)<0.0001&&l>0){a.t((j+h)*0.5,(i+g)*0.5)
return}if(k>=0)d=!(k<0.0001&&l<-0.999)
else d=!1
if(d){a.t(j,i)
a.t(a6,a7)
a.t(h,g)
return}if(a3===1){d=1+l
d=d>0.000001&&2<=a1*d}else d=!1
if(d){f=a0/(1+l)
a.t(a6+(n+m)*f,a7+(s+p)*f)}else if(a3===2){a.t(j,i)
if(l<-0.999){A.ms(a,a0,a2,a6,a7,n,s,s,q)
A.ms(a,a0,a2,a6,a7,s,q,m,p)}else A.ms(a,a0,a2,a6,a7,n,s,m,p)}else{a.t(j,i)
a.t(h,g)}},
oJ(e6,e7,e8,e9,f0,f1,f2,f3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5
if(e7<=0)return
if(f3.a)s=f3.hR(e6,e7,e8,e9,f0,f1,f2)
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
c=m.bd(e)
b=l.bd(e)
for(h=e6.a,a=h.length,a0=e6.b,a1=a0.length,a2=c.length,a3=b.length,a4=c.$flags|0,a5=b.$flags|0,a6=g,a7=0;a6<f;++a6){if(!(a6>=0&&a6<a))return A.a(h,a6)
a8=h[a6]
if(!(a6<a1))return A.a(a0,a6)
a9=a0[a6]
if(a7!==0){b0=a7-1
if(!(b0>=0&&b0<a2))return A.a(c,b0)
b1=c[b0]
if(!(b0<a3))return A.a(b,b0)
b0=Math.abs(a8-b1)+Math.abs(a9-b[b0])>=0.000001}else b0=!0
if(b0){a4&2&&A.c(c)
if(!(a7<a2))return A.a(c,a7)
c[a7]=a8
b2=a7+1
a5&2&&A.c(b)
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
if(s){f2.aa(!0)
h=b3+e7
f2.t(h,b4)
A.bN(f2,e7,q,b3,b4,1,0,0,-1,0)
a=b3+k
f2.t(a,b4+j)
A.bN(f2,e7,q,b3,b4,0,-1,-1,0,0)
a0=b4+k
f2.t(b3+j,a0)
A.bN(f2,e7,q,b3,b4,-1,0,0,1,0)
f2.t(a,b4+e7)
A.bN(f2,e7,q,b3,b4,0,1,1,0,0)
f2.t(h,a0)
f2.a7()}else if(p){f2.aa(!0)
h=b3-e7
a=b4-e7
f2.t(h,a)
a0=b4+e7
f2.t(h,a0)
h=b3+e7
f2.t(h,a0)
f2.t(h,a)
f2.a7()}continue}b5=d?a7:a7-1
b6=o.bd(b5)
b7=n.bd(b5)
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
if(c3>1e-9){h&2&&A.c(b6)
if(!(b8<b6.length))return A.a(b6,b8)
b6[b8]=c1/c3
a&2&&A.c(b7)
if(!(b8<b7.length))return A.a(b7,b8)
b7[b8]=c2/c3}else{h&2&&A.c(b6)
if(!(b8<b6.length))return A.a(b6,b8)
b6[b8]=0
a&2&&A.c(b7)
if(!(b8<b7.length))return A.a(b7,b8)
b7[b8]=0}}if(d){f2.aa(!0)
for(c4=b5-1,c5=0;c5<a7;++c5){c6=c5===0?c4:c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kQ(f2,b6,b7,e7,r,q,e9,c6,c5,h,b[c5],!1)}f2.a7()
f2.aa(!0)
for(c5=a7-1;c5>=0;--c5){c7=c5===0?c4:c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kQ(f2,b6,b7,e7,r,q,e9,c5,c7,h,b[c5],!0)}f2.a7()}else{f2.aa(!0)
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
if(p)f2.t(c8-a4,c9-e7*a0)
else f2.t(c8,c9)
for(h=a7-1,c5=1;c5<h;++c5){if(!(c5<a2))return A.a(c,c5)
a0=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kQ(f2,b6,b7,e7,r,q,e9,c5-1,c5,a0,b[c5],!1)}d0=b5-1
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
f2.t(d5+a0,d6+h)
f2.t(d7+a0,d8+h)}else if(s){f2.t(d5,d6)
A.bN(f2,e7,q,d1,d2,h,d3,d3,d4,0)
h=e7*d4
f2.t(d1+a0,d2+h)
a0=-d3
A.bN(f2,e7,q,d1,d2,d3,d4,d4,a0,0)
f2.t(d1+h,d2+e7*a0)}else{f2.t(d5,d6)
f2.t(d7,d8)}for(c5=a7-2;c5>=1;c5=d9){d9=c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kQ(f2,b6,b7,e7,r,q,e9,c5,d9,h,b[c5],!0)}e0=c[0]
e1=b[0]
e2=b6[0]
e3=b7[0]
h=-e3
a=e7*h
e4=e0-a
a0=e7*e2
e5=e1-a0
if(p)f2.t(e4-a0,e5-e7*e3)
else if(s){f2.t(e4,e5)
a1=-e2
A.bN(f2,e7,q,e0,e1,e3,a1,a1,h,0)
f2.t(e0+e7*a1,e1+a)
A.bN(f2,e7,q,e0,e1,a1,h,h,e2,0)
f2.t(e0+a,e1+a0)}else f2.t(e4,e5)
f2.a7()}}},
iL:function iL(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null},
nk(a,b){var s,r=B.b.bs(1,B.b.gkG(2*b-1)),q=a.length
if(q>=r)s=q>8192&&q>4*r
else s=!0
if(s)return new Int32Array(r)
B.f.ar(a,0,q,0)
return a},
tE(a,b,c,d,e){var s,r,q,p,o
if(a===d||b===d)throw A.b(A.a4("Polygon result must be distinct from the inputs",null))
d.p(0)
if(c===1){d.aK(a,1,0,0,1,0,0)
d.aK(b,1,0,0,1,0,0)
return!0}s=A.ov(a)
r=s==null
if(!r&&!isFinite(s.a[0]))return!1
q=A.ov(b)
p=q==null
if(!p&&!isFinite(q.a[0]))return!1
if(r){if(c===3||c===4||p)return!0
return A.mr(a,b,c,d,e,!1,!1)}if(p){if(c===4)return!0
return A.mr(a,b,c,d,e,!1,!1)}r=s.a
p=r[2]
o=q.a
if((p<o[0]-0.000006||o[2]<r[0]-0.000006||r[3]<o[1]-0.000006||o[3]<r[1]-0.000006)&&c===4)return!0
return A.mr(a,b,c,d,e,!1,!1)},
ov(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
for(s=a1.r,r=a1.a,q=r.length,p=a1.b,o=p.length,n=a1.c,m=n.length,l=a1.d,k=l.length,j=1/0,i=1/0,h=-1/0,g=-1/0,f=0,e=0;e<s;++e){if(!(e<m))return A.a(n,e)
d=n[e]
if(!(e<k))return A.a(l,e)
c=l[e]
if(c-d<3)continue;++f
for(b=d;b<c;++b){if(!(b>=0&&b<q))return A.a(r,b)
a=r[b]
if(!(b<o))return A.a(p,b)
a0=p[b]
if(!isFinite(a)||!isFinite(a0)||Math.abs(a)>1e7||Math.abs(a0)>1e7)return B.bM
if(a<j)j=a
if(a0<i)i=a0
if(a>h)h=a
if(a0>g)g=a0}}if(f===0||!isFinite(j))return null
return new A.bv([j,i,h,g])},
mr(q4,q5,q6,q7,q8,q9,r0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1,o2,o3,o4,o5,o6,o7,o8,o9,p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,q0,q1,q2,q3={}
q3.a=q3.b=0
s=q8.z
B.a.p(s)
r=new A.kK(q3,q8)
if(!r.$2(q4,1)||!r.$2(q5,0))return!1
q=q3.b
if(q===0)return!0
p=q8.a
o=q8.b
if(q<=32)for(q=p.length,n=o.length,m=1;m<q3.b;++m){if(!(m<q))return A.a(p,m)
l=p[m]
if(!(m<n))return A.a(o,m)
k=o[m]
for(j=s.length,i=m;i>0;i=h){h=i-1
if(!(h<j))return A.a(s,h)
g=s[h]
if(!(g<q))return A.a(p,g)
f=B.c.aB(p[g],l)
if(f>=0)if(f===0){if(!(g<n))return A.a(o,g)
e=B.c.aB(o[g],k)<=0}else e=!1
else e=!0
if(e)break
if(!(i<j))return A.a(s,i)
s[i]=g}B.a.j(s,i,m)}else B.a.bt(s,new A.kL(p,o))
d=q8.Q
c=q8.as
b=!1
if(q6===2)if(q5.r===0){if(q4.r===1){q=q3.b
if(q===q4.f){n=q4.c
if(0>=n.length)return A.a(n,0)
if(n[0]===0){n=q4.d
if(0>=n.length)return A.a(n,0)
q=n[0]===q}else q=b}else q=b}else q=b
b=q}for(q=d.$flags|0,n=d.length,j=c.$flags|0,a=0,a0=0,a1=0;e=q3.b,a1<e;++a1){if(!(a1<s.length))return A.a(s,a1)
m=s[a1]
e=q8.a
if(!(m<e.length))return A.a(e,m)
a2=e[m]
e=q8.b
if(!(m<e.length))return A.a(e,m)
a3=e[m]
e=q8.c
if(!(m<e.length))return A.a(e,m)
a4=e[m]
e=q8.d
if(!(m<e.length))return A.a(e,m)
a5=e[m]
e=q8.e
if(!(m<e.length))return A.a(e,m)
a6=e[m]
e=q8.f
if(!(m<e.length))return A.a(e,m)
a7=e[m]
a8=a4-a2
a9=a5-a3
b0=a8*a8+a9*a9
if(b&&b0<=36000000000000005e-27)b=!1
b1=1/Math.sqrt(b0)
j&2&&A.c(c)
e=c.length
if(!(m<e))return A.a(c,m)
c[m]=b1
b2=B.c.B(0.0000025*b1,1e-12,0.49)
for(b3=0.000006*b1,b4=a6-0.000006,b5=a2-0.000006,b6=1/b0,b7=1-b2,b8=1+b3,b9=-b3,c0=0,c1=0;c1<a;++c1){if(!(c1<n))return A.a(d,c1)
i=d[c1]
c2=q8.c
if(!(i>=0&&i<c2.length))return A.a(c2,i)
c3=c2[i]
if(c3<b5)continue
c4=c0+1
q&2&&A.c(d)
if(!(c0<n))return A.a(d,c0)
d[c0]=i
c2=q8.f
if(!(i<c2.length))return A.a(c2,i)
c5=c2[i]
c2=q8.e
if(!(i<c2.length))return A.a(c2,i)
c6=c2[i]
if(c5<b4||a7<c6-0.000006){c0=c4
continue}c2=q8.a
if(!(i<c2.length))return A.a(c2,i)
c7=c2[i]
c2=q8.b
if(!(i<c2.length))return A.a(c2,i)
c8=c2[i]
c2=q8.d
if(!(i<c2.length))return A.a(c2,i)
c9=c2[i]
d0=c3-c7
d1=c9-c8
if(!(i<e))return A.a(c,i)
d2=c[i]
d3=B.c.B(0.0000025*d2,1e-12,0.49)
d4=a8*d1-a9*d0
d5=d4*b1*d2
if(b){d6=Math.abs(m-i)
c2=d6!==1&&d6!==q3.b-1||Math.abs(d5)<=0.00000101
b=!c2}c2=Math.abs(d5)
if(c2<=0.000001){d7=c7-a2
d8=c8-a3
d9=Math.abs(d7*a9-d8*a8)*b1
e0=c3-a2
e1=c9-a3
e2=Math.abs(e0*a9-e1*a8)*b1
e3=a2-c7
e4=a3-c8
e5=Math.abs(e3*d1-e4*d0)*d2
e6=a4-c7
e7=a5-c8
e8=Math.abs(e6*d1-e7*d0)*d2
e9=d9<=0.000006
if(e9||e2<=0.000006||e5<=0.000006||e8<=0.000006){f0=1/(d0*d0+d1*d1)
if(e9){f1=(d7*a8+d8*a9)*b6
if(f1>b2&&f1<b7){++a0
if(a0>32768)return!1
q8.bx(m,f1)}}if(e2<=0.000006){f1=(e0*a8+e1*a9)*b6
if(f1>b2&&f1<b7){++a0
if(a0>32768)return!1
q8.bx(m,f1)}}if(e5<=0.000006){f2=(e3*d0+e4*d1)*f0
if(f2>d3&&f2<1-d3){++a0
if(a0>32768)return!1
q8.bx(i,f2)}}if(e8<=0.000006){f2=(e6*d0+e7*d1)*f0
if(f2>d3&&f2<1-d3){++a0
if(a0>32768)return!1
q8.bx(i,f2)}}}if(!(d9<=0.0000025&&e2<=0.0000025))f3=e5<=0.0000025&&e8<=0.0000025
else f3=!0
if(f3||c2<=1e-13){c0=c4
continue}}c2=!0
if(!(a2===c7&&a3===c8))if(!(a4===c3&&a5===c9))if(!(a2===c3&&a3===c9))c2=a4===c7&&a5===c8
if(c2){c0=c4
continue}f4=c7-a2
f5=c8-a3
f6=1/d4
f1=(f4*d1-f5*d0)*f6
f2=(f4*a9-f5*a8)*f6
f7=0.000006*d2
if(f1>=b9&&f1<=b8&&f2>=-f7&&f2<=1+f7){f8=B.c.B(f1,0,1)
f9=B.c.B(f2,0,1)
c2=a2+f8*a8-(c7+f9*d0)
d7=a3+f8*a9-(c8+f9*d1)
if(c2*c2+d7*d7<=14400000000000002e-26){if(f8>b2&&f8<b7){++a0
if(a0>32768)return!1
q8.bx(m,f8)}if(f9>d3&&f9<1-d3){++a0
if(a0>32768)return!1
q8.bx(i,f9)}}}c0=c4}q&2&&A.c(d)
if(!(c0<n))return A.a(d,c0)
d[c0]=m
a=c0+1}if(b&&a0===0){l=q4.a
k=q4.b
for(s=l.length,q=k.length,g0=0,m=1;m<e;++m){if(!(m<s))return A.a(l,m)
n=l[m]
if(!(g0>=0&&g0<s))return A.a(l,g0)
j=l[g0]
if(!(n<j))if(n===j){if(!(m<q))return A.a(k,m)
n=k[m]
if(!(g0<q))return A.a(k,g0)
n=n<k[g0]}else n=!1
else n=!0
if(n)g0=m}g=g0===0?e-1:g0-1
g1=g0+1
if(g1===e)g1=0
if(!(g0>=0&&g0<s))return A.a(l,g0)
n=l[g0]
if(!(g>=0&&g<s))return A.a(l,g)
j=l[g]
if(!(g1>=0&&g1<q))return A.a(k,g1)
e=k[g1]
if(!(g0<q))return A.a(k,g0)
b4=k[g0]
if(!(g<q))return A.a(k,g)
b5=k[g]
if(!(g1<s))return A.a(l,g1)
b7=l[g1]
q7.aa(!0)
if(0>=s)return A.a(l,0)
b8=l[0]
if(0>=q)return A.a(k,0)
q7.t(b8,k[0])
for(n=(n-j)*(e-b4)-(b4-b5)*(b7-n)>0,m=1;j=q3.b,m<j;++m){i=n?m:j-m
if(!(i>=0&&i<s))return A.a(l,i)
j=l[i]
if(!(i<q))return A.a(k,i)
q7.t(j,k[i])}q7.a7()
return!0}q3.c=0
q8.CW=A.nk(q8.CW,2*e+a0)
q8.cy=A.nk(q8.cy,e+a0)
s=q8.cx
q=q8.CW
n=q.length
j=n/2|0
if(s.length!==j)s=q8.cx=new Int32Array(j)
g2=new A.kN(q3,n-1,q,s,q8)
g3=q8.db
B.a.p(g3)
g4=q8.dx
B.a.p(g4)
g5=q8.dy
B.a.p(g5)
g6=q8.fr
B.a.p(g6)
g7=q8.cy
for(j=q8.at,m=0;m<q3.b;++m){e=q8.a
if(!(m<e.length))return A.a(e,m)
g8=e[m]
e=q8.b
if(!(m<e.length))return A.a(e,m)
g9=e[m]
e=q8.c
if(!(m<e.length))return A.a(e,m)
h0=e[m]
e=q8.d
if(!(m<e.length))return A.a(e,m)
h1=e[m]
e=q8.x
if(!(m<e.length))return A.a(e,m)
h2=e[m]
e=q8.r
if(!(m<e.length))return A.a(e,m)
h3=e[m]
e=q8.w
if(!(m<e.length))return A.a(e,m)
h4=e[m]
e=h2===1
h5=e?h3:h4
h6=e?h4:h3
b4=q8.y
if(!(m<b4.length))return A.a(b4,m)
h7=b4[m]!==0
if(!(m<j.length))return A.a(j,m)
h8=j[m]
h9=g2.$3(g8,g9,h5)
if(h8!=null&&h8.length!==0){B.a.d9(h8)
for(b4=h0-g8,b5=h1-g9,i0=0,i1=0;i1<h8.length;++i1){f1=h8[i1]
if(f1-i0<=1e-9||1-f1<=1e-9)continue
i2=e?f1:1-f1
i3=g2.$3(g8+b4*f1,g9+b5*f1,h3+i2)
if(i3!==h9){b7=q8.ax
b8=q8.ay
b9=h7?h2:0
if(!A.o7(h9,i3,b9,h7?0:h2,b7,b8,g3,g4,g5,g6,g7))return!1
i0=f1
h9=i3}}}i4=g2.$3(h0,h1,h6)
if(i4!==h9){e=q8.ax
b4=q8.ay
b5=h7?h2:0
if(!A.o7(h9,i4,b5,h7?0:h2,e,b4,g3,g4,g5,g6,g7))return!1}}i5=q8.ax
i6=q8.ay
i7=q8.ch
i8=g3.length
if(i8===0)return!0
i9=q8.fx
B.a.p(i9)
j0=q8.fy
B.a.p(j0)
j1=q8.go
B.a.p(j1)
j2=q8.id
B.a.p(j2)
for(j=i6.length,e=i5.length,j3=0;j3<i8;++j3){if(!(j3<g5.length))return A.a(g5,j3)
if(g5[j3]===0){if(!(j3<g6.length))return A.a(g6,j3)
b4=g6[j3]===0}else b4=!1
if(b4)continue
if(!(j3<g3.length))return A.a(g3,j3)
f2=g3[j3]
if(!(j3<g4.length))return A.a(g4,j3)
j4=g4[j3]
if(!(j4>=0&&j4<e))return A.a(i5,j4)
b4=i5[j4]
if(!(f2>=0&&f2<e))return A.a(i5,f2)
j5=b4-i5[f2]
if(!(j4<j))return A.a(i6,j4)
b4=i6[j4]
if(!(f2<j))return A.a(i6,f2)
if(j5>=Math.abs(b4-i6[f2]))B.a.n(j1,j3)
else B.a.n(j2,j3)
if(j5>0)B.a.n(i9,j3)
if(i6[f2]!==i6[j4])B.a.n(j0,j3)}if(j1.length===0&&j2.length===0)return!0
j6=q8.e
j6=i8<=j6.length?j6:J.pr(B.f.gaR(q))
if(j1.length!==0){for(b4=i9.length,b5=g3.length,b7=j6.$flags|0,j7=0;j7<b4;++j7){j3=i9[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b8=g3[j3]
if(!(b8>=0&&b8<e))return A.a(i5,b8)
b8=i5[b8]
b7&2&&A.c(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=b8}A.kO(i9,j6,g7,!1)
for(b4=j1.length,b5=g3.length,b8=g4.length,j7=0;j7<b4;++j7){j3=j1[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b9=g3[j3]
if(!(b9>=0&&b9<e))return A.a(i5,b9)
b9=i5[b9]
if(!(j3<b8))return A.a(g4,j3)
c2=g4[j3]
if(!(c2>=0&&c2<e))return A.a(i5,c2)
c2=i5[c2]
b7&2&&A.c(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=b9+c2}A.kO(j1,j6,g7,!0)}if(j2.length!==0){for(b4=j0.length,b5=g3.length,b7=g4.length,b8=j6.$flags|0,j7=0;j7<b4;++j7){j3=j0[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b9=g3[j3]
if(!(b9>=0&&b9<j))return A.a(i6,b9)
b9=i6[b9]
if(!(j3<b7))return A.a(g4,j3)
c2=g4[j3]
if(!(c2>=0&&c2<j))return A.a(i6,c2)
c2=Math.min(b9,i6[c2])
b8&2&&A.c(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=c2}A.kO(j0,j6,g7,!1)
for(b4=j2.length,b5=g3.length,b7=g4.length,j7=0;j7<b4;++j7){j3=j2[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b9=g3[j3]
if(!(b9>=0&&b9<j))return A.a(i6,b9)
b9=i6[b9]
if(!(j3<b7))return A.a(g4,j3)
c2=g4[j3]
if(!(c2>=0&&c2<j))return A.a(i6,c2)
c2=i6[c2]
b8&2&&A.c(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=b9+c2}A.kO(j2,j6,g7,!0)}b4=g7.length
j8=b4>>>1
j9=n>>>1
q3.d=0
k0=new A.kJ(q3,g7,j8,q,j9)
k1=i9.length
for(b5=s.$flags|0,b7=s.length,k2=0,k3=0,a1=0;a1<j1.length;++a1,k2=c0){j3=j1[a1]
b8=g3.length
if(!(j3>=0&&j3<b8))return A.a(g3,j3)
f2=g3[j3]
b9=g4.length
if(!(j3<b9))return A.a(g4,j3)
j4=g4[j3]
if(!(f2>=0&&f2<e))return A.a(i5,f2)
k4=i5[f2]
if(!(j4>=0&&j4<e))return A.a(i5,j4)
f4=i5[j4]
if(!(f2<j))return A.a(i6,f2)
k5=i6[f2]
if(!(j4<j))return A.a(i6,j4)
k6=0.5*(k4+f4)
k7=0.5*(k5+i6[j4])
for(c2=i9.length;k3<k1;k2=k9){if(!(k3>=0&&k3<c2))return A.a(i9,k3)
k8=i9[k3]
if(!(k8>=0&&k8<b8))return A.a(g3,k8)
d7=g3[k8]
if(!(d7>=0&&d7<e))return A.a(i5,d7)
if(i5[d7]>k6)break
k9=k2+1
b5&2&&A.c(s)
if(!(k2>=0&&k2<b7))return A.a(s,k2)
s[k2]=k8;++k3}for(c2=g5.length,d7=g6.length,l0=0,l1=0,c0=0,c1=0;c1<k2;++c1){if(!(c1<b7))return A.a(s,c1)
l2=s[c1]
if(!(l2>=0&&l2<b8))return A.a(g3,l2)
d8=g3[l2]
if(!(d8>=0&&d8<e))return A.a(i5,d8)
l3=i5[d8]
if(!(l2<b9))return A.a(g4,l2)
e0=g4[l2]
if(!(e0>=0&&e0<e))return A.a(i5,e0)
l4=i5[e0]
if(l4<=k6)continue
c4=c0+1
b5&2&&A.c(s)
if(!(c0<b7))return A.a(s,c0)
s[c0]=l2
if(l2===j3){c0=c4
continue}if(!(d8<j))return A.a(i6,d8)
l5=i6[d8]
if(!(e0<j))return A.a(i6,e0)
if((k6-l3)*(i6[e0]-l5)<(k7-l5)*(l4-l3)){if(!(l2<c2))return A.a(g5,l2)
l0+=g5[l2]
if(!(l2<d7))return A.a(g6,l2)
l1+=g6[l2]}c0=c4}if(!(j3<c2))return A.a(g5,j3)
b8=g5[j3]
if(!(j3<d7))return A.a(g6,j3)
d7=g6[j3]
l6=A.kx(l0!==0,l1!==0,q6)
l7=A.kx(l0+b8!==0,l1+d7!==0,q6)
if(l6===l7)continue
if(l7)k0.$2(f2,j4)
else k0.$2(j4,f2)}l8=j0.length
for(k2=0,l9=0,a1=0;a1<j2.length;++a1,k2=c0){j3=j2[a1]
b8=g3.length
if(!(j3>=0&&j3<b8))return A.a(g3,j3)
f2=g3[j3]
b9=g4.length
if(!(j3<b9))return A.a(g4,j3)
j4=g4[j3]
if(!(f2>=0&&f2<e))return A.a(i5,f2)
k4=i5[f2]
if(!(j4>=0&&j4<e))return A.a(i5,j4)
f4=i5[j4]
if(!(f2<j))return A.a(i6,f2)
k5=i6[f2]
if(!(j4<j))return A.a(i6,j4)
f5=i6[j4]
k6=0.5*(k4+f4)
k7=0.5*(k5+f5)
for(c2=j0.length;l9<l8;k2=k9){if(!(l9>=0&&l9<c2))return A.a(j0,l9)
k8=j0[l9]
if(!(k8>=0&&k8<b8))return A.a(g3,k8)
m0=g3[k8]
if(!(k8<b9))return A.a(g4,k8)
m1=g4[k8]
if(!(m0>=0&&m0<j))return A.a(i6,m0)
d7=i6[m0]
if(!(m1>=0&&m1<j))return A.a(i6,m1)
if(Math.min(d7,i6[m1])>k7)break
k9=k2+1
b5&2&&A.c(s)
if(!(k2>=0&&k2<b7))return A.a(s,k2)
s[k2]=k8;++l9}for(c2=g5.length,d7=g6.length,m2=0,m3=0,c0=0,c1=0;c1<k2;++c1){if(!(c1<b7))return A.a(s,c1)
l2=s[c1]
if(!(l2>=0&&l2<b8))return A.a(g3,l2)
m4=g3[l2]
if(!(l2<b9))return A.a(g4,l2)
m5=g4[l2]
if(!(m4>=0&&m4<j))return A.a(i6,m4)
l5=i6[m4]
if(!(m5>=0&&m5<j))return A.a(i6,m5)
m6=i6[m5]
if((l5>m6?l5:m6)<=k7)continue
c4=c0+1
b5&2&&A.c(s)
if(!(c0<b7))return A.a(s,c0)
s[c0]=l2
if(l2===j3){c0=c4
continue}if(!(m4<e))return A.a(i5,m4)
l3=i5[m4]
if(!(m5<e))return A.a(i5,m5)
l4=i5[m5]
m7=l5<m6?1:-1
m8=(k7-l5)*(l4-l3)
m9=(k6-l3)*(m6-l5)
if(m7===1?m8<m9:m8>m9){if(!(l2<c2))return A.a(g5,l2)
m2-=g5[l2]*m7
if(!(l2<d7))return A.a(g6,l2)
m3-=g6[l2]*m7}c0=c4}n0=k5<f5?1:-1
if(!(j3<c2))return A.a(g5,j3)
b8=g5[j3]
if(!(j3<d7))return A.a(g6,j3)
d7=g6[j3]
n1=A.kx(m2!==0,m3!==0,q6)
if(n1===A.kx(m2-b8*n0!==0,m3-d7*n0!==0,q6))continue
if(n1===(n0===1))k0.$2(f2,j4)
else k0.$2(j4,f2)}B.f.ar(q,0,q3.c,-1)
for(m=q3.d-1,b8=g7.$flags|0,b9=q.$flags|0;m>=0;--m){c2=j8+m
if(!(c2<b4))return A.a(g7,c2)
f2=g7[c2]
if(!(f2>=0&&f2<n))return A.a(q,f2)
c2=q[f2]
b8&2&&A.c(g7)
if(!(m<b4))return A.a(g7,m)
g7[m]=c2
b9&2&&A.c(q)
q[f2]=m}n2=q8.k1
B.a.p(n2)
n3=q8.k2
B.a.p(n3)
n4=q8.k3
B.a.p(n4)
n5=q8.k4
B.a.p(n5)
n6=q8.ok
B.a.p(n6)
n7=q8.p1
B.a.p(n7)
n8=q8.p2
B.a.p(n8)
for(b9=i7.length,n9=0,o0=0;c2=q3.d,o0<c2;++o0){d7=j8+o0
if(!(d7<b4))return A.a(g7,d7)
o1=g7[d7]
if(o1<0)continue
o2=c2+1
for(o3=o0,o4=n9;o5=o2-1,o6=!1,o2>0;o2=o5,o3=o8,o4=o7){c2=j8+o3
if(!(c2>=0&&c2<b4))return A.a(g7,c2)
f2=g7[c2]
d7=j9+o3
if(!(d7>=0&&d7<n))return A.a(q,d7)
j4=q[d7]
b8&2&&A.c(g7)
g7[c2]=-1
o7=o4+1
b5&2&&A.c(s)
if(!(o4>=0&&o4<b7))return A.a(s,o4)
s[o4]=f2
if(j4===o1){o4=o7
o6=!0
break}if(!(j4>=0&&j4<n))return A.a(q,j4)
k8=q[j4]
o8=-1
o9=0
while(k8!==-1){c2=j8+k8
if(!(c2>=0&&c2<b4))return A.a(g7,c2)
if(g7[c2]>=0){++o9
o8=k8}if(!(k8>=0&&k8<b4))return A.a(g7,k8)
k8=g7[k8]}if(o9===0){o4=o7
break}if(o9>1){if(!(f2>=0&&f2<j))return A.a(i6,f2)
c2=i6[f2]
if(!(j4<j))return A.a(i6,j4)
d7=i6[j4]
if(!(f2<e))return A.a(i5,f2)
d8=i5[f2]
if(!(j4<e))return A.a(i5,j4)
p0=Math.atan2(c2-d7,d8-i5[j4])
k8=q[j4]
p1=1/0
while(k8!==-1){A:{c2=j8+k8
if(!(c2>=0&&c2<b4))return A.a(g7,c2)
if(g7[c2]<0)break A
c2=j9+k8
if(!(c2>=0&&c2<n))return A.a(q,c2)
p2=q[c2]
if(!(p2>=0&&p2<j))return A.a(i6,p2)
c2=i6[p2]
d7=i6[j4]
if(!(p2<e))return A.a(i5,p2)
p3=p0-Math.atan2(c2-d7,i5[p2]-i5[j4])
while(p3<=0)p3+=6.283185307179586
if(p3<p1){p1=p3
o8=k8}}if(!(k8>=0&&k8<b4))return A.a(g7,k8)
k8=g7[k8]}}}if(!o6||o4-n9<3){q7.x=q7.w=q7.r=q7.f=0
return q7.y=!1}p4=o4-n9
if(!(n9>=0&&n9<b7))return A.a(s,n9)
c2=s[n9]
if(!(c2>=0&&c2<b9))return A.a(i7,c2)
p5=i7[c2]
if(!(c2<e))return A.a(i5,c2)
p6=i5[c2]
if(!(c2<j))return A.a(i6,c2)
p7=i6[c2]
for(p8=0,m=1;m<p4;++m){c2=n9+m
if(!(c2<b7))return A.a(s,c2)
p9=s[c2]
if(!(p9>=0&&p9<b9))return A.a(i7,p9)
q0=i7[p9]
if(!(p9<e))return A.a(i5,p9)
l=i5[p9]
if(!(p9<j))return A.a(i6,p9)
k=i6[p9]
c2=!0
if(!(q0<p5))if(q0===p5){if(!(k<p7))c2=k===p7&&l<p6}else c2=!1
if(c2){p7=k
p6=l
p5=q0
p8=m}}B.a.n(n8,n8.length)
B.a.n(n2,n9)
B.a.n(n3,o4)
B.a.n(n4,p8)
B.a.n(n5,p5)
B.a.n(n6,p6)
B.a.n(n7,p7)
n9=o4}B.a.bt(n8,new A.kM(n5,n7,n6))
for(q1=0;q1<n8.length;++q1){q2=n8[q1]
if(!(q2<n2.length))return A.a(n2,q2)
q=n2[q2]
if(!(q2<n3.length))return A.a(n3,q2)
n=n3[q2]
if(!(q2<n4.length))return A.a(n4,q2)
A.rJ(s,q,n,n4[q2],i5,i6,q7)}return!0},
kO(a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=a7.length
if(b0&&a6>32)for(s=a9.$flags|0,r=0;r<a6;++r){q=a6+r
p=a7[r]
s&2&&A.c(a9)
if(!(q<a9.length))return A.a(a9,q)
a9[q]=p}for(s=a8.length,o=0;o<a6;o=n){n=o+16
m=Math.min(n,a6)
for(r=o+1;r<m;++r){if(!(r<a6))return A.a(a7,r)
l=a7[r]
if(!(l>=0&&l<s))return A.a(a8,l)
k=a8[l]
q=k===0
p=1/k<0
j=r
for(;;){i=!1
if(j>o){h=j-1
if(!(h<a6))return A.a(a7,h)
h=a7[h]
if(!(h>=0&&h<s))return A.a(a8,h)
h=a8[h]
if(!(h>k)){if(h===0)if(q)if(p)i=!(1/h<0)}else i=!0}if(!i)break
g=j-1
if(!(g>=0&&g<a6))return A.a(a7,g)
i=a7[g]
if(!(j>=0&&j<a6))return A.a(a7,j)
a7[j]=i
j=g}if(!(j>=0&&j<a6))return A.a(a7,j)
a7[j]=l}}for(q=a9.length,p=a9.$flags|0,f=16;f<a6;f*=2)for(i=2*f,o=0;e=o+f,e<a6;o+=i){h=e-1
d=a7.length
if(!(h>=0&&h<d))return A.a(a7,h)
h=a7[h]
if(!(h>=0&&h<s))return A.a(a8,h)
h=a8[h]
if(!(e>=0&&e<d))return A.a(a7,e)
c=a7[e]
if(!(c>=0&&c<s))return A.a(a8,c)
c=a8[c]
if(!(h>c)){b=!1
if(h===0)if(c===0)if(1/c<0)h=!(1/h<0)
else h=b
else h=b
else h=b}else h=!0
if(!h)continue
m=Math.min(e+f,a6)
for(r=o;r<e;++r){if(!(r<d))return A.a(a7,r)
h=a7[r]
p&2&&A.c(a9)
if(!(r<q))return A.a(a9,r)
a9[r]=h}a=o
a0=e
a1=a
for(;;){if(!(a1<e&&a0<m))break
if(!(a1<q))return A.a(a9,a1)
h=a9[a1]
if(!(h>=0&&h<s))return A.a(a8,h)
d=a8[h]
c=a7.length
if(!(a0<c))return A.a(a7,a0)
b=a7[a0]
if(!(b>=0&&b<s))return A.a(a8,b)
a2=a8[b]
if(!(d>a2)){a3=!1
if(d===0)if(a2===0)if(1/a2<0)d=!(1/d<0)
else d=a3
else d=a3
else d=a3}else d=!0
a4=a+1
if(d){++a0
if(!(a<c))return A.a(a7,a)
a7[a]=b}else{++a1
B.a.j(a7,a,h)}a=a4}for(;a1<e;a=a4,a1=a5){a4=a+1
a5=a1+1
if(!(a1<q))return A.a(a9,a1)
B.a.j(a7,a,a9[a1])}}if(b0&&a6>32)for(p=a7.length,r=1;r<a6;++r){if(!(r<p))return A.a(a7,r)
i=a7[r]
if(!(i>=0&&i<s))return A.a(a8,i)
i=a8[i]
h=r-1
if(!(h<p))return A.a(a7,h)
h=a7[h]
if(!(h>=0&&h<s))return A.a(a8,h)
if(i===a8[h]){for(j=0;j<a6;++j){s=a6+j
if(!(s<q))return A.a(a9,s)
B.a.j(a7,j,a9[s])}B.a.bt(a7,new A.kP(a8))
break}}},
kx(a,b,c){var s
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
te(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
mg(a,b){var s=a^B.b.S(a,4294967296)
return(s&65535)*b+(((s>>>16)*b&65535)<<16>>>0)>>>0&2147483647},
o7(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=a1.length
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
B.a.j(a5,e,a5[e]+m)
if(!(e<a6.length))return A.a(a6,e)
B.a.j(a6,e,a6[e]+n)
return!0}h=(h+1&j)>>>0}if(r>=32768)return!1
B.a.n(a3,k)
B.a.n(a4,l)
B.a.n(a5,m)
B.a.n(a6,n)
a7.$flags&2&&A.c(a7)
a7[h]=r+1
return!0},
rJ(a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=a5-a4
a9.aa(!0)
s=a4+a6
for(r=a3.length,q=a7.length,p=a8.length,o=0,n=0,m=0,l=0;l<a2;++l){if(!(s<r))return A.a(a3,s)
k=a3[s]
if(!(k>=0&&k<q))return A.a(a7,k)
j=a7[k]
if(!(k<p))return A.a(a8,k)
i=a8[k];++s
if(s===a5)s=a4
if(!(s<r))return A.a(a3,s)
h=a3[s]
if(!(h>=0&&h<q))return A.a(a7,h)
g=a7[h]
if(!(h<p))return A.a(a8,h)
f=a8[h]
if(m>0){e=j-o
d=i-n
c=g-j
b=f-i
a=Math.sqrt(e*e+d*d)
a0=Math.sqrt(c*c+b*b)
if(a>0&&a0>0){a1=a*a0
if((e*c+d*b)/a1>0.999999&&Math.abs(e*b-d*c)/a1<=0.000001)continue}}a9.t(j,i);++m
n=i
o=j}a9.a7()},
ir:function ir(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var _=this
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
_.p2=b5},
kK:function kK(a,b){this.a=a
this.b=b},
kL:function kL(a,b){this.a=a
this.b=b},
kN:function kN(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
kJ:function kJ(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
kM:function kM(a,b,c){this.a=a
this.b=b
this.c=c},
kP:function kP(a){this.a=a},
bE(a,b){var s=new Float32Array(b),r=new Float32Array(b),q=new Int32Array(a),p=new Int32Array(a)
return new A.b0(s,r,q,p,new Uint8Array(a))},
qi(a,b,c,d,e,f,g,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h=f-3
for(s=a.length,r=c.$flags|0,q=b.length,p=d.$flags|0,o=g,n=e;n<h;){if(!(n>=0&&n<s))return A.a(a,n)
m=a[n]
r&2&&A.c(c)
l=c.length
if(!(o>=0&&o<l))return A.a(c,o)
c[o]=a0*m+a2
if(!(n<q))return A.a(b,n)
m=b[n]
p&2&&A.c(d)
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
r&2&&A.c(c)
if(!(o>=0&&o<c.length))return A.a(c,o)
c[o]=a0*m+a2
if(!(n<q))return A.a(b,n)
m=b[n]
p&2&&A.c(d)
if(!(o<d.length))return A.a(d,o)
d[o]=a1*m+a3;++n;++o}},
qh(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a6-3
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
q&2&&A.c(a3)
k=a3.length
if(!(o>=0&&o<k))return A.a(a3,o)
a3[o]=a8*m+b0*l+b2
p&2&&A.c(a4)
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
q&2&&A.c(a3)
if(!(o>=0&&o<a3.length))return A.a(a3,o)
a3[o]=a8*b+b0*a+b2
p&2&&A.c(a4)
if(!(o<a4.length))return A.a(a4,o)
a4[o]=a9*b+b1*a+b3;++n;++o}},
bU:function bU(a){this.a=a},
b0:function b0(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.x=_.w=_.r=_.f=0
_.y=!1},
rE(a,b){var s,r,q
if(b<=0)return
if(b<=16384){B.k.A(a,0,b,$.mR())
return}for(s=0;s<b;s=r){r=s+16384
q=r<b?r:b
B.k.A(a,s,q,$.mR())}},
tY(a){var s=$.t
if(s!=null)return A.lK(null,t.H)
s=$.mv
return s==null?$.mv=A.kC(a).ie(new A.l5()):s},
kC(a){var s=0,r=A.kD(t.H),q,p,o,n,m
var $async$kC=A.kU(function(b,c){if(b===1)return A.kr(c,r)
for(;;)switch(s){case 0:n=A
m=A
s=2
return A.d8(A.hM(A.J(v.G.WebAssembly.instantiate(a)),t.m),$async$kC)
case 2:o=n.J(m.J(c.instance).exports)
for(q=0;q<16;++q){p=B.b3[q]
if(!(typeof o[p]==="function"))throw A.b(A.at("Missing FastLottie Wasm function: "+p))}o._initialize()
if(t.a.a(A.J(o.memory).buffer).byteLength===0)throw A.b(A.at("FastLottie Wasm memory is empty"))
$.t=o
return A.ks(null,r)}})
return A.kt($async$kC,r)},
cf(a){var s,r,q=$.t
q.toString
s=a===0?1:a
r=A.j(q.malloc(s))>>>0
if(r===0)throw A.b(A.at("Could not allocate "+a+" Wasm bytes"))
B.o.ar(A.lY(t.a.a(A.J($.t.memory).buffer),r,a),0,a,0)
return r},
ik(a){var s=new A.bk(!0,a,null,null),r=$.t!=null
if(r)s.c=A.cf(a*4)
else s.d=new Uint32Array(a)
return s},
bO(a,b){var s
if(b<=0)return
s=a.b
if(b>s)throw A.b(A.aa(b,0,s,"count",null))
s=a.c
if(s!=null){$.ag=$.ag+1
$.t.fastlottie_clear_pixels(s,b)}else A.rE(a.gu(),b)},
ub(a,b,c,d,e,f,g){var s,r,q,p=a.c
if(p!=null&&e.b!=null&&d>0&&f>=0&&f*2<=e.a){if(f===0)return!0
$.ag=$.ag+1
s=$.t
s.toString
r=a.b
q=e.b
q.toString
A.cI(s,"fastlottie_fill_solid_spans_v2",[p,r,b,c,d,q,f,g],t.H)
return!0}return!1},
oP(a,b,c,d,e,f,g){var s,r=a.c,q=d.c
if(r==null||q==null||e<=0||f<=0||c<=0||b<0||d.b<e*f||b+(f-1)*c+e>a.b)return!1
$.ag=$.ag+1
s=$.t
s.toString
A.cI(s,"fastlottie_blend_rect",[r,b,c,q,e,f,g],t.H)
return!0},
u3(a,b,c,d,e,f,g,h){if(h>=255)return A.oP(a,b,c,d,e,f,g)
return!1},
u4(a,b,c,d,e,f,g,h){var s,r=a.c,q=e.b
if(r==null||q==null||d<=0||f<0||f*2>e.a)return!1
if(f===0)return!0
$.ag=$.ag+1
s=$.t
s.toString
A.cI(s,"fastlottie_blend_solid_v2",[r,a.b,b,c,d,q,f,g,h],t.H)
return!0},
u7(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var s,r=a.c,q=d.c
if(r==null||q==null||e<=0||f<=0||i<=0||j<=0||c<=0||b<0||g<0||h<0||g+i>e||h+j>f||d.b<e*f||b+(j-1)*c+i>a.b)return!1
$.ag=$.ag+1
s=$.t
s.toString
A.cI(s,"fastlottie_inner_shadow",[r,b,c,q,e,f,g,h,i,j,k,l,m,n,o,p],t.H)
return!0},
u6(a,b,c,d,e,f,g,h,i,j,k,l,m,a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n=a.c
if(n==null||e.b==null||g.c==null||d<=0||f<0||f*2>e.a||g.b<1024)return!1
if(f===0||h<=0)return!0
s=h>255?255:h
$.ag=$.ag+1
r=$.t
r.toString
q=a.b
p=e.b
p.toString
o=g.c
o.toString
A.cI(r,"fastlottie_gradient_spans_v2",[n,q,b,c,d,p,f,o,s,i,j?1:0,k,l,m,a0,a1,a2,a3,a4,a5,a6],t.H)
return!0},
u5(a,b,c,d,e,f,g,h,i,j,k,l){var s,r,q=a.c,p=e.c,o=f.c,n=!0
if(q!=null)if(p!=null)if(o!=null)if(g>0)if(h>0)if(d>0)if(i>=b)if(j>=c){n=g*h
n=e.b<n||f.b<n}if(n)return!1
n=i-b
if((j-c)*d+n<0||(j+h-1-c)*d+n+g>a.b)return!1
$.ag=$.ag+1
n=$.t
n.toString
s=a.b
r=k?1:0
A.cI(n,"fastlottie_composite_matte",[q,s,b,c,d,p,o,g,h,i,j,r,l?1:0],t.H)
return!0},
qd(){var s,r=$.t==null
if(r)return null
s=A.j($.t.fl_dense_new())
return s!==0?new A.ie(s,A.cf(16)):null},
qc(){var s,r=$.em
if(r!=null){$.dt=$.dt+1
return r}s=A.qd()
if(s==null)return null
$.em=s
$.dt=1
return s},
l5:function l5(){},
cU:function cU(a){var _=this
_.a=a
_.c=_.b=null
_.d=!1},
bk:function bk(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=!1},
ie:function ie(a,b){var _=this
_.a=a
_.b=b
_.Q=_.z=_.y=_.x=_.w=_.r=_.f=_.e=_.d=_.c=0
_.as=!1},
ih:function ih(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
ig:function ig(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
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
tI(b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=c0+b8,a9=c1+b9,b0=c5.a.gu(),b1=c5.b*2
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
if(j)a6=A.af(a6,e)
if(a6===0)continue
a7=c+b
if(r){if(!(a7>=0&&a7<s))return A.a(b2,a7)
a=A.y(a6,b2[a7])}else{if(!(a7>=0&&a7<s))return A.a(b2,a7)
a=A.b9(a6,b2[a7],c4)}b2.$flags&2&&A.c(b2)
if(!(a7>=0&&a7<s))return A.a(b2,a7)
b2[a7]=a}}},
tH(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
if(a7<=0||a8<=0)return
s=a9-a2
r=a7*a8
if(a4<=0||b0<a3||s<0||s+a7>a4||(b0-a3)*a4+s<0||(b0+a8-1-a3)*a4+s+a7>a1.length||r>a5.length||r>a6.length)return
q=!b2
if(q&&b3===0){if(!b1){A.rG(a1,a3,a4,s,a5,a6,a7,a8,b0)
return}A.rH(a1,a3,a4,s,a5,a6,a7,a8,b0)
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
h=A.y(a,a1[a0])}else{if(!(a0>=0&&a0<p))return A.a(a1,a0)
h=A.b9(a,a1[a0],b3)}a1.$flags&2&&A.c(a1)
if(!(a0>=0&&a0<p))return A.a(a1,a0)
a1[a0]=h}}},
rG(b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=b6-3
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
if((d&c&b&a)>>>0>=4278190080){if((k&i&g&e)>>>0>=4278190080){b0.$flags&2&&A.c(b0)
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
j=A.y(k,b0[a0])
b0.$flags&2&&A.c(b0)
b0[a0]=j}if(i!==0){j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
i=A.y(i,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=i}if(g!==0){j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
g=A.y(g,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=g}if(e!==0){j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
e=A.y(e,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=e}}m+=4
continue}a1=d>>>24
if(k!==0&&a1!==0){a2=a1===255?k:A.P(k,a1)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.y(a2,b0[a0])
b0.$flags&2&&A.c(b0)
b0[a0]=j}a3=c>>>24
if(i!==0&&a3!==0){a2=a3===255?i:A.P(i,a3)
j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.y(a2,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=h}a4=b>>>24
if(g!==0&&a4!==0){a2=a4===255?g:A.P(g,a4)
j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.y(a2,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=h}a5=a>>>24
if(e!==0&&a5!==0){a2=a5===255?e:A.P(e,a5)
j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.y(a2,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=h}m+=4}while(m<b6){j=o+m
if(!(j>=0&&j<s))return A.a(b4,j)
a6=b4[j]
if(a6!==0){if(!(j<r))return A.a(b5,j)
a7=b5[j]>>>24
if(a7!==0){a2=a7===255?a6:A.P(a6,a7)
a8=n+m
if(!(a8>=0&&a8<q))return A.a(b0,a8)
j=A.y(a2,b0[a8])
b0.$flags&2&&A.c(b0)
b0[a8]=j}}++m}}},
rH(b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=b6-3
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
if(((d|c|b|a)&4278190080)>>>0===0){if((k&i&g&e)>>>0>=4278190080){b0.$flags&2&&A.c(b0)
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
j=A.y(k,b0[a0])
b0.$flags&2&&A.c(b0)
b0[a0]=j}if(i!==0){j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
i=A.y(i,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=i}if(g!==0){j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
g=A.y(g,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=g}if(e!==0){j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
e=A.y(e,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=e}}m+=4
continue}a1=255-(d>>>24)
if(k!==0&&a1!==0){a2=a1===255?k:A.P(k,a1)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.y(a2,b0[a0])
b0.$flags&2&&A.c(b0)
b0[a0]=j}a3=255-(c>>>24)
if(i!==0&&a3!==0){a2=a3===255?i:A.P(i,a3)
j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.y(a2,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=h}a4=255-(b>>>24)
if(g!==0&&a4!==0){a2=a4===255?g:A.P(g,a4)
j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.y(a2,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=h}a5=255-(a>>>24)
if(e!==0&&a5!==0){a2=a5===255?e:A.P(e,a5)
j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.y(a2,b0[j])
b0.$flags&2&&A.c(b0)
b0[j]=h}m+=4}while(m<b6){j=o+m
if(!(j>=0&&j<s))return A.a(b4,j)
a6=b4[j]
if(a6!==0){if(!(j<r))return A.a(b5,j)
a7=255-(b5[j]>>>24)
if(a7!==0){a2=a7===255?a6:A.P(a6,a7)
a8=n+m
if(!(a8>=0&&a8<q))return A.a(b0,a8)
j=A.y(a2,b0[a8])
b0.$flags&2&&A.c(b0)
b0[a8]=j}}++m}}},
tG(b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6=null,b7={}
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
k=new A.kX(b7,d6,d1,c1,d3,d4,A.uf(),A.az((255-(b8>>>16&255))*l),A.az((255-(b8>>>8&255))*l),A.az((255-(b8&255))*l))
if(d7!=null){j=d7.a.gu()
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
B.k.j(c6,a6+a7,k.$4(a8,a7,a3,a4))}}for(s=b9===255,d=!s,a9=c6.length,g=0;g<i;g+=2){if(!(g<h))return A.a(j,g)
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
if(b0)a8=A.af(a8,b1)
c6.$flags&2&&A.c(c6)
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
if(b2)a8=A.af(a8,b1)
if(a8===0)continue
b4=a6+a7
if(h){if(!(b4>=0&&b4<s))return A.a(c6,b4)
b3=A.y(a8,c6[b4])}else{if(!(b4>=0&&b4<s))return A.a(c6,b4)
b3=A.b9(a8,c6[b4],c0)}c6.$flags&2&&A.c(c6)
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
if(d5){c6.$flags&2&&A.c(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=a8}else{if(d)a8=A.P(a8,b9)
if(h){if(!(b4>=0&&b4<s))return A.a(c6,b4)
b0=A.y(a8,c6[b4])}else{if(!(b4>=0&&b4<s))return A.a(c6,b4)
b0=A.b9(a8,c6[b4],c0)}c6.$flags&2&&A.c(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=b0}}}if(d5&&d)for(e=o;e<m;++e){b5=(e-c8)*c9-c7
for(a7=p;a7<n;++a7){h=b5+a7
if(!(h>=0&&h<s))return A.a(c6,h)
d=A.P(c6[h],b9)
c6.$flags&2&&A.c(c6)
c6[h]=d}}},
tQ(b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=c4.a,a7=a6[0],a8=a6[1],a9=a6[2],b0=a6[3],b1=a6[4],b2=a6[5],b3=c8.a,b4=c8.b,b5=1-b3*b3-b4*b4
if(!(b5>1e-12)||!(c7>0)||!isFinite(c7))return
s=a7/c7
r=a8/c7
q=c0.a.gu()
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
else a4=a3>=1?1023:B.c.N(a3*1023+0.5)
if(!(a4>=0&&a4<n))return A.a(c1,a4)
a5=c1[a4]
if(o)a5=A.P(a5,c2)
if(j)a5=A.af(a5,f)
if(p){if(!(a0>=0&&a0<a6))return A.a(b6,a0)
e=A.y(a5,b6[a0])}else{if(!(a0>=0&&a0<a6))return A.a(b6,a0)
e=A.b9(a5,b6[a0],c3)}b6.$flags&2&&A.c(b6)
if(!(a0>=0&&a0<a6))return A.a(b6,a0)
b6[a0]=e}}},
kX:function kX(a,b,c,d,e,f,g,h,i,j){var _=this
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
qz(a){var s,r,q=a.a,p=a.b,o=Math.sqrt(q*q+p*p)
p=a.c
q=a.d
s=Math.sqrt(p*p+q*q)
r=o>s?o:s
if(!(r>0)||!isFinite(r))return 1
return 1/r},
eH(a,b,c){var s,r
switch(c.a){case 0:if(a<0)return 0
if(a>=b)return b-1
return a
case 1:return B.b.ac(a,b)
case 2:s=b<<1>>>0
r=B.b.ac(a,s)
return r<b?r:s-1-r
case 3:return a<0||a>=b?-1:a}},
iG(a,b,c){var s
if(c<=0||a===b)return a
if(c>=256)return b
s=256-c
return(B.b.J((a&16711935)*s+(b&16711935)*c+8388736,8)&16711935|(B.b.J((a>>>8&16711935)*s+(b>>>8&16711935)*c+8388736,8)&16711935)<<8)>>>0},
iF:function iF(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.Q=_.z=_.y=_.x=_.w=_.r=_.f=$},
ni(a,b,c,d){var s,r=c.gu()
A.no(a,0,65535,"width")
A.no(b,0,65535,"height")
if(d>=a)s=b>0&&d>B.b.a4(536870911,b)
else s=!0
if(s)A.k(A.dh(d,"rowStride",null))
if(r.length<d*b)A.k(A.dh(c,"buffer","Too short for the surface"))
return new A.iq(a,b,d,c)},
iq:function iq(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.e=d},
eE(a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=65536
if(a9===4){A.h3(a6,a7,a8)
return}a8.p(0)
s=a6.a.gu()
r=a7.a.gu()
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
break}if(a8.c_(f,c,a0-c,l)){l=a6.a
if(l.d)s=$.cM()
else{j=l.b
if(j!=null){a3=o.a(A.J($.t.memory).buffer)
a4=l.a
l=new Int32Array(a3,j,a4)
s=l}else{l=l.c
l.toString
s=l}}l=a7.a
if(l.d)r=$.cM()
else{j=l.b
if(j!=null){a3=o.a(A.J($.t.memory).buffer)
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
nt(a,b,c){var s,r,q,p,o
if(b>=32){if(0>=a.length)return A.a(a,0)
s=(a[0]>>>16&65535)>=c}else s=!0
if(s)return 0
for(s=a.length,r=b,q=0;q<r;){p=B.b.J(q+r,1)
o=p*2
if(!(o<s))return A.a(a,o)
if((a[o]>>>16&65535)<c)q=p+1
else r=p}return q*2},
h3(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g
c.p(0)
s=a.b
if(s===0||b.b===0)return
if(!(a.c<b.e&&b.c<a.e&&a.d<b.f&&b.d<a.f))return
r=s*2
q=b.b*2
p=Math.min(a.f,b.f)
o=a.a.gu()
n=b.a.gu()
if(r>o.length||q>n.length)return
m=$.p1()
s=A.nt(o,a.b,b.d)
m.$flags&2&&A.c(m)
m[0]=s
m[1]=A.nt(n,b.b,a.d)
m[2]=0
m[3]=2147483647
m[4]=0
m[5]=-1
m[6]=-1
m[7]=0
l=c.a.gu()
s=t.a
for(;;){if(!(m[0]<r&&m[1]<q))break
k=m[2]
if(k>=(l.length&4294967294)>>>0){c.b=B.b.J(k,1)
k=c.a
if(k.d)j=$.cM()
else{j=k.b
if(j!=null){i=s.a(A.J($.t.memory).buffer)
h=k.a
j=new Int32Array(i,j,h)}else{j=k.c
j.toString}}k.aV(Math.max(2,j.length*2),c.b*2)
j=a.a
if(j.d)o=$.cM()
else{k=j.b
if(k!=null){i=s.a(A.J($.t.memory).buffer)
h=j.a
k=new Int32Array(i,k,h)
o=k}else{k=j.c
k.toString
o=k}}k=b.a
if(k.d)n=$.cM()
else{j=k.b
if(j!=null){i=s.a(A.J($.t.memory).buffer)
h=k.a
k=new Int32Array(i,j,h)
n=k}else{k=k.c
k.toString
n=k}}k=c.a
if(k.d)l=$.cM()
else{j=k.b
if(j!=null){i=s.a(A.J($.t.memory).buffer)
h=k.a
k=new Int32Array(i,j,h)
l=k}else{k=k.c
k.toString
l=k}}if(r>o.length||q>n.length)return}if(!A.qx(o,r,n,q,l,(l.length&4294967294)>>>0,p,m))break}g=m[2]
if(g===0)return
c.b=B.b.J(g,1)
c.c=m[3]
if(0>=l.length)return A.a(l,0)
c.d=l[0]>>>16&65535
c.e=m[4]
c.f=m[5]+1},
qx(b0,b1,b2,b3,b4,b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=b7[0],a=b7[1],a0=b7[2],a1=b7[3],a2=b7[4],a3=b7[5],a4=b7[6],a5=b7[7],a6=b0.length,a7=b2.length,a8=b4.$flags|0,a9=b4.length
for(;;){s=!1
if(!(b<b1&&a<b3))break
A:{if(!(b>=0&&b<a6))return A.a(b0,b)
r=b0[b]
if(!(a>=0&&a<a7))return A.a(b2,a)
q=b2[a]
p=r>>>16&65535
o=q>>>16&65535
if(p<o){b+=2
break A}if(o<p){a+=2
break A}if(p>=b6)break
n=r&65535
m=q&65535
l=b+1
if(!(l<a6))return A.a(b0,l)
k=b0[l]
l=a+1
if(!(l<a7))return A.a(b2,l)
j=b2[l]
i=n+(k>>>8)
h=m+(j>>>8)
g=n>m?n:m
f=i<h?i:h
if(f>g){e=((k&255)+1)*((j&255)+1)+128>>>8
if(e>0){d=f-g<<8>>>0
if(a3===p&&a4===g&&a5===e){l=a0-1
if(!(l>=0&&l<a9))return A.a(b4,l)
c=b4[l]
a8&2&&A.c(b4)
b4[l]=c+d}else{if(a0>=b5){s=!0
break}a8&2&&A.c(b4)
if(!(a0>=0&&a0<a9))return A.a(b4,a0)
b4[a0]=(p<<16|g)>>>0
l=a0+1
if(!(l<a9))return A.a(b4,l)
b4[l]=(d|e-1)>>>0
a0+=2
if(g<a1)a1=g
a5=e
a3=p}if(f>a2)a2=f
a4=f}}if(i<=h)b+=2
if(h<=i)a+=2}}b7.$flags&2&&A.c(b7)
if(0>=8)return A.a(b7,0)
b7[0]=b
if(1>=8)return A.a(b7,1)
b7[1]=a
if(2>=8)return A.a(b7,2)
b7[2]=a0
if(3>=8)return A.a(b7,3)
b7[3]=a1
if(4>=8)return A.a(b7,4)
b7[4]=a2
if(5>=8)return A.a(b7,5)
b7[5]=a3
if(6>=8)return A.a(b7,6)
b7[6]=a4
if(7>=8)return A.a(b7,7)
b7[7]=a5
return s},
n5(a){var s=$.oY(),r=new Int32Array(0)
return new A.i1(Math.max(64,a),s,s,s,s,s,r)},
ec(a){if(a>=-1048576&&a<=1048576)return B.c.R(a*256)
if(!isFinite(a))return 0
return a>0?268435456:-268435456},
lJ(a,b){var s=B.b.S(Math.abs(a)+256,512)
if(!b)return s>=256?256:s
s&=511
return s>256?512-s:s},
b1:function b1(a){var _=this
_.a=a
_.b=0
_.d=_.c=2147483647
_.f=_.e=0},
i1:function i1(a,b,c,d,e,f,g){var _=this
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
iH:function iH(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.y=_.x=_.w=_.r=_.f=0
_.as=_.Q=_.z=!1
_.ch=_.ay=_.ax=_.at=null},
bG(a,b){var s,r,q
if(b<=0)return
s=$.p2()
if(b<=16384){B.k.A(a,0,b,s)
return}for(r=0;r<b;r=q){q=r+16384
B.k.A(a,r,q<b?q:b,s)}},
nF(a,b,c,d){if(a===0)return 0
if(a===255)return(b<<16|c<<8|d|4278190080)>>>0
return(a<<24|B.b.S(b*a+127,255)<<16|B.b.S(c*a+127,255)<<8|B.b.S(d*a+127,255))>>>0},
af(a,b){if(b>=256)return a
if(b<=0||a===0)return 0
return((a&16711935)*b+8388736>>>8&16711935|(a>>>8&16711935)*b+8388736&4278255360)>>>0},
y(a,b){var s,r,q,p
if(a===0)return b
s=a>>>24
if(s===255||b===0)return a
r=255-s
q=(b&16711935)*r+8388736
p=(b>>>8&16711935)*r+8388736
return a+((B.b.J(q+(B.b.J(q,8)&16711935),8)&16711935|p+(B.b.J(p,8)&16711935)&4278255360)>>>0)},
P(a,b){var s,r
if(b>=255)return a
if(b<=0||a===0)return 0
s=(a&16711935)*b+8388736
r=(a>>>8&16711935)*b+8388736
return(B.b.J(s+(B.b.J(s,8)&16711935),8)&16711935|r+(B.b.J(r,8)&16711935)&4278255360)>>>0},
nE(a,b,c,d,e,f,g,h,i){var s,r,q,p,o,n,m,l,k
if(f===0||e.b===0)return
if(g!=null&&A.ub(g,b,c,d,e.a,e.b,f))return
s=e.b*2
r=e.a.gu()
for(q=r.length,p=0;p<s;p+=2){if(!(p<q))return A.a(r,p)
o=r[p]
n=p+1
if(!(n<q))return A.a(r,n)
m=r[n]
l=(m&255)+1
k=l===256?f:A.af(f,l)
if(k===0)continue
A.cu(a,null,null,((o>>>16&65535)-c)*d+((o&65535)-b),m>>>8,k)}},
qI(a,b,c,d){var s,r,q,p,o,n=c-3
for(s=a.$flags|0,r=b;r<n;){s&2&&A.c(a)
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
s&2&&A.c(a)
if(!(r>=0&&r<a.length))return A.a(a,r)
a[r]=d}},
qF(a,b,c,d,e){var s,r,q,p
for(s=a.length,r=b;r<c;++r){if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=q===0?d:A.qJ(d,q,e)
a.$flags&2&&A.c(a)
a[r]=p}},
cu(a,b,c,d,e,f){var s,r
if(f===0||e<=0)return
s=d+e
if(d<0||s>a.length)return
r=f>>>24
if(r===255)A.qI(a,d,s,f)
else A.qF(a,d,s,f,255-r)},
qJ(a,b,c){var s=(b&16711935)*c+8388736,r=(b>>>8&16711935)*c+8388736
return a+((B.b.J(s+(B.b.J(s,8)&16711935),8)&16711935|r+(B.b.J(r,8)&16711935)&4278255360)>>>0)},
qL(c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3=null
if(d0===0||c8.b===0)return
s=d9-d7
r=e0-d8
q=s*s+r*r
if(q<=1e-12){if(0>=c9.length)return A.a(c9,0)
p=c9[0]
A.nE(c4,c5,c6,c7,c8,d0<255?A.P(p,d0):p,c3,c3,c3)
return}o=1/q
n=(d1*s+d2*r)*o
m=c8.b*2
l=c8.a.gu()
k=d0>=255
j=c9.length
if(k){if(0>=j)return A.a(c9,0)
i=c9[0]}else{if(0>=j)return A.a(c9,0)
i=A.P(c9[0],d0)}if(k){if(1023>=j)return A.a(c9,1023)
h=c9[1023]}else{if(1023>=j)return A.a(c9,1023)
h=A.P(c9[1023],d0)}g=new A.iQ(c4,c3,c3)
for(f=n===0,e=l.length,d=c4.length,c=j<1024,b=n<=0,a=n>=0,a0=c4.$flags|0,a1=c3,a2=0,a3=0,a4=0/0,a5=0/0,a6=0;a6<m;a6+=2){if(!(a6<e))return A.a(l,a6)
a7=l[a6]
a8=a6+1
if(!(a8<e))return A.a(l,a8)
a9=l[a8]
b0=a7>>>16&65535
b1=a7&65535
b2=a9>>>8
b3=(a9&255)+1
b4=b0+0.5
b5=b1+0.5
b6=((d1*b5+d3*b4+d5-d7)*s+(d2*b5+d4*b4+d6-d8)*r)*o
b7=(b0-c6)*c7+(b1-c5)
b8=b7+b2
if(b7<0||b8>d||c)continue
if(f){if(!(b6>0))b9=0
else b9=b6>=1?1023:B.c.N(b6*1023+0.5)
if(k){if(!(b9>=0&&b9<j))return A.a(c9,b9)
c0=c9[b9]}else{if(!(b9>=0&&b9<j))return A.a(c9,b9)
c0=A.P(c9[b9],d0)}g.$3(b3===256?c0:A.af(c0,b3),b7,b2)
continue}a8=b2>=16
if(a8&&b3===256&&k){c1=b2===a3
c2=!1
if(c1)if(b6===a4)if(a1==null){a1=A.iN(c9)
c2=a1}else c2=a1
if(c2){B.k.T(c4,b7,b8,c4,a2)
a2=b7
continue}c2=!1
if(c1)if(b7>=a2+a3)if(isFinite(a5))if(b6===a4+n)if(a1==null){a1=A.iN(c9)
c1=a1}else c1=a1
else c1=c2
else c1=c2
else c1=c2
else c1=c2
if(c1){a8=b8-1
B.k.T(c4,b7,a8,c4,a2+1)
if(!(a5>0))c1=0
else c1=a5>=1?1023:B.c.N(a5*1023+0.5)
if(!(c1>=0&&c1<j))return A.a(c9,c1)
c1=c9[c1]
a0&2&&A.c(c4)
if(!(a8>=0&&a8<d))return A.a(c4,a8)
c4[a8]=c1
a5+=n
a4=b6
a2=b7
continue}a4=b6
a3=b2
a2=b7
a5=0/0}else a3=0
if(b6<=0&&b){g.$3(b3===256?i:A.af(i,b3),b7,b2)
continue}if(b6>=1&&a){g.$3(b3===256?h:A.af(h,b3),b7,b2)
continue}c1=!1
if(k)if(b3===256)if(a8)if(a1==null){a1=A.iN(c9)
a8=a1}else a8=a1
else a8=c1
else a8=c1
else a8=c1
a5=A.qH(c4,c9,b7,b8,b6,n,b3,d0,k,a8)}},
iN(a){var s,r
for(s=a.length,r=0;r<1024;++r){if(!(r<s))return A.a(a,r)
if(a[r]<4278190080)return!1}return!0},
qH(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=1023,a5=b2===256
if(a5&&b4){s=a9-3
for(a5=a6.length,r=!b5,q=a7.length,p=a6.$flags|0,o=a8;o<s;b0=k){n=b0+b1
m=n+b1
l=m+b1
k=l+b1
j=b0>0
if(j&&b0<1&&l>0&&l<1){i=B.c.N(b0*1023+0.5)
h=B.c.N(n*1023+0.5)
g=B.c.N(m*1023+0.5)
f=B.c.N(l*1023+0.5)}else{if(!j)i=0
else i=b0>=1?a4:B.c.N(b0*1023+0.5)
if(!(n>0))h=0
else h=n>=1?a4:B.c.N(n*1023+0.5)
if(!(m>0))g=0
else g=m>=1?a4:B.c.N(m*1023+0.5)
if(!(l>0))f=0
else f=l>=1?a4:B.c.N(l*1023+0.5)}if(!(i>=0&&i<q))return A.a(a7,i)
e=a7[i]
if(!(h>=0&&h<q))return A.a(a7,h)
d=a7[h]
if(!(g>=0&&g<q))return A.a(a7,g)
c=a7[g]
if(!(f>=0&&f<q))return A.a(a7,f)
b=a7[f]
j=!r||(e&d&c&b)>>>0>=4278190080
a=o+1
a0=o+2
a1=o+3
if(j){p&2&&A.c(a6)
if(!(o>=0&&o<a5))return A.a(a6,o)
a6[o]=e
if(!(a>=0&&a<a5))return A.a(a6,a)
a6[a]=d
if(!(a0>=0&&a0<a5))return A.a(a6,a0)
a6[a0]=c
if(!(a1>=0&&a1<a5))return A.a(a6,a1)
a6[a1]=b}else{if(!(o>=0&&o<a5))return A.a(a6,o)
j=A.y(e,a6[o])
p&2&&A.c(a6)
a6[o]=j
if(!(a>=0&&a<a5))return A.a(a6,a)
a6[a]=A.y(d,a6[a])
if(!(a0>=0&&a0<a5))return A.a(a6,a0)
a6[a0]=A.y(c,a6[a0])
if(!(a1>=0&&a1<a5))return A.a(a6,a1)
a6[a1]=A.y(b,a6[a1])}o+=4}while(o<a9){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.c.N(b0*1023+0.5)
if(!(a2>=0&&a2<q))return A.a(a7,a2)
r=a7[a2]
if(!(o>=0&&o<a5))return A.a(a6,o)
r=A.y(r,a6[o])
p&2&&A.c(a6)
a6[o]=r
b0+=b1;++o}}else if(b4)for(a5=a7.length,r=a6.length,q=a6.$flags|0,o=a8;o<a9;){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.c.N(b0*1023+0.5)
if(!(a2>=0&&a2<a5))return A.a(a7,a2)
p=A.af(a7[a2],b2)
if(!(o>=0&&o<r))return A.a(a6,o)
p=A.y(p,a6[o])
q&2&&A.c(a6)
a6[o]=p
b0+=b1;++o}else if(a5)for(a5=a7.length,r=a6.length,q=a6.$flags|0,o=a8;o<a9;){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.c.N(b0*1023+0.5)
if(!(a2>=0&&a2<a5))return A.a(a7,a2)
p=A.P(a7[a2],b3)
if(!(o>=0&&o<r))return A.a(a6,o)
p=A.y(p,a6[o])
q&2&&A.c(a6)
a6[o]=p
b0+=b1;++o}else for(a5=a7.length,r=a6.length,q=a6.$flags|0,o=a8;o<a9;){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.c.N(b0*1023+0.5)
if(!(a2>=0&&a2<a5))return A.a(a7,a2)
a3=A.af(A.P(a7[a2],b3),b2)
if(!(o>=0&&o<r))return A.a(a6,o)
p=A.y(a3,a6[o])
q&2&&A.c(a6)
a6[o]=p
b0+=b1;++o}return b0},
qM(f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1=null
if(f8===0||f6.b===0)return
if(f7.length<1024)return
s=g7-g5
r=g8-g6
q=1/Math.max(0.001,Math.sqrt(s*s+r*r))
p=f9*q
o=g0*q
n=g1*q
m=g2*q
l=(g3-g5)*q
k=(g4-g6)*q
j=f6.b*2
i=f6.a.gu()
h=f8<255
g=f7[1023]
f=h?A.P(g,f8):g
e=g>=4278190080
d=o===0
c=!h
b=c&&d&&n===0
for(a=i.length,a0=f2.length,a1=p!==0,a2=f1,a3=0;a3<j;a3+=2){if(!(a3<a))return A.a(i,a3)
a4=i[a3]
a5=a3+1
if(!(a5<a))return A.a(i,a5)
a6=i[a5]
a7=a4>>>16&65535
a8=a4&65535
a9=a6>>>8
b0=(a6&255)+1
b1=a7+0.5
b2=a8+0.5
b3=p*b2+n*b1+l
b4=o*b2+m*b1+k
a5=a8-f3
b5=(a7-f4)*f5+a5
b6=b5+a9
if(b5<0||b6>a0)continue
if(d&&a1){b7=b0===256
b8=b7?f:A.af(f,b0)
b9=b4*b4
if(!(b9<1)){c0=b8!==0
if(c0)A.cu(f2,f1,f1,b5,a9,b8)
c1=!1
if(b)if(b7){b7=a3+2
if(b7<j)if(a8>=f3)if(a5+a9<=f5){if(a3!==0){a5=a3-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
a5=(i[a5]>>>16&65535)<a7}else a5=!0
if(a5){if(!(b7<a))return A.a(i,b7)
a5=(i[b7]>>>16&65535)>a7}else a5=c1}else a5=c1
else a5=c1
else a5=c1}else a5=c1
else a5=c1
if(a5){a5=j-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
c2=i[a5]
c3=c2>>>16&65535
b7=!1
if(c3>a7)if((c2&65535)===a8){c1=j-1
if(!(c1<a))return A.a(i,c1)
if(i[c1]===a6)if(a5!==a3+2){b7=j-4
if(!(b7>=0&&b7<a))return A.a(i,b7)
b7=(i[b7]>>>16&65535)<c3}else b7=!0}if(b7){c4=m*(c3+0.5)+k
c5=(c3-f4)*f5+a8-f3
if((c4===b4||c4===-b4)&&c5>=b6&&c5+a9<=a0){if(c0)A.cu(f2,f1,f1,c5,a9,b8)
j=a5}}}continue}c6=Math.sqrt(1-b9)
c7=(-c6-b3)/p
c8=(c6-b3)/p
c9=c7<c8?c7:c8
d0=c7>c8?c7:c8
if(c9>2){d1=B.c.aC(c9)-2
if(d1>a9)d1=a9}else d1=0
if(d0<a9-2){d2=B.c.aA(d0)+2
if(d2<d1)d2=d1
if(d2>a9)d2=a9}else d2=a9
c0=a9>=16
d3=!1
d4=0
d5=0
d6=0
if(c0&&d1<d2){d7=-2*b3/p
if(Math.abs(d7)<1e9){d8=B.c.R(d7)
d9=B.b.J(d8+1,1)
e0=B.b.J(d8+2,1)
if(d8>=0)if(d9>d1){if(e0<=d2){c1=d8-d1
c1=c1<a9&&c1>=d2-1&&b3+d8*p===-b3&&b3+(d8-1)*p===-(b3+p)}else c1=d3
d3=c1}if(d3){d2=d8-d1+1
d6=e0
d5=d9
d4=d8}}}if(d1>0)for(;d1>0;d1=e1){e1=d1-1
e2=b3+e1*p
if(e2*e2+b9>=1)break
if(d3){c1=d4-e1
d3=c1<a9
if(d3)d2=c1+1}}c1=b8!==0
if(c1)e3=d1>0||d2<a9
else e3=!1
if(e3){if(d1>0)A.cu(f2,f1,f1,b5,d1,b8)
if(d2<a9)A.cu(f2,f1,f1,b5+d2,a9-d2,b8)}e3=!1
if(b)if(b7)if(c0){c0=a3+2
if(c0<j)if(a8>=f3)if(a5+a9<=f5){if(a3!==0){a5=a3-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
a5=(i[a5]>>>16&65535)<a7}else a5=!0
if(a5){if(!(c0<a))return A.a(i,c0)
a5=(i[c0]>>>16&65535)>a7}else a5=e3}else a5=e3
else a5=e3
else a5=e3}else a5=e3
else a5=e3
else a5=e3
e4=!1
c5=0
if(a5){a5=j-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
c2=i[a5]
c3=c2>>>16&65535
c0=!1
if(c3>a7)if((c2&65535)===a8){e3=j-1
if(!(e3<a))return A.a(i,e3)
if(i[e3]===a6)if(a5!==a3+2){a5=j-4
if(!(a5>=0&&a5<a))return A.a(i,a5)
a5=(i[a5]>>>16&65535)<c3}else a5=!0
else a5=c0}else a5=c0
else a5=c0
if(a5){c4=m*(c3+0.5)+k
e5=(c3-f4)*f5+a8-f3
e4=(c4===b4||c4===-b4)&&e5>=b6&&e5+a9<=a0
c5=e4?e5:0}}if(d1<d2){e6=b3+d1*p
e7=(d3?d6:d2)-d1
a5=!1
if(c)if(b7)if(a2==null){a2=A.iN(f7)
a5=a2}else a5=a2
if(a5){a5=b5+d1
A.nB(f2,a5,e7,f7,e6,b9,p)
if(d3)A.qG(f2,b5+(d4-d5+1),f2,a5,d5-d1)
if(e4){B.k.T(f2,c5,c5+a9,f2,b5)
j-=2}}else{a5=!1
if(c)if(b7)if(d3||e4){$.mL()
a5=e7<=2048}b7=b5+d1
if(a5){e8=$.mL()
A.nB(e8,0,e7,f7,e6,b9,p)
A.ny(f2,b7,e8,e7)
e9=d3?d5-d1:0
f0=d4-d5+1
if(d3)A.nA(f2,b5+f0,e8,e9)
if(e4){if(c1){if(d1>0)A.cu(f2,f1,f1,c5,d1,b8)
if(d2<a9)A.cu(f2,f1,f1,c5+d2,a9-d2,b8)}A.ny(f2,c5+d1,e8,e7)
if(d3)A.nA(f2,c5+f0,e8,e9)
j-=2}}else A.nC(f2,f7,b7,b5+d2,e6,b4,p,0,b0,f8,h,g,e)}}continue}if(a9>=8)if(!(Math.abs(b4)>=1&&b4*o>=0))a5=Math.abs(b3)>=1&&b3*p>=0
else a5=!0
else a5=!1
if(a5){b8=b0===256?f:A.af(f,b0)
if(b8!==0)A.cu(f2,f1,f1,b5,a9,b8)}else A.nC(f2,f7,b5,b6,b3,b4,p,o,b0,f8,h,g,e)}},
nB(a,b,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=1023,d=b+a0,c=d-3
for(s=a1.length,r=b;r<c;a2=n){q=a2+a4
p=q+a4
o=p+a4
n=o+a4
m=Math.sqrt(a2*a2+a3)
l=Math.sqrt(q*q+a3)
k=Math.sqrt(p*p+a3)
j=Math.sqrt(o*o+a3)
i=!(m<1)?e:B.c.N(m*1023+0.5)
if(!(i>=0&&i<s))return A.a(a1,i)
i=a1[i]
a.$flags&2&&A.c(a)
h=a.length
if(!(r>=0&&r<h))return A.a(a,r)
a[r]=i
i=r+1
g=!(l<1)?e:B.c.N(l*1023+0.5)
if(!(g>=0&&g<s))return A.a(a1,g)
g=a1[g]
if(!(i<h))return A.a(a,i)
a[i]=g
g=r+2
k=!(k<1)?e:B.c.N(k*1023+0.5)
if(!(k>=0&&k<s))return A.a(a1,k)
k=a1[k]
if(!(g<h))return A.a(a,g)
a[g]=k
k=r+3
j=!(j<1)?e:B.c.N(j*1023+0.5)
if(!(j>=0&&j<s))return A.a(a1,j)
j=a1[j]
if(!(k<h))return A.a(a,k)
a[k]=j
r+=4}while(r<d){f=a2*a2+a3
k=!(f<1)?e:B.c.N(Math.sqrt(f)*1023+0.5)
if(!(k>=0&&k<s))return A.a(a1,k)
k=a1[k]
a.$flags&2&&A.c(a)
if(!(r>=0&&r<a.length))return A.a(a,r)
a[r]=k
a2+=a4;++r}},
qG(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=d+e-1,i=b+((e&4294967292)>>>0)
for(s=c.length,r=a.$flags|0,q=b;q<i;){if(!(j>=0&&j<s))return A.a(c,j)
p=c[j]
r&2&&A.c(a)
o=a.length
if(!(q>=0&&q<o))return A.a(a,q)
a[q]=p
p=q+1
n=j-1
if(!(n>=0))return A.a(c,n)
n=c[n]
if(!(p<o))return A.a(a,p)
a[p]=n
n=q+2
p=j-2
if(!(p>=0))return A.a(c,p)
p=c[p]
if(!(n<o))return A.a(a,n)
a[n]=p
p=q+3
n=j-3
if(!(n>=0))return A.a(c,n)
n=c[n]
if(!(p<o))return A.a(a,p)
a[p]=n
q+=4
j-=4}m=b+e
for(;q<m;j=k,q=l){l=q+1
k=j-1
if(!(j>=0&&j<s))return A.a(c,j)
p=c[j]
r&2&&A.c(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=p}},
ny(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=(d&4294967292)>>>0
for(s=a.length,r=a.$flags|0,q=b,p=0;p<e;){if(!(p<2048))return A.a(c,p)
o=c[p]
n=p+1
if(!(n<2048))return A.a(c,n)
m=c[n]
n=p+2
if(!(n<2048))return A.a(c,n)
l=c[n]
n=p+3
if(!(n<2048))return A.a(c,n)
k=c[n]
if((o|m|l|k)>>>0!==0){n=q+1
j=q+2
i=q+3
if((o&m&l&k)>>>0>=4278190080){r&2&&A.c(a)
if(!(q>=0&&q<s))return A.a(a,q)
a[q]=o
if(!(n>=0&&n<s))return A.a(a,n)
a[n]=m
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=l
if(!(i>=0&&i<s))return A.a(a,i)
a[i]=k}else{if(!(q>=0&&q<s))return A.a(a,q)
h=A.y(o,a[q])
r&2&&A.c(a)
a[q]=h
if(!(n>=0&&n<s))return A.a(a,n)
a[n]=A.y(m,a[n])
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=A.y(l,a[j])
if(!(i>=0&&i<s))return A.a(a,i)
a[i]=A.y(k,a[i])}}q+=4
p+=4}for(;p<d;p=g){g=p+1
if(!(p<2048))return A.a(c,p)
f=c[p]
if(f!==0){if(!(q>=0&&q<s))return A.a(a,q)
n=A.y(f,a[q])
r&2&&A.c(a)
a[q]=n}++q}},
nA(a,b,c,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a0-1,d=b+((a0&4294967292)>>>0)
for(s=a.length,r=a.$flags|0,q=b;q<d;){if(!(e>=0&&e<2048))return A.a(c,e)
p=c[e]
o=e-1
if(!(o>=0))return A.a(c,o)
n=c[o]
o=e-2
if(!(o>=0))return A.a(c,o)
m=c[o]
o=e-3
if(!(o>=0))return A.a(c,o)
l=c[o]
if((p|n|m|l)>>>0!==0){o=q+1
k=q+2
j=q+3
if((p&n&m&l)>>>0>=4278190080){r&2&&A.c(a)
if(!(q>=0&&q<s))return A.a(a,q)
a[q]=p
if(!(o>=0&&o<s))return A.a(a,o)
a[o]=n
if(!(k>=0&&k<s))return A.a(a,k)
a[k]=m
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=l}else{if(!(q>=0&&q<s))return A.a(a,q)
i=A.y(p,a[q])
r&2&&A.c(a)
a[q]=i
if(!(o>=0&&o<s))return A.a(a,o)
a[o]=A.y(n,a[o])
if(!(k>=0&&k<s))return A.a(a,k)
a[k]=A.y(m,a[k])
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=A.y(l,a[j])}}q+=4
e-=4}h=b+a0
for(;q<h;e=g){g=e-1
if(!(e>=0&&e<2048))return A.a(c,e)
f=c[e]
if(f!==0){if(!(q>=0&&q<s))return A.a(a,q)
o=A.y(f,a[q])
r&2&&A.c(a)
a[q]=o}++q}},
nC(a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=1023,a5=b5===256&&!b7,a6=b0-3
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
if(o>=1&&n>=1&&m>=1&&l>=1){if(b9){q&2&&A.c(a7)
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
k=A.y(b8,a7[p])
q&2&&A.c(a7)
a7[p]=k
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=A.y(b8,a7[k])
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=A.y(b8,a7[k])
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=A.y(b8,a7[k])}p+=4
continue}j=Math.sqrt(o)
i=Math.sqrt(n)
h=Math.sqrt(m)
g=Math.sqrt(l)
k=!(j<1)?a4:B.c.N(j*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
f=a8[k]
k=!(i<1)?a4:B.c.N(i*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
e=a8[k]
k=!(h<1)?a4:B.c.N(h*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
d=a8[k]
k=!(g<1)?a4:B.c.N(g*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
c=a8[k]
k=p+1
b=p+2
a=p+3
if((f&e&d&c)>>>0>=4278190080){q&2&&A.c(a7)
if(!(p>=0&&p<a5))return A.a(a7,p)
a7[p]=f
if(!(k>=0&&k<a5))return A.a(a7,k)
a7[k]=e
if(!(b>=0&&b<a5))return A.a(a7,b)
a7[b]=d
if(!(a>=0&&a<a5))return A.a(a7,a)
a7[a]=c}else{if(!(p>=0&&p<a5))return A.a(a7,p)
a0=A.y(f,a7[p])
q&2&&A.c(a7)
a7[p]=a0
if(!(k>=0&&k<a5))return A.a(a7,k)
a7[k]=A.y(e,a7[k])
if(!(b>=0&&b<a5))return A.a(a7,b)
a7[b]=A.y(d,a7[b])
if(!(a>=0&&a<a5))return A.a(a7,a)
a7[a]=A.y(c,a7[a])}p+=4}while(p<b0){a1=b1*b1+b2*b2
a2=!(a1<1)?a4:B.c.N(Math.sqrt(a1)*1023+0.5)
if(!(a2>=0&&a2<s))return A.a(a8,a2)
r=a8[a2]
if(!(p>=0&&p<a5))return A.a(a7,p)
r=A.y(r,a7[p])
q&2&&A.c(a7)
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
k=!(j<1)?a4:B.c.N(j*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
f=a8[k]
k=!(i<1)?a4:B.c.N(i*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
e=a8[k]
k=!(h<1)?a4:B.c.N(h*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
d=a8[k]
k=!(g<1)?a4:B.c.N(g*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
c=a8[k]}if(b7){f=A.P(f,b6)
e=A.P(e,b6)
d=A.P(d,b6)
c=A.P(c,b6)}if(s){f=A.af(f,b5)
e=A.af(e,b5)
d=A.af(d,b5)
c=A.af(c,b5)}if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.y(f,a7[p])
q&2&&A.c(a7)
a7[p]=k
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=A.y(e,a7[k])
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=A.y(d,a7[k])
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=A.y(c,a7[k])
p+=4}while(p<b0){a1=b1*b1+b2*b2
a2=!(a1<1)?a4:B.c.N(Math.sqrt(a1)*1023+0.5)
if(!(a2>=0&&a2<r))return A.a(a8,a2)
a3=a8[a2]
if(b7)a3=A.P(a3,b6)
if(s)a3=A.af(a3,b5)
if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.y(a3,a7[p])
q&2&&A.c(a7)
a7[p]=k
b1+=b3
b2+=b4;++p}}},
az(a){var s=A.j(a)+128
return B.b.J(s+B.b.J(s,8),8)},
m4(a,b,c,d,e){var s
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
break}return A.az(a*(255-d)+b*(255-c)+s)},
b9(a,b,c){var s,r,q,p,o,n,m,l,k,j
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
k=s+r-A.az(s*r)
j=!0
if(c!==6)if(c!==7)if(c!==9)j=c>=12&&c<=15
if(j)return A.qE(q,o,m,p,n,l,s,r,k,c)
if(c===2)return(k<<24|q+p-A.az(q*p)<<16|o+n-A.az(o*n)<<8|m+l-A.az(m*l))>>>0
return(k<<24|A.m4(q,p,s,r,c)<<16|A.m4(o,n,s,r,c)<<8|A.m4(m,l,s,r,c))>>>0},
qE(a,b,c,d,e,f,g,h,i,j){var s=a/g,r=b/g,q=c/g,p=new A.aQ(s,r,q),o=d/h,n=e/h,m=f/h,l=new A.aQ(o,n,m)
switch(j){case 12:s=A.iO(A.nD(p,A.m5(l)),A.h8(l))
break
case 13:s=A.iO(A.nD(l,A.m5(p)),A.h8(l))
break
case 14:s=A.iO(p,A.h8(l))
break
case 15:s=A.iO(l,A.h8(p))
break
default:s=new A.aQ(A.m3(o,s,j),A.m3(n,r,j),A.m3(m,q,j))
break}r=new A.iM(h,g,i)
q=r.$3(a,d,s.a)
if(typeof q!=="number")return q.bs()
o=r.$3(b,e,s.b)
if(typeof o!=="number")return o.bs()
s=r.$3(c,f,s.c)
if(typeof s!=="number")return A.R(s)
return(i<<24|q<<16|o<<8|s)>>>0},
m3(a,b,c){var s,r
if(c===6){if(a===0)s=0
else s=b===1?1:Math.min(1,a/(1-b))
return s}if(c===7){if(a===1)s=1
else s=b===0?0:1-Math.min(1,(1-a)/b)
return s}if(b<=0.5)return a-(1-2*b)*a*(1-a)
r=a<=0.25?((16*a-12)*a+4)*a:Math.sqrt(a)
return a+(2*b-1)*(r-a)},
h8(a){return 0.3*a.a+0.59*a.b+0.11*a.c},
m5(a){var s=a.a,r=a.b,q=a.c
return Math.max(s,Math.max(r,q))-Math.min(s,Math.min(r,q))},
nD(a,b){var s=a.a,r=a.b,q=a.c,p=Math.min(s,Math.min(r,q)),o=A.m5(a)
if(o===0)return B.bK
return new A.aQ((s-p)*b/o,(r-p)*b/o,(q-p)*b/o)},
iO(a,b){var s=b-A.h8(a),r=a.a,q=a.b,p=a.c,o=new A.iP(s,Math.min(r,Math.min(q,p))+s,b,Math.max(r,Math.max(q,p))+s)
return new A.aQ(o.$1(r),o.$1(q),o.$1(p))},
nz(a,b){var s,r,q,p,o,n,m,l,k,j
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
return(s+r-A.az(s*r)<<24|A.az(o*p+n*q+o*n)<<16|A.az(m*p+l*q+m*l)<<8|A.az(k*p+j*q+k*j))>>>0},
qK(a,b,c,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d
if(a2===0)return
if(a4!=null&&A.u4(a4,b,c,a0,a1.a,a1.b,a2,a3))return
s=a1.a.gu()
r=a1.b*2
if(a3===1){for(q=a.length,p=s.length,o=0,n=0,m=0,l=0;l<r;l+=2){if(!(l<p))return A.a(s,l)
k=s[l]
j=l+1
if(!(j<p))return A.a(s,j)
i=s[j]
h=A.af(a2,(i&255)+1)
if(h===0)continue
g=((k>>>16&65535)-c)*a0+(k&65535)-b
f=g+(i>>>8)
for(e=g;e<f;++e){if(!(e>=0&&e<q))return A.a(a,e)
d=a[e]
if(h!==o||d!==n){m=A.nz(h,d)
n=d
o=h}a.$flags&2&&A.c(a)
a[e]=m}}return}for(q=a.length,p=s.length,o=0,n=0,m=0,l=0;l<r;l+=2){if(!(l<p))return A.a(s,l)
k=s[l]
j=l+1
if(!(j<p))return A.a(s,j)
i=s[j]
h=A.af(a2,(i&255)+1)
if(h===0)continue
g=((k>>>16&65535)-c)*a0+(k&65535)-b
f=g+(i>>>8)
for(e=g;e<f;++e){if(!(e>=0&&e<q))return A.a(a,e)
d=a[e]
if(h!==o||d!==n){m=A.b9(h,d,a3)
n=d
o=h}a.$flags&2&&A.c(a)
a[e]=m}}},
m6(a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b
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
if(c===0){a.$flags&2&&A.c(a)
a[e]=d
continue}if(p){b=A.y(d,c)
a.$flags&2&&A.c(a)
a[e]=b}else{if(d!==j||c!==i){h=m?A.nz(d,c):A.b9(d,c,a9)
i=c
j=d}a.$flags&2&&A.c(a)
a[e]=h}}},
iQ:function iQ(a,b,c){this.a=a
this.b=b
this.c=c},
iM:function iM(a,b,c){this.a=a
this.b=b
this.c=c},
iP:function iP(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hI(a,b){var s=0,r=A.kD(t.D),q,p,o,n,m,l,k,j
var $async$hI=A.kU(function(c,d){if(c===1)return A.kr(d,r)
for(;;)switch(s){case 0:l=v.G
k=A.J(A.J(A.J(A.J(new l.Blob(A.i([a],t.aA))).stream()).pipeThrough(A.J(new l.DecompressionStream("gzip")))).getReader())
j=new A.j1(A.i([],t.bs))
l=t.eo,p=t.m,o=0
case 3:s=5
return A.d8(A.hM(A.J(k.read()),p),$async$hI)
case 5:n=d
if(A.aC(n.done)){s=4
break}m=l.a(n.value)
if(m==null)m=null
if(m==null||m.length===0){s=3
break}o+=m.length
s=o>b?6:7
break
case 6:s=8
return A.d8(A.hM(A.J(k.cancel()),t.iD),$async$hI)
case 8:throw A.b(B.aN)
case 7:j.n(0,m)
s=3
break
case 4:q=j.lG()
s=1
break
case 1:return A.ks(q,r)}})
return A.kt($async$hI,r)},
u1(){var s,r,q=null,p={},o=new A.jo(new A.dz(q,q,q,q,t.cI))
p.a=!1
p.b=0
p.c=A.lK(q,t.H)
s=A.J(v.G.self)
p=new A.l8(p,new A.l9(p,o),o)
if(typeof p=="function")A.k(A.a4("Attempting to rewrap a JS function.",q))
r=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.rC,p)
r[$.mE()]=p
s.onmessage=r},
l9:function l9(a,b){this.a=a
this.b=b},
l8:function l8(a,b,c){this.a=a
this.b=b
this.c=c},
l7:function l7(a,b,c){this.a=a
this.b=b
this.c=c},
jo:function jo(a){this.a=a},
oV(a){return v.mangledGlobalNames[a]},
oz(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g=c-7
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
rN(a,b,c){var s,r,q,p,o,n,m,l=c-3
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
rM(a,b,c,d){var s,r,q,p,o,n,m=c-1,l=d+3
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
oL(a,b,c,d){var s,r,q,p,o,n,m
if(b<=0||c<=0||d<0||d+b*c>a.length)return new A.cb([!0,0,0,0,0])
for(s=0;s<c;){r=d+s*b
if(A.oz(a,r,r+b))break;++s}if(s===c)return new A.cb([!0,0,0,0,0])
q=c-1
while(q>s){r=d+q*b
if(A.oz(a,r,r+b))break;--q}p=b-1
o=s
n=p
m=0
for(;;){if(!(o<=q)){p=n
break}r=d+o*b
if(n>0)n=A.rN(a,r,n)
if(m<p)m=A.rM(a,r,b,m)
if(n===0&&m===p){p=n
break}++o}return new A.cb([!1,m,q,p,s])},
my(a,b,c,d,e,f,g,h,i,j){var s,r
for(s=0;s<j;++s){r=e+s*f
B.k.T(d,r,r+i,a,b+(h+s)*c+g)}},
ti(a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4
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
oR(a,b,c,d,e){if(e<=0)return!0
if(b<0||d<0||b+e>a.length||d+e>c.length)return!1
return A.ti(a,b,c,d,e)},
oF(b8,b9,c0,c1,c2,c3,c4,c5,c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=b8.a,b6=b8.b,b7=b9===0
if(b7&&c0===0){c4.$flags&2&&A.c(c4)
c4[0]=0
c4[1]=0
c4[2]=b5
c4[3]=b6
return!0}if(c5)b8.gaR(0)
s=b8.gaR(0).gu()
for(r=s.length,q=b5-8,p=b8.c,o=b6,n=b5,m=0,l=0,k=!0,j=0;j<b6;++j){i=j*p
for(h=0;h<=q;){g=i+h
if(!(g>=0&&g<r))return A.a(s,g)
f=s[g]
e=g+1
if(!(e<r))return A.a(s,e)
e=s[e]
d=g+2
if(!(d<r))return A.a(s,d)
d=s[d]
c=g+3
if(!(c<r))return A.a(s,c)
c=s[c]
b=g+4
if(!(b<r))return A.a(s,b)
b=s[b]
a=g+5
if(!(a<r))return A.a(s,a)
a=s[a]
a0=g+6
if(!(a0<r))return A.a(s,a0)
a0=s[a0]
a1=g+7
if(!(a1<r))return A.a(s,a1)
if((f|e|d|c|b|a|a0|s[a1])>>>0!==0)break
h+=8}for(;;){if(h<b5){f=i+h
if(!(f>=0&&f<r))return A.a(s,f)
f=s[f]===0}else f=!1
if(!f)break;++h}if(h===b5)continue
n=Math.min(n,h)
o=Math.min(o,j)
l=j+1
a2=b5
for(;;){if(a2>m){f=i+a2-1
if(!(f>=0&&f<r))return A.a(s,f)
f=s[f]===0}else f=!1
if(!f)break;--a2}if(k){g=i+h
f=i+a2
for(;;){if(!(g<f)){k=!0
break}if(!(g>=0&&g<r))return A.a(s,g)
if((s[g]&16777215)!==0){k=!1
break}++g}}m=a2}if(m===0)return!1
a3=B.c.aA(B.c.B(b9*3,0,c1))
a4=B.c.aA(B.c.B(c0*3,0,c2))
a5=Math.max(0,n-a3)
a6=Math.min(b5,m+a3)
a7=Math.max(0,o-a4)
a8=Math.min(b6,l+a4)
a9=a6-a5
b0=c3.$1(a9*(l-o))
b1=b9===c0&&a3===a4
b2=Math.max(a3,a4)
if(64>b2)b3=c6
else b3=new Float64Array(b2+1)
b4=!b7?A.oi(b3,a3,b9):0
A.oc(s,b0,p,a9,a5,a6,a7,a8,n,m,o,l,a3,b9,b3,b4,k,!0)
if(c0!==0)b7=!b1||b7
else b7=!1
A.oc(b0,s,p,a9,a5,a6,a7,a8,n,m,o,l,a4,c0,b3,b7?A.oi(b3,a4,c0):b4,k,!1)
c4.$flags&2&&A.c(c4)
if(0>=4)return A.a(c4,0)
c4[0]=a5
if(1>=4)return A.a(c4,1)
c4[1]=a7
if(2>=4)return A.a(c4,2)
c4[2]=a6
if(3>=4)return A.a(c4,3)
c4[3]=a8
return!0},
oi(a,b,c){var s,r,q,p,o
a.$flags&2&&A.c(a)
s=a.length
if(0>=s)return A.a(a,0)
a[0]=1
for(r=1,q=1;q<=b;++q){p=q/c
o=Math.exp(-0.5*p*p)
a.$flags&2&&A.c(a)
if(!(q<s))return A.a(a,q)
a[q]=o
r+=2*o}return r},
oc(c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0
if(d4===0){for(s=d1;s<d2;++s){r=s*c3+c5
q=(s-d1)*c4
p=d8?q:r
o=d8?r:q
B.k.T(c2,p,p+c4,c1,o)}return}n=d8?1:c4
m=d8?d2:c8
l=d8?c9+d3:c5
k=d8?d0-d3:c6
s=d8?d1:c7
o=c2.$flags|0
j=c1.length
i=d5.length
h=-d3
g=k-4
for(;s<m;++s){f=s*c3
e=(s-d1)*c4-c5
for(d=d2-s-1,c=d1-s,b=c5;b<c6;++b){r=f+b
q=e+b
a=d8?r:q
a0=d8?c9-b:c
a1=Math.max(h,a0)
a0=d8?d0-b-1:d
a2=Math.min(d3,a0)
if(d7&&b>=l&&b<=g){a3=a+a1*n
for(a4=a1,a5=0,a6=0,a7=0,a8=0;a4<=a2;++a4){a0=Math.abs(a4)
if(!(a0>=0&&a0<i))return A.a(d5,a0)
a9=d5[a0]
if(!(a3>=0&&a3<j))return A.a(c1,a3)
a5+=(c1[a3]>>>24)*a9
a0=a3+1
if(!(a0<j))return A.a(c1,a0)
a6+=(c1[a0]>>>24)*a9
a0=a3+2
if(!(a0<j))return A.a(c1,a0)
a7+=(c1[a0]>>>24)*a9
a0=a3+3
if(!(a0<j))return A.a(c1,a0)
a8+=(c1[a0]>>>24)*a9
a3+=n}b0=d8?q:r
a0=B.c.R(a5/d6)
o&2&&A.c(c2)
b1=c2.length
if(!(b0>=0&&b0<b1))return A.a(c2,b0)
c2[b0]=a0<<24>>>0
a0=b0+1
b2=B.c.R(a6/d6)
if(!(a0<b1))return A.a(c2,a0)
c2[a0]=b2<<24>>>0
b2=b0+2
a0=B.c.R(a7/d6)
if(!(b2<b1))return A.a(c2,b2)
c2[b2]=a0<<24>>>0
a0=b0+3
b2=B.c.R(a8/d6)
if(!(a0<b1))return A.a(c2,a0)
c2[a0]=b2<<24>>>0
b+=3
continue}if(d7){for(a4=a1,b3=0;a4<=a2;++a4){a0=a+a4*n
if(!(a0>=0&&a0<j))return A.a(c1,a0)
a0=c1[a0]
b1=Math.abs(a4)
if(!(b1>=0&&b1<i))return A.a(d5,b1)
b3+=(a0>>>24)*d5[b1]}a0=d8?q:r
b1=B.c.R(b3/d6)
o&2&&A.c(c2)
if(!(a0>=0&&a0<c2.length))return A.a(c2,a0)
c2[a0]=b1<<24>>>0
d7=!0
continue}for(a4=a1,b3=0,b4=0,b5=0,b6=0;a4<=a2;++a4){a0=a+a4*n
if(!(a0>=0&&a0<j))return A.a(c1,a0)
b7=c1[a0]
a0=Math.abs(a4)
if(!(a0>=0&&a0<i))return A.a(d5,a0)
b8=d5[a0]
b3+=(b7>>>24)*b8
b4+=(b7>>>16&255)*b8
b5+=(b7>>>8&255)*b8
b6+=(b7&255)*b8}a0=d8?q:r
b1=B.c.R(b3/d6)
b2=B.c.R(b4/d6)
b9=B.c.R(b5/d6)
c0=B.c.R(b6/d6)
o&2&&A.c(c2)
if(!(a0>=0&&a0<c2.length))return A.a(c2,a0)
c2[a0]=(b1<<24|b2<<16|b9<<8|c0)>>>0
d7=!1}}}},B={}
var w=[A,J,B]
var $={}
A.lP.prototype={}
J.fK.prototype={
C(a,b){return a===b},
ga1(a){return A.ez(a)},
E(a){return"Instance of '"+A.fY(a)+"'"},
gaj(a){return A.dd(A.mh(this))}}
J.ef.prototype={
E(a){return String(a)},
d6(a,b){return b||a},
ga1(a){return a?519018:218159},
gaj(a){return A.dd(t.y)},
$iV:1,
$io:1}
J.dm.prototype={
C(a,b){return null==b},
E(a){return"null"},
ga1(a){return 0},
$iV:1}
J.eh.prototype={$ia8:1}
J.cl.prototype={
ga1(a){return A.qm(a)},
E(a){return String(a)}}
J.fX.prototype={}
J.dx.prototype={}
J.bV.prototype={
E(a){var s=a[$.oX()]
if(s==null)s=a[$.mE()]
if(s==null)return this.iy(a)
return"JavaScript function for "+J.bA(s)},
$icP:1}
J.dp.prototype={
ga1(a){return 0},
E(a){return String(a)}}
J.dq.prototype={
ga1(a){return 0},
E(a){return String(a)}}
J.r.prototype={
cI(a,b){return new A.bP(a,A.a5(a).i("@<1>").V(b).i("bP<1,2>"))},
n(a,b){A.a5(a).c.a(b)
a.$flags&1&&A.c(a,29)
a.push(b)},
bM(a,b){a.$flags&1&&A.c(a,"removeAt",1)
if(b<0||b>=a.length)throw A.b(A.m0(b,null))
return a.splice(b,1)[0]},
an(a,b){var s
A.a5(a).i("l<1>").a(b)
a.$flags&1&&A.c(a,"addAll",2)
if(Array.isArray(b)){this.iI(a,b)
return}for(s=J.be(b);s.v();)a.push(s.gD())},
iI(a,b){var s,r
t.I.a(b)
s=b.length
if(s===0)return
if(a===b)throw A.b(A.aN(a))
for(r=0;r<s;++r)a.push(b[r])},
p(a){a.$flags&1&&A.c(a,"clear","clear")
a.length=0},
aX(a,b){return A.eK(a,b,null,A.a5(a).c)},
ah(a,b){if(!(b>=0&&b<a.length))return A.a(a,b)
return a[b]},
ad(a,b,c){var s=a.length
if(b>s)throw A.b(A.aa(b,0,s,"start",null))
if(c==null)c=s
else if(c<b||c>s)throw A.b(A.aa(c,b,s,"end",null))
if(b===c)return A.i([],A.a5(a))
return A.i(a.slice(b,c),A.a5(a))},
c9(a,b,c){A.aP(b,c,a.length)
return A.eK(a,b,c,A.a5(a).c)},
ga0(a){if(a.length>0)return a[0]
throw A.b(A.ah())},
ga8(a){var s=a.length
if(s>0)return a[s-1]
throw A.b(A.ah())},
gap(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
return a[0]}if(s===0)throw A.b(A.ah())
throw A.b(A.ee())},
T(a,b,c,d,e){var s,r,q,p
A.a5(a).i("l<1>").a(d)
a.$flags&2&&A.c(a,5)
A.aP(b,c,a.length)
s=c-b
if(s===0)return
A.aO(e,"skipCount")
r=A.m(d)
r=A.e_(J.lG(d.a,e),r.c,r.y[1])
r=A.ac(r,A.m(r).i("l.E"))
r.$flags=1
q=r
if(s>q.length)throw A.b(A.n6())
if(0<b)for(p=s-1;p>=0;--p){if(!(p>=0&&p<q.length))return A.a(q,p)
a[b+p]=q[p]}else for(p=0;p<s;++p){if(!(p>=0&&p<q.length))return A.a(q,p)
a[b+p]=q[p]}},
ar(a,b,c,d){var s
a.$flags&2&&A.c(a,"fillRange")
A.aP(b,c,a.length)
A.a5(a).c.a(d)
for(s=b;s<c;++s)a[s]=d},
b6(a,b){var s,r
A.a5(a).i("o(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(b.$1(a[r]))return!0
if(a.length!==s)throw A.b(A.aN(a))}return!1},
bf(a,b){var s,r
A.a5(a).i("o(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(!b.$1(a[r]))return!1
if(a.length!==s)throw A.b(A.aN(a))}return!0},
bt(a,b){var s,r,q,p,o,n=A.a5(a)
n.i("d(1,1)?").a(b)
a.$flags&2&&A.c(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.rY()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.ao()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.dU(b,2))
if(p>0)this.jZ(a,p)},
d9(a){return this.bt(a,null)},
jZ(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
ae(a,b){var s
for(s=0;s<a.length;++s)if(J.p(a[s],b))return!0
return!1},
gU(a){return a.length===0},
gai(a){return a.length!==0},
E(a){return A.lM(a,"[","]")},
gK(a){return new J.cN(a,a.length,A.a5(a).i("cN<1>"))},
ga1(a){return A.ez(a)},
gm(a){return a.length},
sm(a,b){a.$flags&1&&A.c(a,"set length","change the length of")
if(b<0)throw A.b(A.aa(b,0,null,"newLength",null))
if(b>a.length)A.a5(a).c.a(null)
a.length=b},
h(a,b){A.j(b)
if(!(b>=0&&b<a.length))throw A.b(A.hL(a,b))
return a[b]},
j(a,b,c){A.a5(a).c.a(c)
a.$flags&2&&A.c(a)
if(!(b>=0&&b<a.length))throw A.b(A.hL(a,b))
a[b]=c},
$iA:1,
$il:1,
$iv:1}
J.fL.prototype={
lL(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.fY(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.i3.prototype={}
J.cN.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
v(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.a6(q)
throw A.b(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iY:1}
J.dn.prototype={
aB(a,b){var s
A.dM(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gen(b)
if(this.gen(a)===s)return 0
if(this.gen(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gen(a){return a===0?1/a<0:a<0},
N(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.b(A.c6(""+a+".toInt()"))},
aA(a){var s,r
if(a>=0){if(a<=2147483647){s=a|0
return a===s?s:s+1}}else if(a>=-2147483648)return a|0
r=Math.ceil(a)
if(isFinite(r))return r
throw A.b(A.c6(""+a+".ceil()"))},
aC(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.b(A.c6(""+a+".floor()"))},
R(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.b(A.c6(""+a+".round()"))},
es(a){if(a<0)return-Math.round(-a)
else return Math.round(a)},
B(a,b,c){if(this.aB(b,c)>0)throw A.b(A.hK(b))
if(this.aB(a,b)<0)return b
if(this.aB(a,c)>0)return c
return a},
E(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
ga1(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
ac(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
if(b<0)return s-b
else return s+b},
a4(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.hd(a,b)},
S(a,b){return(a|0)===a?a/b|0:this.hd(a,b)},
hd(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.b(A.c6("Result of truncating division is "+A.G(s)+": "+A.G(a)+" ~/ "+b))},
bs(a,b){if(b<0)throw A.b(A.hK(b))
return b>31?0:a<<b>>>0},
dJ(a,b){return b>31?0:a<<b>>>0},
it(a,b){var s
if(b<0)throw A.b(A.hK(b))
if(a>0)s=this.h7(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
J(a,b){var s
if(a>0)s=this.h7(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
h7(a,b){return b>31?0:a>>>b},
ca(a,b){if(b<0)throw A.b(A.hK(b))
return this.h8(a,b)},
h8(a,b){if(b>31)return 0
return a>>>b},
gaj(a){return A.dd(t.q)},
$ibR:1,
$ih:1,
$iaE:1}
J.eg.prototype={
bN(a,b){var s=this.bs(1,b-1)
return((a&s-1)>>>0)-((a&s)>>>0)},
gkG(a){var s,r=a<0?-a-1:a,q=r
for(s=32;q>=4294967296;){q=this.S(q,4294967296)
s+=32}return s-Math.clz32(q)},
gaj(a){return A.dd(t.S)},
$iV:1,
$id:1}
J.fM.prototype={
gaj(a){return A.dd(t.i)},
$iV:1}
J.cQ.prototype={
kW(a,b){var s=b.length,r=a.length
if(s>r)return!1
return b===this.ce(a,r-s)},
cd(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
bR(a,b,c){return a.substring(b,A.aP(b,c,a.length))},
ce(a,b){return this.bR(a,b,null)},
ez(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.pS(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.pT(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
b1(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.b(B.aA)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
lc(a,b,c){var s=a.length
if(c>s)throw A.b(A.aa(c,0,s,null,null))
s=a.indexOf(b,c)
return s},
ae(a,b){return A.ud(a,b,0)},
aB(a,b){var s
A.H(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
E(a){return a},
ga1(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gaj(a){return A.dd(t.N)},
gm(a){return a.length},
h(a,b){A.j(b)
if(!(b>=0&&b<a.length))throw A.b(A.hL(a,b))
return a[b]},
$iV:1,
$ibR:1,
$iip:1,
$iq:1}
A.j1.prototype={
n(a,b){t.L.a(b)
B.a.n(this.b,b)
this.a=this.a+b.length},
lG(){var s,r,q,p,o,n,m,l=this,k=l.a
if(k===0)return $.pd()
s=l.b
r=s.length
if(r===1){if(0>=r)return A.a(s,0)
q=s[0]
l.a=0
B.a.p(s)
return q}q=new Uint8Array(k)
for(p=0,o=0;o<s.length;s.length===r||(0,A.a6)(s),++o,p=m){n=s[o]
m=p+n.length
B.o.A(q,p,m,n)}l.a=0
B.a.p(s)
return q},
gm(a){return this.a}}
A.cw.prototype={
gK(a){return new A.e0(J.be(this.gaJ()),A.m(this).i("e0<1,2>"))},
gm(a){return J.a3(this.gaJ())},
gU(a){return J.bz(this.gaJ())},
gai(a){return J.pv(this.gaJ())},
aX(a,b){var s=A.m(this)
return A.e_(J.lG(this.gaJ(),b),s.c,s.y[1])},
ah(a,b){return A.m(this).y[1].a(J.hQ(this.gaJ(),b))},
ga0(a){return A.m(this).y[1].a(J.lD(this.gaJ()))},
ga8(a){return A.m(this).y[1].a(J.mV(this.gaJ()))},
gap(a){return A.m(this).y[1].a(J.lE(this.gaJ()))},
ae(a,b){return J.pt(this.gaJ(),b)},
E(a){return J.bA(this.gaJ())}}
A.e0.prototype={
v(){return this.a.v()},
gD(){return this.$ti.y[1].a(this.a.gD())},
$iY:1}
A.cO.prototype={
gaJ(){return this.a}}
A.f1.prototype={$iA:1}
A.eX.prototype={
h(a,b){return this.$ti.y[1].a(J.I(this.a,A.j(b)))},
j(a,b,c){var s=this.$ti
J.pm(this.a,b,s.c.a(s.y[1].a(c)))},
sm(a,b){J.pz(this.a,b)},
n(a,b){var s=this.$ti
J.lC(this.a,s.c.a(s.y[1].a(b)))},
bM(a,b){return this.$ti.y[1].a(J.py(this.a,b))},
c9(a,b,c){var s=this.$ti
return A.e_(J.px(this.a,b,c),s.c,s.y[1])},
T(a,b,c,d,e){var s=this.$ti
J.lF(this.a,b,c,A.e_(s.i("l<2>").a(d),s.y[1],s.c),e)},
A(a,b,c,d){return this.T(0,b,c,d,0)},
$iA:1,
$iv:1}
A.bP.prototype={
cI(a,b){return new A.bP(this.a,this.$ti.i("@<1>").V(b).i("bP<1,2>"))},
gaJ(){return this.a}}
A.bQ.prototype={
e_(a,b,c){return new A.bQ(this.a,this.$ti.i("@<1,2>").V(b).V(c).i("bQ<1,2,3,4>"))},
ab(a){return this.a.ab(a)},
h(a,b){return this.$ti.i("4?").a(this.a.h(0,b))},
j(a,b,c){var s=this.$ti
s.y[2].a(b)
s.y[3].a(c)
this.a.j(0,s.c.a(b),s.y[1].a(c))},
an(a,b){var s=this.$ti
this.a.an(0,new A.bQ(s.i("X<3,4>").a(b),s.i("bQ<3,4,1,2>")))},
M(a,b){return this.$ti.i("4?").a(this.a.M(0,b))},
p(a){this.a.p(0)},
b_(a,b){this.a.b_(0,new A.hX(this,this.$ti.i("~(3,4)").a(b)))},
gav(){var s=this.$ti
return A.e_(this.a.gav(),s.c,s.y[2])},
gm(a){var s=this.a
return s.gm(s)},
gU(a){var s=this.a
return s.gU(s)},
gai(a){var s=this.a
return s.gai(s)},
gbe(){return this.a.gbe().eo(0,new A.hW(this),this.$ti.i("aj<3,4>"))},
aW(a,b){this.a.aW(0,new A.hY(this,this.$ti.i("o(3,4)").a(b)))}}
A.hX.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.hW.prototype={
$1(a){var s=this.a.$ti
s.i("aj<1,2>").a(a)
return new A.aj(s.y[2].a(a.a),s.y[3].a(a.b),s.i("aj<3,4>"))},
$S(){return this.a.$ti.i("aj<3,4>(aj<1,2>)")}}
A.hY.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
return this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("o(1,2)")}}
A.bD.prototype={
E(a){return"LateInitializationError: "+this.a}}
A.lb.prototype={
$0(){return A.lK(null,t.H)},
$S:32}
A.iE.prototype={}
A.A.prototype={}
A.ap.prototype={
gK(a){var s=this
return new A.bW(s,s.gm(s),A.m(s).i("bW<ap.E>"))},
gU(a){return this.gm(this)===0},
ga0(a){if(this.gm(this)===0)throw A.b(A.ah())
return this.ah(0,0)},
ga8(a){var s=this
if(s.gm(s)===0)throw A.b(A.ah())
return s.ah(0,s.gm(s)-1)},
gap(a){var s=this
if(s.gm(s)===0)throw A.b(A.ah())
if(s.gm(s)>1)throw A.b(A.ee())
return s.ah(0,0)},
ae(a,b){var s,r=this,q=r.gm(r)
for(s=0;s<q;++s){if(J.p(r.ah(0,s),b))return!0
if(q!==r.gm(r))throw A.b(A.aN(r))}return!1},
eo(a,b,c){var s=A.m(this)
return new A.aw(this,s.V(c).i("1(ap.E)").a(b),s.i("@<ap.E>").V(c).i("aw<1,2>"))},
aX(a,b){return A.eK(this,b,null,A.m(this).i("ap.E"))}}
A.cW.prototype={
iB(a,b,c,d){var s,r=this.b
A.aO(r,"start")
s=this.c
if(s!=null){A.aO(s,"end")
if(r>s)throw A.b(A.aa(r,0,s,"start",null))}},
gj7(){var s=J.a3(this.a),r=this.c
if(r==null||r>s)return s
return r},
gke(){var s=J.a3(this.a),r=this.b
if(r>s)return s
return r},
gm(a){var s,r=J.a3(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
ah(a,b){var s=this,r=s.gke()+b
if(b<0||r>=s.gj7())throw A.b(A.i2(b,s.gm(0),s,"index"))
return J.hQ(s.a,r)},
aX(a,b){var s,r,q=this
A.aO(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.e5(q.$ti.i("e5<1>"))
return A.eK(q.a,s,r,q.$ti.c)},
ev(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.z(n),l=m.gm(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.lO(0,n):J.lN(0,n)}r=A.b7(s,m.ah(n,o),b,p.$ti.c)
for(q=1;q<s;++q){B.a.j(r,q,m.ah(n,o+q))
if(m.gm(n)<l)throw A.b(A.aN(p))}return r}}
A.bW.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
v(){var s,r=this,q=r.a,p=J.z(q),o=p.gm(q)
if(r.b!==o)throw A.b(A.aN(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.ah(q,s);++r.c
return!0},
$iY:1}
A.cT.prototype={
gK(a){return new A.ek(J.be(this.a),this.b,A.m(this).i("ek<1,2>"))},
gm(a){return J.a3(this.a)},
gU(a){return J.bz(this.a)},
ga0(a){return this.b.$1(J.lD(this.a))},
ga8(a){return this.b.$1(J.mV(this.a))},
gap(a){return this.b.$1(J.lE(this.a))},
ah(a,b){return this.b.$1(J.hQ(this.a,b))}}
A.e4.prototype={$iA:1}
A.ek.prototype={
v(){var s=this,r=s.b
if(r.v()){s.a=s.c.$1(r.gD())
return!0}s.a=null
return!1},
gD(){var s=this.a
return s==null?this.$ti.y[1].a(s):s},
$iY:1}
A.aw.prototype={
gm(a){return J.a3(this.a)},
ah(a,b){return this.b.$1(J.hQ(this.a,b))}}
A.eQ.prototype={
gK(a){return new A.eR(J.be(this.a),this.b,this.$ti.i("eR<1>"))}}
A.eR.prototype={
v(){var s,r
for(s=this.a,r=this.b;s.v();)if(r.$1(s.gD()))return!0
return!1},
gD(){return this.a.gD()},
$iY:1}
A.c2.prototype={
aX(a,b){A.hS(b,"count",t.S)
A.aO(b,"count")
return new A.c2(this.a,this.b+b,A.m(this).i("c2<1>"))},
gK(a){var s=this.a
return new A.eG(s.gK(s),this.b,A.m(this).i("eG<1>"))}}
A.dk.prototype={
gm(a){var s=this.a,r=s.gm(s)-this.b
if(r>=0)return r
return 0},
aX(a,b){A.hS(b,"count",t.S)
A.aO(b,"count")
return new A.dk(this.a,this.b+b,this.$ti)},
$iA:1}
A.eG.prototype={
v(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.v()
this.b=0
return s.v()},
gD(){return this.a.gD()},
$iY:1}
A.e5.prototype={
gK(a){return B.at},
gU(a){return!0},
gm(a){return 0},
ga0(a){throw A.b(A.ah())},
ga8(a){throw A.b(A.ah())},
gap(a){throw A.b(A.ah())},
ah(a,b){throw A.b(A.aa(b,0,0,"index",null))},
ae(a,b){return!1},
aX(a,b){A.aO(b,"count")
return this},
ev(a,b){var s=this.$ti.c
return b?J.lO(0,s):J.lN(0,s)}}
A.e6.prototype={
v(){return!1},
gD(){throw A.b(A.ah())},
$iY:1}
A.eS.prototype={
gK(a){return new A.eT(J.be(this.a),this.$ti.i("eT<1>"))}}
A.eT.prototype={
v(){var s,r
for(s=this.a,r=this.$ti.c;s.v();)if(r.b(s.gD()))return!0
return!1},
gD(){return this.$ti.c.a(this.a.gD())},
$iY:1}
A.a1.prototype={
cF(a,b){return A.k(A.c6("Cannot "+b+" a fixed-length list"))},
sm(a,b){this.cF(a,"change the length of")},
n(a,b){A.av(a).i("a1.E").a(b)
return this.cF(a,"add to")},
an(a,b){A.av(a).i("l<a1.E>").a(b)
return this.cF(a,"add to")},
bM(a,b){return this.cF(a,"remove from")}}
A.fw.prototype={}
A.f8.prototype={$r:"+(1)",$s:1}
A.f9.prototype={$r:"+contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width(1,2,3,4,5,6,7,8,9,10)",$s:26}
A.fa.prototype={$r:"+contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(1,2,3,4,5,6,7,8,9,10,11,12)",$s:27}
A.fb.prototype={$r:"+entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes(1,2,3,4,5,6,7,8,9,10,11,12,13)",$s:28}
A.w.prototype={$r:"+(1,2)",$s:2}
A.cB.prototype={$r:"+compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes(1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24)",$s:29}
A.dD.prototype={$r:"+calls,copiedBytes(1,2)",$s:3}
A.fc.prototype={$r:"+lastTouch,requiredFrames(1,2)",$s:5}
A.aQ.prototype={$r:"+(1,2,3)",$s:6}
A.fd.prototype={$r:"+contentKey,requestId(1,2,3)",$s:7}
A.dE.prototype={$r:"+entryKey,workerRamBytes(1,2,3)",$s:8}
A.fe.prototype={$r:"+fpHi,fpLo,writtenWords(1,2,3)",$s:11}
A.cC.prototype={$r:"+message,requestId(1,2,3)",$s:9}
A.dF.prototype={$r:"+requestId,workerRamBytes(1,2,3)",$s:10}
A.bv.prototype={$r:"+(1,2,3,4)",$s:12}
A.dG.prototype={$r:"+aliased,entryDiskBytes,fpHi,fpLo(1,2,3,4)",$s:14}
A.d6.prototype={$r:"+bottom,left,right,top(1,2,3,4)",$s:15}
A.ff.prototype={$r:"+bytes,contentKey,options(1,2,3,4)",$s:13}
A.fg.prototype={$r:"+height,width,x,y(1,2,3,4)",$s:16}
A.dH.prototype={$r:"+originalRgb,path,property,slot(1,2,3,4)",$s:17}
A.dI.prototype={$r:"+(1,2,3,4,5)",$s:18}
A.dJ.prototype={$r:"+compressedBytes,crc31,entryDiskBytes,fpHi,fpLo(1,2,3,4,5)",$s:20}
A.fh.prototype={$r:"+deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes(1,2,3,4,5)",$s:19}
A.cb.prototype={$r:"+isEmpty,maxX,maxY,minX,minY(1,2,3,4,5)",$s:21}
A.fi.prototype={$r:"+(1,2,3,4,5,6)",$s:22}
A.fj.prototype={$r:"+bytes,contentKey,options,sourceId,theme(1,2,3,4,5,6)",$s:23}
A.cD.prototype={$r:"+compressedCount,frameIndex,presented,renderMicros,requestId,vectorCount(1,2,3,4,5,6,7)",$s:24}
A.cE.prototype={$r:"+bytes,codec,fpHi,fpLo,maxX,maxY,minX,minY,words(1,2,3,4,5,6,7,8,9)",$s:25}
A.e1.prototype={
e_(a,b,c){var s=A.m(this)
return A.nh(this,s.c,s.y[1],b,c)},
gU(a){return this.gm(this)===0},
gai(a){return this.gm(this)!==0},
E(a){return A.lU(this)},
j(a,b,c){var s=A.m(this)
s.c.a(b)
s.y[1].a(c)
A.fF()},
M(a,b){A.fF()},
p(a){A.fF()},
an(a,b){A.m(this).i("X<1,2>").a(b)
A.fF()},
gbe(){return new A.dK(this.kY(),A.m(this).i("dK<aj<1,2>>"))},
kY(){var s=this
return function(){var r=0,q=1,p=[],o,n,m,l,k
return function $async$gbe(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gav(),o=o.gK(o),n=A.m(s),m=n.y[1],n=n.i("aj<1,2>")
case 2:if(!o.v()){r=3
break}l=o.gD()
k=s.h(0,l)
r=4
return a.b=new A.aj(l,k==null?m.a(k):k,n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
aW(a,b){A.m(this).i("o(1,2)").a(b)
A.fF()},
$iX:1}
A.bS.prototype={
gm(a){return this.b.length},
gfw(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
ab(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.ab(b))return null
return this.b[this.a[b]]},
b_(a,b){var s,r,q,p
this.$ti.i("~(1,2)").a(b)
s=this.gfw()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])},
gav(){return new A.f2(this.gfw(),this.$ti.i("f2<1>"))}}
A.f2.prototype={
gm(a){return this.a.length},
gU(a){return 0===this.a.length},
gai(a){return 0!==this.a.length},
gK(a){var s=this.a
return new A.d2(s,s.length,this.$ti.i("d2<1>"))}}
A.d2.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
v(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0},
$iY:1}
A.e2.prototype={
n(a,b){A.m(this).c.a(b)
A.pJ()}}
A.Q.prototype={
gm(a){return this.b},
gU(a){return this.b===0},
gai(a){return this.b!==0},
gK(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.d2(s,s.length,r.$ti.i("d2<1>"))},
ae(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.is.prototype={
$0(){return B.c.aC(1000*this.a.now())},
$S:1}
A.eF.prototype={}
A.iR.prototype={
b0(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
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
A.ex.prototype={
E(a){return"Null check operator used on a null value"}}
A.fO.prototype={
E(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.hc.prototype={
E(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.io.prototype={
E(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.e7.prototype={}
A.fm.prototype={
E(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$ibo:1}
A.cj.prototype={
E(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.oW(r==null?"unknown":r)+"'"},
$icP:1,
glN(){return this},
$C:"$1",
$R:1,
$D:null}
A.fB.prototype={$C:"$0",$R:0}
A.fC.prototype={$C:"$2",$R:2}
A.h9.prototype={}
A.h6.prototype={
E(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.oW(s)+"'"}}
A.dj.prototype={
C(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.dj))return!1
return this.$_target===b.$_target&&this.a===b.a},
ga1(a){return(A.cJ(this.a)^A.ez(this.$_target))>>>0},
E(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.fY(this.a)+"'")}}
A.h4.prototype={
E(a){return"RuntimeError: "+this.a}}
A.hF.prototype={
E(a){return"Assertion failed: Reached dead code"}}
A.bh.prototype={
gm(a){return this.a},
gU(a){return this.a===0},
gai(a){return this.a!==0},
gav(){return new A.ai(this,A.m(this).i("ai<1>"))},
gbe(){return new A.aZ(this,A.m(this).i("aZ<1,2>"))},
ab(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.ld(a)},
ld(a){var s=this.d
if(s==null)return!1
return this.c5(this.fm(s,a),a)>=0},
an(a,b){A.m(this).i("X<1,2>").a(b).b_(0,new A.i4(this))},
h(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.le(b)},
le(a){var s,r,q=this.d
if(q==null)return null
s=this.fm(q,a)
r=this.c5(s,a)
if(r<0)return null
return s[r].b},
j(a,b,c){var s,r,q=this,p=A.m(q)
p.c.a(b)
p.y[1].a(c)
if(typeof b=="string"){s=q.b
q.eP(s==null?q.b=q.dA():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.eP(r==null?q.c=q.dA():r,b,c)}else q.lg(b,c)},
lg(a,b){var s,r,q,p,o=this,n=A.m(o)
n.c.a(a)
n.y[1].a(b)
s=o.d
if(s==null)s=o.d=o.dA()
r=o.d2(a)
q=s[r]
if(q==null)s[r]=[o.dB(a,b)]
else{p=o.c5(q,a)
if(p>=0)q[p].b=b
else q.push(o.dB(a,b))}},
lu(a,b){var s,r,q=this,p=A.m(q)
p.c.a(a)
p.i("2()").a(b)
if(q.ab(a)){s=q.h(0,a)
return s==null?p.y[1].a(s):s}r=b.$0()
q.j(0,a,r)
return r},
M(a,b){var s=this
if(typeof b=="string")return s.h0(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.h0(s.c,b)
else return s.lf(b)},
lf(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.d2(a)
r=n[s]
q=o.c5(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.hj(p)
if(r.length===0)delete n[s]
return p.b},
p(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.dc()}},
b_(a,b){var s,r,q=this
A.m(q).i("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.b(A.aN(q))
s=s.c}},
eP(a,b,c){var s,r=A.m(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.dB(b,c)
else s.b=c},
h0(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.hj(s)
delete a[b]
return s.b},
dc(){this.r=this.r+1&1073741823},
dB(a,b){var s=this,r=A.m(s),q=new A.i8(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else{r=s.f
r.toString
q.d=r
s.f=r.c=q}++s.a
s.dc()
return q},
hj(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.dc()},
d2(a){return J.a7(a)&1073741823},
fm(a,b){return a[this.d2(b)]},
c5(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.p(a[r].a,b))return r
return-1},
E(a){return A.lU(this)},
dA(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ilS:1}
A.i4.prototype={
$2(a,b){var s=this.a,r=A.m(s)
s.j(0,r.c.a(a),r.y[1].a(b))},
$S(){return A.m(this.a).i("~(1,2)")}}
A.i8.prototype={}
A.ai.prototype={
gm(a){return this.a.a},
gU(a){return this.a.a===0},
gK(a){var s=this.a
return new A.ej(s,s.r,s.e,this.$ti.i("ej<1>"))},
ae(a,b){return this.a.ab(b)}}
A.ej.prototype={
gD(){return this.d},
v(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aN(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iY:1}
A.bi.prototype={
gm(a){return this.a.a},
gU(a){return this.a.a===0},
gK(a){var s=this.a
return new A.a9(s,s.r,s.e,this.$ti.i("a9<1>"))}}
A.a9.prototype={
gD(){return this.d},
v(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aN(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}},
$iY:1}
A.aZ.prototype={
gm(a){return this.a.a},
gU(a){return this.a.a===0},
gK(a){var s=this.a
return new A.ei(s,s.r,s.e,this.$ti.i("ei<1,2>"))}}
A.ei.prototype={
gD(){var s=this.d
s.toString
return s},
v(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aN(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.aj(s.a,s.b,r.$ti.i("aj<1,2>"))
r.c=s.c
return!0}},
$iY:1}
A.Z.prototype={
d2(a){return A.cJ(a)&1073741823},
c5(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;++r){q=a[r].a
if(q==null?b==null:q===b)return r}return-1}}
A.l2.prototype={
$1(a){return this.a(a)},
$S:41}
A.l3.prototype={
$2(a,b){return this.a(a,b)},
$S:37}
A.l4.prototype={
$1(a){return this.a(A.H(a))},
$S:38}
A.N.prototype={
E(a){return this.hg(!1)},
hg(a){var s,r,q,p,o,n=this.ji(),m=this.bU(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
if(!(q<m.length))return A.a(m,q)
o=m[q]
l=a?l+A.nn(o):l+A.G(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
ji(){var s,r=this.$s
while($.k7.length<=r)B.a.n($.k7,null)
s=$.k7[r]
if(s==null){s=this.j_()
B.a.j($.k7,r,s)}return s},
j_(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=A.i(new Array(l),t.G)
for(s=0;s<l;++s)k[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
B.a.j(k,q,r[s])}}return A.bj(k,t.K)}}
A.cA.prototype={
bU(){return[this.a,this.b]},
C(a,b){if(b==null)return!1
return b instanceof A.cA&&this.$s===b.$s&&J.p(this.a,b.a)&&J.p(this.b,b.b)},
ga1(a){return A.cq(this.$s,this.a,this.b,B.i,B.i,B.i)}}
A.dC.prototype={
bU(){return[this.a]},
C(a,b){if(b==null)return!1
return b instanceof A.dC&&this.$s===b.$s&&J.p(this.a,b.a)},
ga1(a){return A.cq(this.$s,this.a,B.i,B.i,B.i,B.i)}}
A.bu.prototype={
bU(){return[this.a,this.b,this.c]},
C(a,b){var s=this
if(b==null)return!1
return b instanceof A.bu&&s.$s===b.$s&&J.p(s.a,b.a)&&J.p(s.b,b.b)&&J.p(s.c,b.c)},
ga1(a){var s=this
return A.cq(s.$s,s.a,s.b,s.c,B.i,B.i)}}
A.ad.prototype={
bU(){return this.a},
C(a,b){if(b==null)return!1
return b instanceof A.ad&&this.$s===b.$s&&A.rg(this.a,b.a)},
ga1(a){return A.cq(this.$s,A.ey(this.a),B.i,B.i,B.i,B.i)}}
A.fN.prototype={
E(a){return"RegExp/"+this.a+"/"+this.b.flags},
gjB(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.na(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
hZ(a){var s=this.b.exec(a)
if(s==null)return null
return new A.f3(s)},
kC(a,b,c){var s=b.length
if(c>s)throw A.b(A.aa(c,0,s,null,null))
return new A.he(this,b,c)},
hq(a,b){return this.kC(0,b,0)},
jg(a,b){var s,r=this.gjB()
if(r==null)r=A.cg(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.f3(s)},
$iip:1,
$iqp:1}
A.f3.prototype={
h(a,b){var s
A.j(b)
s=this.b
if(!(b>=0&&b<s.length))return A.a(s,b)
return s[b]},
$ih_:1}
A.he.prototype={
gK(a){return new A.dy(this.a,this.b,this.c)}}
A.dy.prototype={
gD(){var s=this.d
return s==null?t.lu.a(s):s},
v(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.jg(l,s)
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
$iY:1}
A.j2.prototype={
a3(){var s=this.b
if(s===this)throw A.b(new A.bD("Local '' has not been initialized."))
return s},
see(a){if(this.b!==this)throw A.b(new A.bD("Local '' has already been initialized."))
this.b=a}}
A.co.prototype={
gaj(a){return B.cd},
hB(a,b,c){A.bK(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
cH(a,b,c){A.bK(a,b,c)
if(c==null)c=B.b.S(a.byteLength-b,4)
return new Uint32Array(a,b,c)},
hA(a){return this.cH(a,0,null)},
hy(a,b,c){A.bK(a,b,c)
if(c==null)c=B.b.S(a.byteLength-b,4)
return new Float32Array(a,b,c)},
kD(a,b,c){A.bK(a,b,c)
c=B.b.S(a.byteLength-b,8)
return new Float64Array(a,b,c)},
hz(a){return this.kD(a,0,null)},
hx(a,b,c){A.bK(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
$iV:1,
$ico:1}
A.ds.prototype={$ids:1}
A.es.prototype={
gaR(a){if(((a.$flags|0)&2)!==0)return new A.km(a.buffer)
else return a.buffer},
jw(a,b,c,d){var s=A.aa(b,0,c,d,null)
throw A.b(s)},
eU(a,b,c,d){if(b>>>0!==b||b>c)this.jw(a,b,c,d)},
$iab:1}
A.km.prototype={
hB(a,b,c){var s=A.lY(this.a,b,c)
s.$flags=3
return s},
cH(a,b,c){var s=A.lX(this.a,b,c)
s.$flags=3
return s},
hA(a){return this.cH(0,0,null)},
hy(a,b,c){var s=A.ii(this.a,b,c)
s.$flags=3
return s},
hz(a){var s=A.qe(this.a,0,null)
s.$flags=3
return s},
hx(a,b,c){var s=A.qb(this.a,b,c)
s.$flags=3
return s}}
A.el.prototype={
gaj(a){return B.ce},
eH(a,b,c,d){throw A.b(A.c6("Uint64 accessor not supported by dart2js."))},
$iV:1,
$ilH:1}
A.ax.prototype={
gm(a){return a.length},
h6(a,b,c,d,e){var s,r,q=a.length
this.eU(a,b,q,"start")
this.eU(a,c,q,"end")
if(b>c)throw A.b(A.aa(b,0,c,null,null))
s=c-b
if(e<0)throw A.b(A.a4(e,null))
r=d.length
if(r-e<s)throw A.b(A.at("Not enough elements"))
if(e!==0||r!==s)d=d.subarray(e,e+s)
a.set(d,b)},
$iaY:1}
A.cp.prototype={
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
j(a,b,c){A.S(c)
a.$flags&2&&A.c(a)
A.ch(b,a,a.length)
a[b]=c},
T(a,b,c,d,e){t.id.a(d)
a.$flags&2&&A.c(a,5)
if(t.dQ.b(d)){this.h6(a,b,c,d,e)
return}this.eN(a,b,c,d,e)},
A(a,b,c,d){return this.T(a,b,c,d,0)},
$iA:1,
$il:1,
$iv:1}
A.b_.prototype={
j(a,b,c){A.j(c)
a.$flags&2&&A.c(a)
A.ch(b,a,a.length)
a[b]=c},
T(a,b,c,d,e){t.fm.a(d)
a.$flags&2&&A.c(a,5)
if(t.aj.b(d)){this.h6(a,b,c,d,e)
return}this.eN(a,b,c,d,e)},
A(a,b,c,d){return this.T(a,b,c,d,0)},
$iA:1,
$il:1,
$iv:1}
A.du.prototype={
gaj(a){return B.cf},
ad(a,b,c){return new Float32Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1,
$idu:1,
$ibg:1}
A.eo.prototype={
gaj(a){return B.cg},
ad(a,b,c){return new Float64Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1,
$idl:1}
A.fU.prototype={
gaj(a){return B.ch},
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
ad(a,b,c){return new Int16Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1}
A.ep.prototype={
gaj(a){return B.ci},
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
ad(a,b,c){return new Int32Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1,
$ied:1}
A.er.prototype={
gaj(a){return B.cj},
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
ad(a,b,c){return new Int8Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1,
$ilL:1}
A.et.prototype={
gaj(a){return B.cl},
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
ad(a,b,c){return new Uint16Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1,
$im8:1}
A.eu.prototype={
gaj(a){return B.cm},
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
ad(a,b,c){return new Uint32Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1,
$icv:1}
A.ew.prototype={
gaj(a){return B.cn},
gm(a){return a.length},
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
ad(a,b,c){return new Uint8ClampedArray(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1}
A.c_.prototype={
gaj(a){return B.co},
gm(a){return a.length},
h(a,b){A.j(b)
A.ch(b,a,a.length)
return a[b]},
ad(a,b,c){return new Uint8Array(a.subarray(b,A.cG(b,c,a.length)))},
$iV:1,
$ic_:1,
$ibq:1}
A.f4.prototype={}
A.f5.prototype={}
A.f6.prototype={}
A.f7.prototype={}
A.bn.prototype={
i(a){return A.fv(v.typeUniverse,this,a)},
V(a){return A.o4(v.typeUniverse,this,a)}}
A.hq.prototype={}
A.kk.prototype={
E(a){return A.aL(this.a,null)}}
A.ho.prototype={
E(a){return this.a}}
A.dL.prototype={$ic4:1}
A.iX.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:11}
A.iW.prototype={
$1(a){var s,r
this.a.a=t.O.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:29}
A.iY.prototype={
$0(){this.a.$0()},
$S:5}
A.iZ.prototype={
$0(){this.a.$0()},
$S:5}
A.kh.prototype={
iE(a,b){if(self.setTimeout!=null)self.setTimeout(A.dU(new A.ki(this,b),0),a)
else throw A.b(A.c6("`setTimeout()` not found."))}}
A.ki.prototype={
$0(){this.b.$0()},
$S:0}
A.hf.prototype={}
A.ku.prototype={
$1(a){return this.a.$2(0,a)},
$S:6}
A.kv.prototype={
$2(a,b){this.a.$2(1,new A.e7(a,t.l.a(b)))},
$S:56}
A.kV.prototype={
$2(a,b){this.a(A.j(a),b)},
$S:61}
A.fq.prototype={
gD(){var s=this.b
return s==null?this.$ti.c.a(s):s},
k7(a,b){var s,r,q
a=a
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
v(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.v()){o.b=s.gD()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.k7(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.nX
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
o.a=A.nX
throw n
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=1
continue}throw A.b(A.at("sync*"))}return!1},
lP(a){var s,r,q=this
if(a instanceof A.dK){s=a.a()
r=q.e
if(r==null)r=q.e=[]
B.a.n(r,q.a)
q.a=s
return 2}else{q.d=J.be(a)
return 2}},
$iY:1}
A.dK.prototype={
gK(a){return new A.fq(this.a(),this.$ti.i("fq<1>"))}}
A.b6.prototype={
E(a){return A.G(this.a)},
$ia_:1,
gcc(){return this.b}}
A.hk.prototype={
hI(a){var s=this.a
if((s.a&30)!==0)throw A.b(A.at("Future already completed"))
s.de(A.rX(a,null))}}
A.eV.prototype={}
A.c8.prototype={
lm(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.cA(s,t.iW.a(this.d),a.a,t.y,t.K)},
l9(a){var s,r=this,q=r.e,p=null,o=t.z,n=t.K,m=a.a,l=r.b.b
if(t.U.b(q))p=l.k8(l,q,m,a.b,o,n,t.l)
else p=l.cA(l,t.w.a(q),m,o,n)
try{o=r.$ti.i("2/").a(p)
return o}catch(s){if(t.do.b(A.aG(s))){if((r.c&1)!==0)throw A.b(A.a4("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.b(A.a4("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.a0.prototype={
eu(a,b,c){var s,r,q,p=this.$ti
p.V(c).i("1/(2)").a(a)
s=$.a2
if(s===B.p){if(b!=null&&!t.U.b(b)&&!t.w.b(b))throw A.b(A.dh(b,"onError",u.c))}else{r=p.c
a=s.cw(s,c.i("@<0/>").V(r).i("1(2)").a(a),c.i("0/"),r)
if(b!=null)b=A.tm(b,s)}q=new A.a0(s,c.i("a0<0>"))
r=b==null?1:3
this.cf(new A.c8(q,r,a,b,p.i("@<1>").V(c).i("c8<1,2>")))
return q},
lH(a,b){return this.eu(a,null,b)},
he(a,b,c){var s,r=this.$ti
r.V(c).i("1/(2)").a(a)
s=new A.a0($.a2,c.i("a0<0>"))
this.cf(new A.c8(s,19,a,b,r.i("@<1>").V(c).i("c8<1,2>")))
return s},
ie(a){var s,r,q
t.mY.a(a)
s=this.$ti
r=$.a2
q=new A.a0(r,s)
if(r!==B.p)a=r.cv(r,a,t.z)
this.cf(new A.c8(q,8,a,null,s.i("c8<1,1>")))
return q},
k9(a){this.a=this.a&1|16
this.c=a},
cg(a){this.a=a.a&30|this.a&1
this.c=a.c},
cf(a){var s,r=this,q=r.a
if(q<=3){a.a=t.F.a(r.c)
r.c=a}else{if((q&4)!==0){s=t._.a(r.c)
if((s.a&24)===0){s.cf(a)
return}r.cg(s)}q=r.b
q.bY(q,new A.jI(r,a))}},
fS(a){var s,r,q,p,o,n,m=this,l={}
l.a=a
if(a==null)return
s=m.a
if(s<=3){r=t.F.a(m.c)
m.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){n=t._.a(m.c)
if((n.a&24)===0){n.fS(a)
return}m.cg(n)}l.a=m.cz(a)
s=m.b
s.bY(s,new A.jM(l,m))}},
bX(){var s=t.F.a(this.c)
this.c=null
return this.cz(s)},
cz(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
f5(a){var s,r=this
r.$ti.c.a(a)
s=r.bX()
r.a=8
r.c=a
A.d1(r,s)},
iZ(a){var s=this.bX()
this.cg(a)
A.d1(this,s)},
ci(a){var s=this.bX()
this.k9(a)
A.d1(this,s)},
iY(a,b){A.cg(a)
t.l.a(b)
this.ci(new A.b6(a,b))},
dd(a){var s=this.$ti
s.i("1/").a(a)
if(s.i("aH<1>").b(a)){this.eT(a)
return}this.iK(a)},
iK(a){var s,r=this
r.$ti.c.a(a)
r.a^=2
s=r.b
s.bY(s,new A.jK(r,a))},
eT(a){A.ma(this.$ti.i("aH<1>").a(a),this,!1)
return},
de(a){var s
this.a^=2
s=this.b
s.bY(s,new A.jJ(this,a))},
$iaH:1}
A.jI.prototype={
$0(){A.d1(this.a,this.b)},
$S:0}
A.jM.prototype={
$0(){A.d1(this.b,this.a.a)},
$S:0}
A.jL.prototype={
$0(){A.ma(this.a.a,this.b,!0)},
$S:0}
A.jK.prototype={
$0(){this.a.f5(this.b)},
$S:0}
A.jJ.prototype={
$0(){this.a.ci(this.b)},
$S:0}
A.jP.prototype={
$0(){var s,r,q,p,o,n,m,l=this,k=null
try{q=l.a.a
p=q.b.b
k=p.cB(p,t.mY.a(q.d),t.z)}catch(o){s=A.aG(o)
r=A.de(o)
if(l.c&&t.v.a(l.b.a.c).a===s){q=l.a
q.c=t.v.a(l.b.a.c)}else{q=l.a
q.c=new A.b6(s,r)}q.b=!0
return}if(k instanceof A.a0&&(k.a&24)!==0){if((k.a&16)!==0){q=l.a
q.c=t.v.a(k.c)
q.b=!0}return}if(k instanceof A.a0){n=l.b.a
m=new A.a0(n.b,n.$ti)
k.eu(new A.jQ(m,n),new A.jR(m),t.H)
q=l.a
q.c=m
q.b=!1}},
$S:0}
A.jQ.prototype={
$1(a){this.a.iZ(this.b)},
$S:11}
A.jR.prototype={
$2(a,b){A.cg(a)
t.l.a(b)
this.a.ci(new A.b6(a,b))},
$S:33}
A.jO.prototype={
$0(){var s,r,q,p,o,n,m,l,k
try{q=this.a
p=q.a
o=p.$ti
n=o.c
m=n.a(this.b)
l=p.b.b
q.c=l.cA(l,o.i("2/(1)").a(p.d),m,o.i("2/"),n)}catch(k){s=A.aG(k)
r=A.de(k)
q=this.a
q.c=new A.b6(s,r)
q.b=!0}},
$S:0}
A.jN.prototype={
$0(){var s,r,q,p,o,n,m=this
try{s=t.v.a(m.a.a.c)
p=m.b
if(p.a.lm(s)&&p.a.e!=null){p.c=p.a.l9(s)
p.b=!1}}catch(o){r=A.aG(o)
q=A.de(o)
p=t.v.a(m.a.a.c)
if(p.a===r){n=m.b
n.c=p
p=n}else{p=m.b
p.c=new A.b6(r,q)}p.b=!0}},
$S:0}
A.hg.prototype={}
A.eJ.prototype={
gm(a){var s={},r=new A.a0($.a2,t.hy)
s.a=0
this.i6(new A.iJ(s,this),!0,new A.iK(s,r),r.giX())
return r}}
A.iJ.prototype={
$1(a){this.b.$ti.c.a(a);++this.a.a},
$S(){return this.b.$ti.i("~(1)")}}
A.iK.prototype={
$0(){var s=this.b,r=s.$ti,q=r.i("1/").a(this.a.a),p=s.bX()
r.c.a(q)
s.a=8
s.c=q
A.d1(s,p)},
$S:0}
A.fn.prototype={
gjL(){var s,r=this
if((r.b&8)===0)return A.m(r).i("bs<1>?").a(r.a)
s=A.m(r)
return s.i("bs<1>?").a(s.i("fo<1>").a(r.a).gdT())},
fc(){var s,r,q=this
if((q.b&8)===0){s=q.a
if(s==null)s=q.a=new A.bs(A.m(q).i("bs<1>"))
return A.m(q).i("bs<1>").a(s)}r=A.m(q)
s=r.i("fo<1>").a(q.a).gdT()
return r.i("bs<1>").a(s)},
ghc(){var s=this.a
if((this.b&8)!==0)s=t.gL.a(s).gdT()
return A.m(this).i("dB<1>").a(s)},
eR(){if((this.b&4)!==0)return new A.c3("Cannot add event after closing")
return new A.c3("Cannot add event while adding a stream")},
fb(){var s=this.c
if(s==null)s=this.c=(this.b&2)!==0?$.mF():new A.a0($.a2,t.cU)
return s},
n(a,b){var s,r=this,q=A.m(r)
q.c.a(b)
s=r.b
if(s>=4)throw A.b(r.eR())
if((s&1)!==0)r.dH(b)
else if((s&3)===0)r.fc().n(0,new A.cY(b,q.i("cY<1>")))},
e2(){var s=this,r=s.b
if((r&4)!==0)return s.fb()
if(r>=4)throw A.b(s.eR())
r=s.b=r|4
if((r&1)!==0)s.dI()
else if((r&3)===0)s.fc().n(0,B.a2)
return s.fb()},
ki(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=this,h=A.m(i)
h.i("~(1)?").a(a)
t.jE.a(c)
if((i.b&3)!==0)throw A.b(A.at("Stream has already been listened to."))
s=h.c
r=$.a2
q=d?1:0
p=b!=null?32:0
o=t.H
s=r.cw(r,t.bm.V(s).i("1(2)").a(a),o,s)
A.qZ(r,b)
n=c==null?A.tC():c
m=t.O
l=new A.dB(i,s,r.cv(r,m.a(n),o),r,q|p,h.i("dB<1>"))
k=i.gjL()
if(((i.b|=1)&8)!==0){j=h.i("fo<1>").a(i.a)
j.sdT(l)
j.lD()}else i.a=l
l.ka(k)
h=m.a(new A.kf(i))
s=l.e
l.e=s|64
h.$0()
l.e&=4294967231
l.eV((s&4)!==0)
return l},
jT(a){var s,r,q=this,p=A.m(q)
p.i("h7<1>").a(a)
s=null
if((q.b&8)!==0)s=p.i("fo<1>").a(q.a).lQ()
q.a=null
q.b=q.b&4294967286|2
r=q.r
new A.ke(q).$0()
return s},
$inw:1,
$inV:1,
$id_:1}
A.kf.prototype={
$0(){A.mq(this.a.d)},
$S:0}
A.ke.prototype={
$0(){var s=this.a.c
if(s!=null&&(s.a&30)===0)s.dd(null)},
$S:0}
A.hh.prototype={
dH(a){var s=this.$ti
s.c.a(a)
this.ghc().eQ(new A.cY(a,s.i("cY<1>")))},
dI(){this.ghc().eQ(B.a2)}}
A.dz.prototype={}
A.dA.prototype={
ga1(a){return(A.ez(this.a)^892482866)>>>0},
C(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.dA&&b.a===this.a}}
A.dB.prototype={
fC(){return this.w.jT(this)},
fD(){var s=this.w,r=A.m(s)
r.i("h7<1>").a(this)
if((s.b&8)!==0)r.i("fo<1>").a(s.a).lV()
A.mq(s.e)},
fE(){var s=this.w,r=A.m(s)
r.i("h7<1>").a(this)
if((s.b&8)!==0)r.i("fo<1>").a(s.a).lD()
A.mq(s.f)}}
A.eW.prototype={
ka(a){var s=this
A.m(s).i("bs<1>?").a(a)
if(a==null)return
s.r=a
if(a.c!=null){s.e|=128
a.d7(s)}},
fD(){},
fE(){},
fC(){return null},
eQ(a){var s,r=this,q=r.r
if(q==null)q=r.r=new A.bs(A.m(r).i("bs<1>"))
q.n(0,a)
s=r.e
if((s&128)===0){s|=128
r.e=s
if(s<256)q.d7(r)}},
dH(a){var s,r=this,q=A.m(r).c
q.a(a)
s=r.e
r.e=s|64
r.d.lF(r.a,a,q)
r.e&=4294967231
r.eV((s&4)!==0)},
dI(){var s,r=this,q=new A.j0(r),p=r.e|=8
if((p&128)!==0){s=r.r
if(s.a===1)s.a=3}if((p&64)===0)r.r=null
p=r.f=r.fC()
r.e|=16
if(p!=null&&p!==$.mF())p.ie(q)
else q.$0()},
eV(a){var s,r,q=this,p=q.e
if((p&128)!==0&&q.r.c==null){p=q.e=p&4294967167
s=!1
if((p&4)!==0)if(p<256){s=q.r
s=s==null?null:s.c==null
s=s!==!1}if(s){p&=4294967291
q.e=p}}for(;;a=r){if((p&8)!==0){q.r=null
return}r=(p&4)!==0
if(a===r)break
q.e=p^64
if(r)q.fD()
else q.fE()
p=q.e&=4294967231}if((p&128)!==0&&p<256)q.r.d7(q)},
$ih7:1,
$id_:1}
A.j0.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=r|74
s.d.lE(s.c)
s.e&=4294967231},
$S:0}
A.fp.prototype={
i6(a,b,c,d){var s=this.$ti
s.i("~(1)?").a(a)
t.jE.a(c)
return this.a.ki(s.i("~(1)?").a(a),d,c,b===!0)},
li(a){return this.i6(a,null,null,null)}}
A.cx.prototype={
sc7(a){this.a=t.lT.a(a)},
gc7(){return this.a}}
A.cY.prototype={
ia(a){this.$ti.i("d_<1>").a(a).dH(this.b)}}
A.hl.prototype={
ia(a){a.dI()},
gc7(){return null},
sc7(a){throw A.b(A.at("No events after a done."))},
$icx:1}
A.bs.prototype={
d7(a){var s,r=this
r.$ti.i("d_<1>").a(a)
s=r.a
if(s===1)return
if(s>=1){r.a=1
return}A.ua(new A.k4(r,a))
r.a=1},
n(a,b){var s=this,r=s.c
if(r==null)s.b=s.c=b
else{r.sc7(b)
s.c=b}}}
A.k4.prototype={
$0(){var s,r,q,p=this.a,o=p.a
p.a=0
if(o===3)return
s=p.$ti.i("d_<1>").a(this.b)
r=p.b
q=r.gc7()
p.b=q
if(q==null)p.c=null
r.ia(s)},
$S:0}
A.hA.prototype={}
A.iU.prototype={
lE(a){var s,r,q,p,o=this
t.O.a(a)
try{q=o.cB(o,a,t.H)
return q}catch(p){s=A.aG(p)
r=A.de(p)
o.cs(o,s,r)}},
lF(a,b,c){var s,r,q,p,o=this
c.i("~(0)").a(a)
c.a(b)
try{q=o.cA(o,a,b,t.H,c)
return q}catch(p){s=A.aG(p)
r=A.de(p)
o.cs(o,s,r)}},
kF(a,b){return new A.iV(this,this.cv(this,b.i("0()").a(a),b),b)},
h(a,b){var s
while(!1){s=null.glU(null).h(0,b)
return s}return null},
cs(a,b,c){var s=null
A.tn(b,t.l.a(c))
return},
cB(a,b,c){var s,r,q
c.i("0()").a(b)
r=$.a2
if(r===a)return b.$0()
s=r
$.a2=a
try{r=b.$0()
return r}finally{$.a2=s}q=null.gik()
return null.lR(q,q.gfG(),a,b)},
cA(a,b,c,d,e){var s,r,q
d.i("@<0>").V(e).i("1(2)").a(b)
e.a(c)
r=$.a2
if(r===a)return b.$1(c)
s=r
$.a2=a
try{r=b.$1(c)
return r}finally{$.a2=s}q=null.gik()
return null.lS(q,q.gfG(),a,b,c)},
k8(a,b,c,d,e,f,g){var s,r,q
e.i("@<0>").V(f).V(g).i("1(2,3)").a(b)
f.a(c)
g.a(d)
r=$.a2
if(r===a)return b.$2(c,d)
s=r
$.a2=a
try{r=b.$2(c,d)
return r}finally{$.a2=s}q=null.gik()
return null.lT(q,q.gfG(),a,b,c,d)},
cv(a,b,c){c.i("0()").a(b)
return b},
cw(a,b,c,d){c.i("@<0>").V(d).i("1(2)").a(b)
return b},
dF(a,b,c,d,e){c.i("@<0>").V(d).V(e).i("1(2,3)").a(b)
return b},
jd(a,b,c){return null},
bY(a,b){A.mp(a,t.O.a(b))
return}}
A.iV.prototype={
$0(){var s=this.a
return s.cB(s,this.b,this.c)},
$S(){return this.c.i("0()")}}
A.kI.prototype={
$0(){A.pM(this.a,this.b)},
$S:0}
A.br.prototype={
gK(a){var s=this,r=new A.ca(s,s.r,A.m(s).i("ca<1>"))
r.c=s.e
return r},
gm(a){return this.a},
gU(a){return this.a===0},
gai(a){return this.a!==0},
ae(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return t.V.a(s[b])!=null}else if(typeof b=="number"&&(b&1073741823)===b){r=this.c
if(r==null)return!1
return t.V.a(r[b])!=null}else return this.j2(b)},
j2(a){var s=this.d
if(s==null)return!1
return this.cr(s[this.cj(a)],a)>=0},
ga0(a){var s=this.e
if(s==null)throw A.b(A.at("No elements"))
return A.m(this).c.a(s.a)},
ga8(a){var s=this.f
if(s==null)throw A.b(A.at("No elements"))
return A.m(this).c.a(s.a)},
n(a,b){var s,r,q=this
A.m(q).c.a(b)
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.eZ(s==null?q.b=A.mc():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.eZ(r==null?q.c=A.mc():r,b)}else return q.iH(b)},
iH(a){var s,r,q,p=this
A.m(p).c.a(a)
s=p.d
if(s==null)s=p.d=A.mc()
r=p.cj(a)
q=s[r]
if(q==null)s[r]=[p.dg(a)]
else{if(p.cr(q,a)>=0)return!1
q.push(p.dg(a))}return!0},
M(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.f_(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.f_(s.c,b)
else return s.jX(b)},
jX(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.cj(a)
r=n[s]
q=o.cr(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.f0(p)
return!0},
p(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.dw()}},
eZ(a,b){A.m(this).c.a(b)
if(t.V.a(a[b])!=null)return!1
a[b]=this.dg(b)
return!0},
f_(a,b){var s
if(a==null)return!1
s=t.V.a(a[b])
if(s==null)return!1
this.f0(s)
delete a[b]
return!0},
dw(){this.r=this.r+1&1073741823},
dg(a){var s,r=this,q=new A.hv(A.m(r).c.a(a))
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.dw()
return q},
f0(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.dw()},
cj(a){return J.a7(a)&1073741823},
cr(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.p(a[r].a,b))return r
return-1},
$ilT:1}
A.b4.prototype={
cj(a){return A.cJ(a)&1073741823},
cr(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;++r){q=a[r].a
if(q==null?b==null:q===b)return r}return-1}}
A.hv.prototype={}
A.ca.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
v(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.b(A.aN(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.i("1?").a(r.a)
s.c=r.b
return!0}},
$iY:1}
A.D.prototype={
gK(a){return new A.bW(a,this.gm(a),A.av(a).i("bW<D.E>"))},
ah(a,b){return this.h(a,b)},
gU(a){return this.gm(a)===0},
gai(a){return!this.gU(a)},
ga0(a){if(this.gm(a)===0)throw A.b(A.ah())
return this.h(a,0)},
ga8(a){if(this.gm(a)===0)throw A.b(A.ah())
return this.h(a,this.gm(a)-1)},
gap(a){if(this.gm(a)===0)throw A.b(A.ah())
if(this.gm(a)>1)throw A.b(A.ee())
return this.h(a,0)},
ae(a,b){var s,r=this.gm(a)
for(s=0;s<r;++s){if(J.p(this.h(a,s),b))return!0
if(r!==this.gm(a))throw A.b(A.aN(a))}return!1},
b6(a,b){var s,r
A.av(a).i("o(D.E)").a(b)
s=this.gm(a)
for(r=0;r<s;++r){if(b.$1(this.h(a,r)))return!0
if(s!==this.gm(a))throw A.b(A.aN(a))}return!1},
aX(a,b){return A.eK(a,b,null,A.av(a).i("D.E"))},
n(a,b){var s
A.av(a).i("D.E").a(b)
s=this.gm(a)
this.sm(a,s+1)
this.j(a,s,b)},
an(a,b){var s,r
A.av(a).i("l<D.E>").a(b)
s=this.gm(a)
for(r=J.be(b);r.v();){this.n(a,r.gD());++s}},
iM(a,b,c){var s,r=this,q=r.gm(a),p=c-b
for(s=c;s<q;++s)r.j(a,s-p,r.h(a,s))
r.sm(a,q-p)},
cI(a,b){return new A.bP(a,A.av(a).i("@<D.E>").V(b).i("bP<1,2>"))},
bt(a,b){var s,r=A.av(a)
r.i("d(D.E,D.E)?").a(b)
s=b==null?A.tF():b
A.h5(a,0,this.gm(a)-1,s,r.i("D.E"))},
d9(a){return this.bt(a,null)},
ad(a,b,c){var s,r=this.gm(a)
if(c==null)c=r
A.aP(b,c,r)
s=A.ac(this.c9(a,b,c),A.av(a).i("D.E"))
return s},
c9(a,b,c){A.aP(b,c,this.gm(a))
return A.eK(a,b,c,A.av(a).i("D.E"))},
ar(a,b,c,d){var s,r,q=A.av(a)
q.i("D.E?").a(d)
s=d==null?q.i("D.E").a(d):d
A.aP(b,c,this.gm(a))
for(r=b;r<c;++r)this.j(a,r,s)},
T(a,b,c,d,e){var s,r,q,p,o
A.av(a).i("l<D.E>").a(d)
A.aP(b,c,this.gm(a))
s=c-b
if(s===0)return
A.aO(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.lG(d,e).ev(0,!1)
r=0}p=J.z(q)
if(r+s>p.gm(q))throw A.b(A.n6())
if(r<b)for(o=s-1;o>=0;--o)this.j(a,b+o,p.h(q,r+o))
else for(o=0;o<s;++o)this.j(a,b+o,p.h(q,r+o))},
A(a,b,c,d){return this.T(a,b,c,d,0)},
bM(a,b){var s=this.h(a,b)
this.iM(a,b,b+1)
return s},
ir(a,b,c){A.av(a).i("l<D.E>").a(c)
this.A(a,b,b+c.length,c)},
E(a){return A.lM(a,"[","]")}}
A.K.prototype={
e_(a,b,c){var s=A.m(this)
return A.nh(this,s.i("K.K"),s.i("K.V"),b,c)},
b_(a,b){var s,r,q,p=A.m(this)
p.i("~(K.K,K.V)").a(b)
for(s=this.gav(),s=s.gK(s),p=p.i("K.V");s.v();){r=s.gD()
q=this.h(0,r)
b.$2(r,q==null?p.a(q):q)}},
an(a,b){A.m(this).i("X<K.K,K.V>").a(b).b_(0,new A.ib(this))},
gbe(){return this.gav().eo(0,new A.ic(this),A.m(this).i("aj<K.K,K.V>"))},
aW(a,b){var s,r,q,p,o,n=this,m=A.m(n)
m.i("o(K.K,K.V)").a(b)
s=A.i([],m.i("r<K.K>"))
for(r=n.gav(),r=r.gK(r),m=m.i("K.V");r.v();){q=r.gD()
p=n.h(0,q)
if(b.$2(q,p==null?m.a(p):p))B.a.n(s,q)}for(m=s.length,o=0;o<s.length;s.length===m||(0,A.a6)(s),++o)n.M(0,s[o])},
ab(a){return this.gav().ae(0,a)},
gm(a){var s=this.gav()
return s.gm(s)},
gU(a){var s=this.gav()
return s.gU(s)},
gai(a){var s=this.gav()
return s.gai(s)},
E(a){return A.lU(this)},
$iX:1}
A.ib.prototype={
$2(a,b){var s=this.a,r=A.m(s)
s.j(0,r.i("K.K").a(a),r.i("K.V").a(b))},
$S(){return A.m(this.a).i("~(K.K,K.V)")}}
A.ic.prototype={
$1(a){var s=this.a,r=A.m(s)
r.i("K.K").a(a)
s=s.h(0,a)
if(s==null)s=r.i("K.V").a(s)
return new A.aj(a,s,r.i("aj<K.K,K.V>"))},
$S(){return A.m(this.a).i("aj<K.K,K.V>(K.K)")}}
A.id.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.G(a)
r.a=(r.a+=s)+": "
s=A.G(b)
r.a+=s},
$S:35}
A.c1.prototype={
gU(a){return this.gm(this)===0},
gai(a){return this.gm(this)!==0},
an(a,b){var s
A.m(this).i("l<1>").a(b)
for(s=b.gK(b);s.v();)this.n(0,s.gD())},
gap(a){var s,r=this
if(r.gm(r)>1)throw A.b(A.ee())
s=r.gK(r)
if(!s.v())throw A.b(A.ah())
return s.gD()},
E(a){return A.lM(this,"{","}")},
aX(a,b){return A.nv(this,b,A.m(this).c)},
ga0(a){var s=this.gK(this)
if(!s.v())throw A.b(A.ah())
return s.gD()},
ga8(a){var s,r=this.gK(this)
if(!r.v())throw A.b(A.ah())
do s=r.gD()
while(r.v())
return s},
ah(a,b){var s,r
A.aO(b,"index")
s=this.gK(this)
for(r=b;s.v();){if(r===0)return s.gD();--r}throw A.b(A.i2(b,b-r,this,"index"))},
$iA:1,
$il:1,
$ic0:1}
A.fk.prototype={}
A.ht.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.jM(b):s}},
gm(a){return this.b==null?this.c.a:this.bA().length},
gU(a){return this.gm(0)===0},
gai(a){return this.gm(0)>0},
gav(){if(this.b==null){var s=this.c
return new A.ai(s,A.m(s).i("ai<1>"))}return new A.hu(this)},
j(a,b,c){var s,r,q=this
A.H(b)
if(q.b==null)q.c.j(0,b,c)
else if(q.ab(b)){s=q.b
s[b]=c
r=q.a
if(r==null?s!=null:r!==s)r[b]=null}else q.hk().j(0,b,c)},
an(a,b){t.P.a(b).b_(0,new A.jW(this))},
ab(a){if(this.b==null)return this.c.ab(a)
if(typeof a!="string")return!1
return Object.prototype.hasOwnProperty.call(this.a,a)},
M(a,b){if(this.b!=null&&!this.ab(b))return null
return this.hk().M(0,b)},
p(a){var s,r=this
if(r.b==null)r.c.p(0)
else{if(r.c!=null)B.a.p(r.bA())
r.a=r.b=null
s=t.z
r.c=A.C(s,s)}},
b_(a,b){var s,r,q,p,o=this
t.lc.a(b)
if(o.b==null)return o.c.b_(0,b)
s=o.bA()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.kw(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.b(A.aN(o))}},
bA(){var s=t.mi.a(this.c)
if(s==null)s=this.c=A.i(Object.keys(this.a),t.s)
return s},
hk(){var s,r,q,p,o,n=this
if(n.b==null)return n.c
s=A.C(t.N,t.z)
r=n.bA()
for(q=0;p=r.length,q<p;++q){o=r[q]
s.j(0,o,n.h(0,o))}if(p===0)B.a.n(r,"")
else B.a.p(r)
n.a=n.b=null
return n.c=s},
jM(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.kw(this.a[a])
return this.b[a]=s}}
A.jW.prototype={
$2(a,b){this.a.j(0,A.H(a),b)},
$S:27}
A.hu.prototype={
gm(a){return this.a.gm(0)},
ah(a,b){var s=this.a
if(s.b==null)s=s.gav().ah(0,b)
else{s=s.bA()
if(!(b>=0&&b<s.length))return A.a(s,b)
s=s[b]}return s},
gK(a){var s=this.a
if(s.b==null){s=s.gav()
s=s.gK(s)}else{s=s.bA()
s=new J.cN(s,s.length,A.a5(s).i("cN<1>"))}return s},
ae(a,b){return this.a.ab(b)}}
A.ko.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:13}
A.kn.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:13}
A.fD.prototype={}
A.fG.prototype={}
A.fP.prototype={
c0(a,b){var s=A.th(a,this.gkQ().a)
return s},
gkQ(){return B.aS}}
A.i5.prototype={}
A.iT.prototype={
kK(a){var s,r,q,p=a.length,o=A.aP(0,null,p)
if(o===0)return new Uint8Array(0)
s=new Uint8Array(o*3)
r=new A.kp(s)
if(r.jj(a,0,o)!==o){q=o-1
if(!(q>=0&&q<p))return A.a(a,q)
r.dW()}return B.o.ad(s,0,r.b)}}
A.kp.prototype={
dW(){var s,r=this,q=r.c,p=r.b,o=r.b=p+1
q.$flags&2&&A.c(q)
s=q.length
if(!(p<s))return A.a(q,p)
q[p]=239
p=r.b=o+1
if(!(o<s))return A.a(q,o)
q[o]=191
r.b=p+1
if(!(p<s))return A.a(q,p)
q[p]=189},
kB(a,b){var s,r,q,p,o,n=this
if((b&64512)===56320){s=65536+((a&1023)<<10)|b&1023
r=n.c
q=n.b
p=n.b=q+1
r.$flags&2&&A.c(r)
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
return!0}else{n.dW()
return!1}},
jj(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(b!==c){s=c-1
if(!(s>=0&&s<a.length))return A.a(a,s)
s=(a.charCodeAt(s)&64512)===55296}else s=!1
if(s)--c
for(s=k.c,r=s.$flags|0,q=s.length,p=a.length,o=b;o<c;++o){if(!(o<p))return A.a(a,o)
n=a.charCodeAt(o)
if(n<=127){m=k.b
if(m>=q)break
k.b=m+1
r&2&&A.c(s)
s[m]=n}else{m=n&64512
if(m===55296){if(k.b+4>q)break
m=o+1
if(!(m<p))return A.a(a,m)
if(k.kB(n,a.charCodeAt(m)))o=m}else if(m===56320){if(k.b+3>q)break
k.dW()}else if(n<=2047){m=k.b
l=m+1
if(l>=q)break
k.b=l
r&2&&A.c(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>6|192
k.b=l+1
s[l]=n&63|128}else{m=k.b
if(m+2>=q)break
l=k.b=m+1
r&2&&A.c(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>12|224
m=k.b=l+1
if(!(l<q))return A.a(s,l)
s[l]=n>>>6&63|128
k.b=m+1
if(!(m<q))return A.a(s,m)
s[m]=n&63|128}}}return o}}
A.hG.prototype={
f6(a,b,c,d){var s,r,q,p,o,n,m,l=this
t.L.a(a)
s=A.aP(b,c,a.length)
if(b===s)return""
if(a instanceof Uint8Array){r=a
q=r
p=0}else{q=A.ru(a,b,s)
s-=b
p=b
b=0}if(s-b>=15){o=l.a
n=A.rt(o,q,b,s)
if(n!=null){if(!o)return n
if(n.indexOf("\ufffd")<0)return n}}n=l.dj(q,b,s,!0)
o=l.b
if((o&1)!==0){m=A.rv(o)
l.b=0
throw A.b(A.u(m,a,p+l.c))}return n},
dj(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.b.S(b+c,2)
r=q.dj(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.dj(a,s,c,d)}return q.kN(a,b,c,d)},
kN(a,b,a0,a1){var s,r,q,p,o,n,m,l,k=this,j="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE",i=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA",h=65533,g=k.b,f=k.c,e=new A.b8(""),d=b+1,c=a.length
if(!(b>=0&&b<c))return A.a(a,b)
s=a[b]
A:for(r=k.a;;){for(;;d=o){if(!(s>=0&&s<256))return A.a(j,s)
q=j.charCodeAt(s)&31
f=g<=32?s&61694>>>q:(s&63|f<<6)>>>0
p=g+q
if(!(p>=0&&p<144))return A.a(i,p)
g=i.charCodeAt(p)
if(g===0){p=A.eA(f)
e.a+=p
if(d===a0)break A
break}else if((g&1)!==0){if(r)switch(g){case 69:case 67:p=A.eA(h)
e.a+=p
break
case 65:p=A.eA(h)
e.a+=p;--d
break
default:p=A.eA(h)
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
p=A.eA(a[l])
e.a+=p}else{p=A.bp(a,d,n)
e.a+=p}if(n===a0)break A
d=o}else d=o}if(a1&&g>32)if(r){c=A.eA(h)
e.a+=c}else{k.b=77
k.c=a0
return""}k.b=g
k.c=f
c=e.a
return c.charCodeAt(0)==0?c:c}}
A.hn.prototype={
E(a){return this.b2()},
$ibT:1}
A.a_.prototype={
gcc(){return A.qk(this)}}
A.dZ.prototype={
E(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.hZ(s)
return"Assertion failed"}}
A.c4.prototype={}
A.bf.prototype={
gdm(){return"Invalid argument"+(!this.a?"(s)":"")},
gdl(){return""},
E(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.G(p),n=s.gdm()+q+o
if(!s.a)return n
return n+s.gdl()+": "+A.hZ(s.gel())},
gel(){return this.b}}
A.eC.prototype={
gel(){return A.ob(this.b)},
gdm(){return"RangeError"},
gdl(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.G(q):""
else if(q==null)s=": Not greater than or equal to "+A.G(r)
else if(q>r)s=": Not in inclusive range "+A.G(r)+".."+A.G(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.G(r)
return s}}
A.fJ.prototype={
gel(){return A.j(this.b)},
gdm(){return"RangeError"},
gdl(){if(A.j(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gm(a){return this.f}}
A.eP.prototype={
E(a){return"Unsupported operation: "+this.a}}
A.hb.prototype={
E(a){return"UnimplementedError: "+this.a}}
A.c3.prototype={
E(a){return"Bad state: "+this.a}}
A.fE.prototype={
E(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.hZ(s)+"."}}
A.fV.prototype={
E(a){return"Out of Memory"},
gcc(){return null},
$ia_:1}
A.eI.prototype={
E(a){return"Stack Overflow"},
gcc(){return null},
$ia_:1}
A.jp.prototype={
E(a){return"Exception: "+this.a}}
A.bC.prototype={
E(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
if(typeof e=="string"){if(f!=null)s=f<0||f>e.length
else s=!1
if(s)f=null
if(f==null){if(e.length>78)e=B.m.bR(e,0,75)+"..."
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
k=""}return g+l+B.m.bR(e,i,j)+k+"\n"+B.m.b1(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.G(f)+")"):g}}
A.l.prototype={
cI(a,b){return A.e_(this,A.m(this).i("l.E"),b)},
eo(a,b,c){var s=A.m(this)
return A.qa(this,s.V(c).i("1(l.E)").a(b),s.i("l.E"),c)},
ae(a,b){var s
for(s=this.gK(this);s.v();)if(J.p(s.gD(),b))return!0
return!1},
b6(a,b){var s
A.m(this).i("o(l.E)").a(b)
for(s=this.gK(this);s.v();)if(b.$1(s.gD()))return!0
return!1},
ev(a,b){var s=A.m(this).i("l.E")
if(b)s=A.ac(this,s)
else{s=A.ac(this,s)
s.$flags=1
s=s}return s},
gm(a){var s,r=this.gK(this)
for(s=0;r.v();)++s
return s},
gU(a){return!this.gK(this).v()},
gai(a){return!this.gU(this)},
aX(a,b){return A.nv(this,b,A.m(this).i("l.E"))},
ga0(a){var s=this.gK(this)
if(!s.v())throw A.b(A.ah())
return s.gD()},
ga8(a){var s,r=this.gK(this)
if(!r.v())throw A.b(A.ah())
do s=r.gD()
while(r.v())
return s},
gap(a){var s,r=this.gK(this)
if(!r.v())throw A.b(A.ah())
s=r.gD()
if(r.v())throw A.b(A.ee())
return s},
ah(a,b){var s,r
A.aO(b,"index")
s=this.gK(this)
for(r=b;s.v();){if(r===0)return s.gD();--r}throw A.b(A.i2(b,b-r,this,"index"))},
E(a){return A.pQ(this,"(",")")}}
A.aj.prototype={
E(a){return"MapEntry("+A.G(this.a)+": "+A.G(this.b)+")"}}
A.ay.prototype={
ga1(a){return A.f.prototype.ga1.call(this,0)},
E(a){return"null"}}
A.f.prototype={$if:1,
C(a,b){return this===b},
ga1(a){return A.ez(this)},
E(a){return"Instance of '"+A.fY(this)+"'"},
gaj(a){return A.l1(this)},
toString(){return this.E(this)}}
A.hD.prototype={
E(a){return""},
$ibo:1}
A.iI.prototype={
gc1(){var s,r=this.b
if(r==null)r=$.m_.$0()
s=r-this.a
if($.mK()===1e6)return s
return s*1000}}
A.b8.prototype={
gm(a){return this.a.length},
E(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.fI.prototype={
h(a,b){var s=!0
if(typeof b!="number")s=typeof b=="string"
if(s)A.n2(b)
return this.a.get(b)},
E(a){return"Expando:"+this.b}}
A.im.prototype={
E(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.lc.prototype={
$1(a){var s=this.a,r=s.$ti
a=r.i("1/?").a(this.b.i("0/?").a(a))
s=s.a
if((s.a&30)!==0)A.k(A.at("Future already completed"))
s.dd(r.i("1/").a(a))
return null},
$S:6}
A.ld.prototype={
$1(a){if(a==null)return this.a.hI(new A.im(a===undefined))
return this.a.hI(a)},
$S:6}
A.fH.prototype={}
A.d4.prototype={
b2(){return"_RamCodec."+this.b}}
A.k6.prototype={
gaT(){return this.a===B.n?0:this.f-this.d+1},
gaS(){return this.a===B.n?0:this.r-this.e+1},
ghC(a){return this.a===B.E?0:this.b.length<<2>>>0}}
A.eB.prototype={
lr(a){var s,r,q,p=this.a.c,o=a.a.c
if(p===o)return!0
s=p.a
if(s!==o.a||p.d!==o.d||p.e!==o.e||p.f!==o.f||p.r!==o.r)return!1
if(s===B.n)return!0
s=p.b
r=s.length
q=o.b
if(r!==q.length)return!1
return A.oR(s,0,q,0,r)}}
A.d5.prototype={}
A.hy.prototype={
gbH(){var s=this,r=s.b,q=r>0&&s.e>0,p=s.f
return q?B.b.a4(p*r,s.e):p},
br(a){var s,r=this.c
if(r!=null){if(a>=0&&a<r.length){if(!(a>=0&&a<r.length))return A.a(r,a)
s=r[a]}else s=null
return s}return this.d.h(0,a)},
eG(a,b){var s,r,q,p,o=this,n=o.c
if(n!=null){if(a>=0&&a<n.length){B.a.j(n,a,b)
if(a<o.z)o.z=a
return}s=A.C(t.S,t.nS)
for(r=n.length,q=0;q<r;++q){p=n[q]
if(p!=null)s.j(0,q,p)}s.j(0,a,b)
o.c=null
o.d=s
return}o.d.j(0,a,b)},
c8(){var s,r,q,p,o=this,n=o.c
if(n!=null){for(s=o.z,r=n.length;s<r;++s){if(!(s>=0))return A.a(n,s)
q=n[s]
if(q!=null){o.z=s
return q}}o.z=r
return null}p=o.d
return p.a===0?null:new A.bi(p,A.m(p).i("bi<2>")).ga0(0)}}
A.hT.prototype={
kV(){var s=this,r=s.ay
if(r<=0)return;--r
s.ay=r
if(r>0)return
for(r=s.fx,r=new A.a9(r,r.r,r.e,A.m(r).i("a9<2>"));r.v();)s.fk(r.d)},
i_(a,b){var s,r,q
if(b<=0)return!1
s=this.y.h(0,a)
if(s!=null&&s.e>=b)return!0
r=this.fx.h(0,a)
if(r!=null)if(!(r.w&&b===1&&r.y>=1))q=r.x&&r.f===b&&r.y>=b
else q=!0
else q=!1
return q},
is(a){var s=a==null||a.length===0?null:a
if(s==this.a)return
this.e3()
this.a=s},
j9(a){var s=this.id,r=s.length
if(r>=a)return s
while(r<a)r*=2
this.ok=0
return this.id=new Uint8Array(r)},
jV(a){var s=this,r=s.id
if(r.length<=524288){s.ok=0
return}if(a<=65536){if(++s.ok>=16){s.id=new Uint8Array(65536)
s.ok=0}}else s.ok=0},
jc(a){var s,r=this.k1,q=r.length
if(q>=a)return r
s=Math.max(16384,q)
while(s<a)s*=2
return this.k1=new Uint32Array(s)},
dk(a){var s,r=this.k3,q=r.length
if(q>=a)return r
s=Math.max(16384,q)
while(s<a)s*=2
return this.k3=new Uint32Array(s)},
eI(){var s=this
s.ok=0
if(s.id.length>65536)s.id=new Uint8Array(65536)
if(s.k1.length>16384)s.k1=new Uint32Array(0)
if(s.k3.length>16384)s.k3=new Uint32Array(0)},
ls(a,b){var s=this.y.h(0,a),r=s==null?null:s.br(b)
if(r==null)return null
if(this.w&&r.d===0&&r.e===0)return null
return new A.eB(r)},
kO(a,b,c,d,e,f,g){var s,r,q=this,p=a.a
q.bV(p)
s=p.c
if(q.di(s,b,c,d,e,f,g)){r=q.w
q.ch=r?p.d:0
q.CW=r?p.e:0
q.cy=s.a===B.n
q.db=s.d
q.dx=s.e
q.dy=s.f
q.fr=s.r
return!0}q.aP(p)
return!1},
di(a,b,c,d,e,f,g){var s,r,q,p,o=a.a
if(o===B.n)return!0
s=a.gaT()
r=a.gaS()
if(o===B.Z){o=e===0&&d===s
q=a.b
p=c+f*d
if(o)B.k.A(b,p,p+q.length,q)
else A.my(q,0,s,b,p+e,d,0,0,s,r)
return!0}o=a.b
return A.qt(o,o.length,b,c,d,e,f,s,r,g)},
j6(a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a1.a
if(a0[0]){s=a.w?A.cV(null,0,0,a5,a2,0,0,0,0):B.X
a0=$.mD()
return new A.cE([$.hN(),B.n,s.a,s.b,0,0,0,0,a0])}r=a0[3]
q=a0[4]
p=a0[1]-r+1
o=a0[2]-q+1
n=p*o
if(a.b<=0){if(a.w){m=A.cV(a4,a3,a5,a5,a2,r,q,p,o)
l=m.a
k=m.b}else{l=0
k=0}j=$.mD()
i=$.hN()
h=a0[3]
g=a0[4]
return new A.cE([i,B.n,l,k,a0[1],a0[2],h,g,j])}f=a.jc(n)
e=A.qv(a4,a3,a5,a5,a2,r,q,p,o,f,n,a.w)
d=e.c
l=e.a
k=e.b
if(d>0&&d<n){c=new Uint32Array(d)
B.k.A(c,0,d,f)
j=$.hN()
i=a0[3]
h=a0[4]
return new A.cE([j,B.cr,l,k,a0[1],a0[2],i,h,c])}b=new Uint32Array(n)
A.my(a4,a3,a5,b,0,p,r,q,p,o)
j=$.hN()
i=a0[3]
h=a0[4]
return new A.cE([j,B.Z,l,k,a0[1],a0[2],i,h,b])},
eC(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m,l,k,j,i=this
i.CW=i.ch=0
i.cy=!1
i.fr=i.dy=i.dx=i.db=0
s=h*e
if(d<0||d>=g||a<0||a+s>b.length)return!1
r=i.y.h(0,c)
q=r==null?null:r.br(d)
if(q!=null){i.bV(q)
p=q.c
o=p.a===B.n
n=o||p.gaT()<h||p.gaS()<e
if(n)A.h2(b,a,s)
m=p.d
l=p.e
if(i.di(p,b,a,h,m,l,n)){if(i.w){k=q.d
if(k===0&&q.e===0){if(o)j=A.cV(null,0,0,h,e,0,0,0,0)
else{p.gaT()
p.gaS()
j=A.cV(b,a,h,h,e,m,l,p.gaT(),p.gaS())}k=q.d=j.a
q.e=j.b}i.ch=k
i.CW=q.e}i.cy=o
i.db=m
i.dx=l
i.dy=p.f
i.fr=p.r
return!0}i.aP(q)}return!1},
eB(a,b,c,d,e,f,g){return this.eC(0,a,b,c,d,e,f,g)},
ic(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j=this,i=g*d,h=i<<2>>>0
if(c<0||c>=f||a.length<h){j.CW=j.ch=0
return!1}s=a.byteOffset
if((s&3)===0)return j.eB(J.mT(B.o.gaR(a),a.byteOffset,i),b,c,d,e,f,g)
r=j.y.h(0,b)
q=r==null?null:r.br(c)
if(q!=null&&q.c.a!==B.E){j.bV(q)
p=q.c
s=p.a
o=s===B.n
n=o||p.gaT()<g||p.gaS()<d
m=!0
if(o)A.h1(a,0,h)
else if(s===B.Z)A.qw(p.b,a,0,g,p.d,p.e,p.gaT(),p.gaS(),n,h)
else{s=p.b
m=A.qu(s,s.length,a,0,g,p.d,p.e,p.gaT(),p.gaS(),n,n,h)}if(m){if(j.w){s=q.d
if(s===0&&q.e===0){l=j.dk(i)
A.pA(a,i,l)
k=o?A.cV(null,0,0,g,d,0,0,0,0):A.cV(l,0,g,g,d,p.d,p.e,p.gaT(),p.gaS())
s=q.d=k.a
q.e=k.b}j.ch=s
j.CW=q.e}j.cy=o
j.db=p.d
j.dx=p.e
j.dy=p.f
j.fr=p.r
return!0}j.aP(q)}l=j.dk(i)
m=j.eB(l,b,c,d,e,f,g)
if(m)A.pB(l,i,a)
return m},
da(a,b,c,d,e,f,g,h,i,a0){var s,r,q,p,o,n,m,l,k,j=this
if(c<0||c>=i||g<0||g+a0*d>h.length)return new A.dJ([0,0,0,0,0])
s=a==null?A.oL(h,a0,d,g):a
r=j.j6(s,d,g,h,a0).a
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
j.jP(m,o,b,q,p,c,r[4],r[5],l,k,i,n)}q=r[1]===B.E?0:r[8].length<<2>>>0
return new A.dJ([q,0,0,r[2],r[3]])},
iw(a,b,c,d,e,f,g,h){return this.da(null,a,b,c,d,e,0,f,g,h)},
kR(a){var s,r=this.fx.M(0,a)
if(r!=null)try{r.c.e2()}catch(s){}return!1},
cG(a,b,c,d,e,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=a1*c
if(b<0||e<0||b>=a0||e>=a0)return new A.dG([!1,0,0,0])
s=g.y.h(0,a)
r=s==null?null:s.br(b)
q=r!=null
p=0
o=0
if(q){g.bV(r)
if(g.w){if(r.d===0&&r.e===0){n=r.c
if(n.a===B.n){m=A.cV(null,0,0,a1,c,0,0,0,0)
r.d=m.a
r.e=m.b}else{l=g.dk(f)
k=n.gaT()<a1||n.gaS()<c
if(k)A.h2(l,0,f)
j=n.d
i=n.e
if(g.di(n,l,0,a1,j,i,k)){n.gaT()
n.gaS()
h=A.cV(l,0,a1,a1,c,j,i,n.gaT(),n.gaS())
r.d=h.a
r.e=h.b}}}p=r.d
o=r.e}g.jN(a,e,r,a0)
j=r.c
g.cy=j.a===B.n
g.db=j.d
g.dx=j.e
g.dy=j.f
g.fr=j.r}if(q){g.ch=p
g.CW=o}return new A.dG([q,0,p,o])},
kZ(a){var s,r,q,p,o=this
o.z.M(0,a)
s=o.y.M(0,a)
if(s==null)return
r=s.c
if(r!=null)r=new A.eS(r,t.o_)
else{r=s.d
r.toString
r=new A.bi(r,A.m(r).i("bi<2>"))}r=r.gK(r)
while(r.v()){q=r.gD()
o.dv(q)
q=q.c
if(--q.w===0){p=o.at
o.at=p-(q.a===B.E?0:q.b.length<<2>>>0)}}},
e3(){var s,r,q,p
for(r=this.fx,q=new A.a9(r,r.r,r.e,A.m(r).i("a9<2>"));q.v();){s=q.d
this.fk(s)
try{s.c.e2()}catch(p){}}r.p(0)},
hF(){var s=this
s.y.p(0)
s.z.p(0)
s.as=s.Q=null
s.at=0
s.eI()},
du(a){var s=a.r=this.as
a.w=null
if(s!=null)s.w=a
else this.Q=a
this.as=a},
dv(a){var s=a.r,r=a.w
if(s!=null)s.w=r
else this.Q=r
if(r!=null)r.r=s
else this.as=s
a.w=a.r=null},
bV(a){var s,r=this,q=++r.ax
a.f=q
s=r.y.h(0,a.a)
if(s!=null){s.x=q;++s.y}if(r.as===a)return
r.dv(a)
r.du(a)},
jN(a,b,c,d){var s,r,q,p=this,o=c.c,n=p.b
if(n<=0||o.ghC(0)>n)return
n=p.y
s=n.h(0,a)
if(s==null){s=A.md(a,d)
n.j(0,a,s)}else if(d>0)s.b=d
r=s.br(b)
if(r!=null){if(r.c===o){p.bV(r)
return}p.aP(r)
s=n.h(0,a)
if(s==null){s=A.md(a,d)
n.j(0,a,s)}}++o.w
q=new A.d5(a,b,o,c.d,c.e,++p.ax)
s.eG(b,q);++s.e
s.x=q.f
p.du(q)
p.dS(s)},
jP(a,b,c,d,e,a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=b===B.E?0:a6.length<<2>>>0,f=h.b
if(f<=0||g>f)return
f=h.y
s=f.h(0,c)
if(s!=null){if(a5>0)s.b=a5
r=s.br(a0)
if(r!=null){h.aP(r)
s=f.h(0,c)}}q=s==null
p=q?null:s.e
if(p==null)p=0
o=q?null:s.f
if(o==null)o=0
n=q?null:s.b
if(n==null)n=a5
q=p+1
m=o+g
l=h.ho(n,q,m)
k=++h.ax
if(n>0)m=B.b.a4(m*n,q)
q=h.z
if(l){q.n(0,c)
h.jf(g)
if(h.at+g>h.b)return}else{q.M(0,c)
if(!h.fA(g,m,c))return}s=f.h(0,c)
if(s==null){s=A.md(c,a5)
f.j(0,c,s)}if(a5>0)s.b=a5
j=new A.k6(b,a6,a,a3,a4,a1,a2)
j.w=1
i=new A.d5(c,a0,j,d,e,k)
s.x=k
s.eG(a0,i);++s.e
s.f+=g
h.at+=g
h.du(i)
h.dS(s)},
ho(a,b,c){var s,r
if(a>0&&b>=1&&b<a){s=B.b.a4(c*a,b)
r=this.b
return s>(b===1?B.b.S(r*5,4):r)}return!1},
dS(a){var s=this.z,r=a.a
if(this.ho(a.b,a.e,a.f))s.n(0,r)
else s.M(0,r)},
jf(a){var s,r,q,p,o,n=this,m=n.z,l=A.m(m),k=l.i("ca<1>"),j=n.y
l=l.c
for(;;){if(!(n.at+a>n.b&&m.a!==0))break
A:{r=new A.ca(m,m.r,k)
r.c=m.e
for(;;){if(!r.v()){s=null
break}q=r.d
p=j.h(0,q==null?l.a(q):q)
if(p!=null&&p.e>0){s=p
break}}if(s==null){m.p(0)
break}o=s.c8()
if(o==null){m.M(0,s.a)
break A}n.aP(o)}}},
fA(a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=null
for(s=a6.y,r=A.m(s).i("a9<2>"),q=a6.z,p=A.m(q),o=p.i("ca<1>"),p=p.c,n=a9>0,m=a9*10;a6.at+a8>a6.b;){l=!1
if(q.a!==0){for(k=new A.ca(q,q.r,o),k.c=q.e,j=a7;k.v();){i=k.d
if(i==null)i=p.a(i)
h=s.h(0,i)
if(h==null||h.e===0)continue
if(i!==b0){j=h
break}if(j==null)j=h}if(j!=null){g=j.c8()
l=g!=null
if(l)a6.aP(g)
else q.M(0,j.a)}}if(l)continue
f=Math.max(16,s.a*12)
for(k=new A.a9(s,s.r,s.e,r),e=a7,d=e;k.v();){c=k.d
i=c.e
if(i<=0||c.a===b0)continue
b=a6.ax
a=c.x
if(b-a>f){if(d==null||a<d.x)d=c
continue}b=c.b
if(!(b>0&&i>=b)){i=!0
if(e!=null)if(c.gbH()<=e.gbH())if(c.gbH()===e.gbH()){i=c.a
b=e.a
if(i===b)i=0
else i=i<b?-1:1
i=i>0}else i=!1
if(i)e=c}}if(d!=null){g=d.c8()
if(g!=null){a6.aP(g)
continue}}if(e!=null){a0=!1
if(b0!=null)if(n){if(a9<=e.gbH())if(a9===e.gbH()){k=e.a
if(b0===k)k=0
else k=b0<k?-1:1
k=k>0}else k=a0
else k=!0
a0=k}if(a0)return!1
g=e.c8()
if(g!=null){a6.aP(g)
continue}}for(k=new A.a9(s,s.r,s.e,r),a1=a7,a2=!1,a3=!0;k.v();){a4=k.d
i=a4.e
if(i<=0||a4.a===b0)continue
b=a4.b
if(b>0&&i>=b&&a6.ax-a4.x<=f){if(a1==null||a4.f>a1.f)a1=a4}else a3=!1
a2=!0}if(b0!=null&&a2&&a3&&a1!=null){if(n&&m<a1.f*9){g=a1.c8()
if(g!=null){a6.aP(g)
continue}}return!1}a5=a6.Q
if(a5==null)break
a6.aP(a5)}return a6.at+a8<=a6.b},
jA(a){return this.fA(a,0,null)},
aP(a){var s,r,q,p,o,n,m,l=this
l.dv(a)
s=l.y
r=a.a
q=s.h(0,r)
p=q!=null
if(p){o=a.b
n=q.c
if(n!=null){if(o>=0&&o<n.length)B.a.j(n,o,null)}else q.d.M(0,o);--q.e}o=a.c
if(--o.w===0){m=o.ghC(0)
l.at-=m
if(p){o=q.f
q.f=o>m?o-m:0}}if(p)if(q.e<=0){s.M(0,r)
l.z.M(0,r)}else l.dS(q)},
fk(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=a.ax
if(c<0&&!a.ch){a.CW=!1
return}try{if(c>=0){s=c
r=a.ay
q=r-s+1
if(q===1){p=A.hV(d.go,0,null)
c=a.Q
g=s
if(!(g>=0&&g<c.length))return A.a(c,g)
B.ah.eH(p,0,c[g],B.a_)}else{o=q*16
n=d.j9(o)
m=A.hV(n,0,o)
for(l=0,c=a.Q,g=c.length;l<q;++l){k=s+l
j=l*16
f=k
if(!(f>=0&&f<g))return A.a(c,f)
B.ah.eH(m,j,c[f],B.a_)}a.c.lM(36+s*16,n,0,o)
d.jV(o)}}if(a.ch){c=a.w?2:0
i=c|(a.x?1:0)
c=d.fy
h=A.hV(c,0,null)
g=h
g.$flags&2&&A.c(g,11)
g.setUint32(0,i,!0)
g=h
f=a.y
g.$flags&2&&A.c(g,11)
g.setUint32(4,f,!0)
a.c.lM(20,c,0,8)}}catch(e){++d.p1}finally{a.ay=a.ax=-1
a.CW=a.ch=!1}},
sln(a){this.d=A.j(a)},
skJ(a){this.w=A.aC(a)}}
A.ia.prototype={}
A.iC.prototype={
$0(){var s,r=this.a.a+1,q=this.b,p=this.c,o=p.length
for(;;){if(r<q){if(!(r>=0&&r<o))return A.a(p,r)
s=p[r]===0}else s=!1
if(!s)break;++r}return r},
$S:1}
A.iD.prototype={
$0(){var s,r=this,q=r.a.a+3,p=r.b,o=r.c,n=o.length,m=r.d
for(;;){if(q<p){if(!(q>=0&&q<n))return A.a(o,q)
s=o[q]===m}else s=!1
if(!s)break;++q}return q},
$S:1}
A.kA.prototype={
$2(a,b){return this.a.t(a,b)},
$S:14}
A.kz.prototype={
$8(a,b,c,d,e,f,g,h){this.a.X(g,h,a,b,c,d,e,f,this.b)},
$S:15}
A.dr.prototype={
k6(a,b){var s,r=this,q=a.b
if(q.gbo()||r.x.b.gbo()){s=r.c
if(!(s instanceof A.hx))throw A.b(A.at("Compile with FastLottieOptions(indexProperties: true) before binding properties"))
return A.fT(s.hw(a,b),r.w,r.a,b,s,r.d)}q=A.oe(b,q)
return A.fT(new A.d0(a,q,null,new A.Z(t.g)).bQ(r.e),r.w,r.a,b,r.c,r.d)},
gbT(){return this.e}}
A.fZ.prototype={
j1(a){return},
f7(a){if(this.k1!=null)B.a.n(this.go,a)
else a.a.a_()},
f8(){var s,r=this.go
if(r.length===0)return
for(s=0;s<r.length;++s)r[s].a.a_()
B.a.p(r)},
bE(){var s=this
s.ay=0/0
s.ax=s.at=null
s.cy=s.cx=s.CW=0},
aE(){if(!this.r)return
return},
jk(){if(!this.r)return
this.r=!1
this.y=null
return},
hf(a,b,c,d,e,f,g,h,i,j,k,l,m){return!1},
kl(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){return!1},
km(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){return!1},
ko(a,b,c,d,e,f,g){return!1},
kp(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q){return!1},
kn(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0){return!1},
h2(a,b,c,d,e,f,g,h,i,j,k){var s=this,r=s.db,q=r.M(0,a)
if(q==null)return null
if(q.b===b&&q.c===c&&q.d===d&&q.e===e&&q.f===f&&q.r===g&&q.w===h&&q.x===i&&q.y===j&&q.z===k){r.j(0,a,q)
return q.Q}s.id=s.id-q.as
s.f7(q.Q)
return null},
dG(a,b,c,d,e,f,g,h,i,j,k,a0){var s,r,q,p,o,n,m=this,l=96+a0.b*8
if(l>131072)return
s=m.db
r=s.$ti.i("ai<1>")
q=m.go
for(;;){if(!(m.id+l>1048576||s.a>=256))break
p=new A.ai(s,r).gK(0)
if(!p.v())A.k(A.ah())
o=s.M(0,p.gD())
m.id=m.id-o.as
n=o.Q
if(m.k1!=null)B.a.n(q,n)
else n.a.a_()}r=m.k1
r.toString
s.j(0,a,new A.cX(r,b,c,d,e,f,g,h,i,j,k,a0.kL(),l))
m.id+=l},
kh(a,b){var s,r=this,q=r.k2,p=q.h(0,a)
if(p!=null){if(p.b===b)return p.e?null:p
if(p.c==null){p.b=b
p.e=!1}}else if(q.a<256&&r.k3+256<=524288){s=r.k1
s.toString
q.j(0,a,new A.d7(s,b))
r.k3+=256}return null},
jh(a,b,c,d){var s,r,q,p=this,o=a.e=!0,n=p.gcD()
n.p(0)
s=p.gdN()
r=b.f
if(s.hR(c,d,r>>>2&3,r>>>4&3,b.r,a.b,n)?n.f<2:o)return null
q=n.f*8+n.r*9
o=p.k3+q
if(o>524288)return null
p.k3=o
a.e=!1
a.d+=q
return a.c=n.e1()},
dM(a,b){var s,r,q,p=this.cS,o=p.h(0,a)
if(o!=null)return o.b
s=this.gfj()
s.p(0)
A.d9(a,b,0.01,s)
if(p.a>=512)return s
r=s.e1()
q=this.k1
q.toString
p.j(0,a,new A.au(q,r,t.lP))
return r},
kg(a,b,c,d){var s,r,q,p=this,o=p.cS,n=o.h(0,a)
if(n!=null)return n.b
s=A.dv(p.x1,d)
A.o8(a,b,0.01,s,p,c,d)
if(o.a>=512)return s
r=s.e1()
q=p.k1
q.toString
o.j(0,a,new A.au(q,r,t.lP))
return r},
jo(a){var s=this.cT,r=s.M(0,a)
if(r==null)return null
s.j(0,a,r)
return r.b},
gbb(){var s=this.k4
if(s==null){s=new A.cU(2048)
s.bS(2048)
s=this.k4=new A.b1(s)}return s},
gdf(){var s=this.ok
if(s==null){s=new A.cU(2048)
s.bS(2048)
s=this.ok=new A.b1(s)}return s},
gbD(){var s=this.p1
if(s==null){s=new A.cU(2048)
s.bS(2048)
s=this.p1=new A.b1(s)}return s},
gcu(){var s=this.p2
return s==null?this.p2=A.bE(32,512):s},
ghn(){var s=this.p3
return s==null?this.p3=A.bE(32,512):s},
gaQ(){var s=this.p4
return s==null?this.p4=A.bE(32,512):s},
gcD(){var s=this.R8
return s==null?this.R8=A.bE(32,512):s},
gfj(){var s=this.RG
return s==null?this.RG=A.bE(32,512):s},
gcl(){var s=this.cN
if(s==null)s=this.cN=new A.bU(new Float64Array(256))
return s},
gdN(){var s,r,q=this.cO
if(q==null){q=new Float64Array(256)
s=new Float64Array(256)
r=new Float64Array(256)
q=this.cO=new A.iL(this.a.d,new A.bU(q),new A.bU(s),new A.bU(r),new A.bU(new Float64Array(256)))}return q},
jm(a,b,c,d){var s=this,r=s.bI,q=!1
if(a<r.length)if(r[a]===b){r=s.e7
if(!(a<r.length))return A.a(r,a)
if(r[a]===c){r=s.e8
if(!(a<r.length))return A.a(r,a)
r=r[a]===d}else r=q}else r=q
else r=q
if(r){r=s.cM
if(!(a<r.length))return A.a(r,a)
return r[a]}return null},
jO(a,b,c,d){var s,r,q
for(s=this.bI,r=this.e7,q=this.e8;s.length<=a;){B.a.n(s,null)
B.a.n(r,0/0)
B.a.n(q,0/0)}B.a.j(s,a,b)
B.a.j(r,a,c)
B.a.j(q,a,d)},
iG(a,b){var s,r,q,p=this.cM
if(p.length<=a)B.a.sm(p,a+1)
if(!(a<p.length))return A.a(p,a)
s=p[a]
if(s==null){r=Math.max(16,b)
s=new Float64Array(r)
B.a.j(p,a,s)}q=s.length
if(q<b){while(q<b)q*=2
s=new Float64Array(q)
B.a.j(p,a,s)}return s},
fo(a){var s
for(s=this.y2;s.length<=a;)B.a.n(s,new Float64Array(6))
return s[a]},
jn(a,b){var s,r,q,p
if(this.c3===0)return null
s=this.cU.h(0,A.np(a,b))
if(s==null)return null
for(r=J.z(s),q=0;q<r.gm(s);++q){p=r.h(s,q)
if(p.ll(a,b))return p.d}return null},
fX(){var s,r,q,p,o
for(s=this.cU,r=new A.a9(s,s.r,s.e,A.m(s).i("a9<2>"));r.v();){q=r.d
for(p=J.z(q),o=0;o<p.gm(q);++o)p.h(q,o).d.a_()}s.p(0)
this.c3=0},
jW(){var s,r
for(s=this.ec,r=new A.a9(s,s.r,s.e,s.$ti.i("a9<2>"));r.v();)r.d.b.a_()
s.p(0)
this.fX()},
dD(a){var s,r,q,p,o=this.cZ++
for(s=this.hV;r=s.length,r<=o;){r=new Float64Array(0)
B.a.n(s,new A.hw(r,new Int32Array(0)))}if(!(o>=0))return A.a(s,o)
q=s[o]
if(++q.c>2147483647){o=q.b
B.f.ar(o,0,o.length,0)
q.c=1}if(q.b.length<a){p=Math.max(16,a)
q.a=new Float64Array(p*6)
q.b=new Int32Array(p)}return q},
er(a){var s,r=this,q={},p=a.gbT()
if(r.at===p)r.bE()
s=r.bI
B.a.ar(s,0,s.length,null)
r.db.aW(0,new A.iv(r,p))
r.dx.aW(0,new A.iw(r,p))
if(r.dy<r.fx&&r.fr<4096)r.fy=!1
r.k2.aW(0,new A.ix(r,p))
r.cS.aW(0,new A.iy(p))
r.cT.aW(0,new A.iz(p))
q.a=!1
r.ec.aW(0,new A.iA(q,p))
if(q.a)r.bE()
r.cU.aW(0,new A.iB(r,p))},
ib(){var s,r,q,p,o,n=this
n.bE()
s=n.bI
B.a.ar(s,0,s.length,null)
n.f8()
for(s=n.db,r=new A.a9(s,s.r,s.e,s.$ti.i("a9<2>"));r.v();)r.d.Q.a.a_()
s.p(0)
n.id=0
for(s=n.dx,r=new A.a9(s,s.r,s.e,A.m(s).i("a9<2>"));r.v();){q=r.d
for(p=J.z(q),o=0;o<p.gm(q);++o)p.h(q,o).at.a.a_()}s.p(0)
n.fr=n.dy=0
n.fy=!1
n.k2.p(0)
n.k3=0
n.cS.p(0)
n.cT.p(0)
n.jW()},
iF(a){var s=this.ed
if(s!=null&&s.length>=a)return s
return this.ed=new Uint32Array(a)},
iL(){var s,r
for(s=this.l3,r=new A.a9(s,s.r,s.e,A.m(s).i("a9<2>"));r.v();)r.d.a_()
s.p(0)
this.l4=0},
fY(){var s=this,r=s.k4
if(r!=null)r.a.a_()
r=s.ok
if(r!=null)r.a.a_()
r=s.p1
if(r!=null)r.a.a_()
r=s.hW
if(r!=null)r.a.a_()
s.k4=s.ok=s.p1=s.hW=null
A.m1(s.e9)
A.m1(s.ea)
A.m1(s.bJ)
s.ed=s.cN=s.R8=s.RG=s.p2=s.p3=s.p4=s.cP=s.cQ=null
B.a.p(s.rx)
B.a.p(s.ry)
B.a.p(s.to)
B.a.p(s.x1)
B.a.p(s.x2)
s.xr=null
B.a.p(s.y1)
B.a.p(s.cM)
B.a.p(s.bI)
B.a.p(s.e7)
B.a.p(s.e8)
B.a.p(s.y2)
B.a.p(s.hS)
B.a.p(s.hU)
B.a.p(s.hV)
s.cO=null},
eA(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=null
d.c2=0
if(a){d.bE()
d.cR=0
d.a.z=!1}s=d.a
r=s.at
if(r!=null)q=a||r.e>65536||r.c>8192||r.d>512
else q=!1
if(q){p=a?0:65536
if(a||r.e>p){$.t.fl_dense_trim(r.a,p)
r.e=0}o=a?0:8192
if(r.c>o){$.t.free(r.r)
$.t.free(r.w)
r.w=r.r=r.c=0}n=a?0:512
if(r.d>n){$.t.free(r.x)
$.t.free(r.y)
r.y=r.x=r.d=0}m=a?0:2048
if(r.Q>m){$.t.free(r.z)
r.Q=r.z=0}}if(a)s.ch=s.ay=null
else{q=s.ay
if(q!=null){q.r=0
q.p3=!1
q.k1=-1
q.id=0
l=q.a
k=Math.max(l,2048)
if(q.b.length>k){j=new Int32Array(l)
B.f.ar(j,0,l,-1)
q.b=j
q.at=!1
q.ax=0
q.ay=-1}else q.eW()
if(q.c.length>32768){q.c=new Int32Array(8192)
q.d=new Int32Array(8192)
q.e=new Int32Array(8192)
q.f=new Int32Array(8192)}if(q.w.length>131072){q.w=new Int32Array(0)
q.x=null
q.Q=0
q.as=!1}}s=s.ch
if(s!=null)s.a2()}if(a){d.hT=null
d.fZ()
d.fY()
return}for(s=d.eb,q=t.a,i=0;l=s.length,i<l;++i){h=s[i]
if(h!=null)if(i<4){if(h.e)l=$.hP()
else{l=h.c
if(l!=null){j=q.a(A.J($.t.memory).buffer)
g=h.b
l=new Uint32Array(j,l,g)}else{l=h.d
l.toString}}l=l.length>262144}else l=!0
else l=!1
if(l){h.a_()
B.a.j(s,i,c)}}if(l>4)B.a.sm(s,4)
A.eD(d.rx)
A.eD(d.ry)
A.eD(d.to)
A.eD(d.x1)
A.eD(d.x2)
A.eD(d.y1)
s=d.xr
if(s!=null)s.a2()
s=d.cM
if(s.length>2)B.a.sm(s,2)
q=d.bI
B.a.ar(q,0,q.length,c)
for(i=0;i<s.length;++i){q=s[i]
q=q==null?c:q.length
if((q==null?0:q)>4096)B.a.j(s,i,c)}s=d.cO
if(s!=null){s.b.a2()
s.c.a2()
s.d.a2()
s.e.a2()
s=s.f
if(s!=null)s.a2()}s=d.p2
if(s!=null)s.a2()
s=d.p3
if(s!=null)s.a2()
s=d.p4
if(s!=null)s.a2()
s=d.R8
if(s!=null)s.a2()
s=d.RG
if(s!=null)s.a2()
for(s=d.bJ,q=s.length,f=0;f<s.length;s.length===q||(0,A.a6)(s),++f){e=s[f]
if(e!=null)e.a2()}s=d.k4
if(s!=null)s.a2()
s=d.ok
if(s!=null)s.a2()
s=d.p1
if(s!=null)s.a2()
s=d.cP
if(s!=null)s.a2()
s=d.cQ
if(s!=null)s.a2()
for(s=d.e9,q=s.length,f=0;f<s.length;s.length===q||(0,A.a6)(s),++f){e=s[f]
if(e!=null)e.a2()}for(s=d.ea,q=s.length,f=0;f<s.length;s.length===q||(0,A.a6)(s),++f){e=s[f]
if(e!=null)e.a2()}s=d.cN
if(s!=null)s.a2()},
lK(){return this.eA(!1)},
fZ(){var s,r,q,p
for(s=this.eb,r=s.length,q=0;q<s.length;s.length===r||(0,A.a6)(s),++q){p=s[q]
if(p!=null)p.a_()}B.a.p(s)},
aY(a,b){var s,r,q
if(b>this.c2)this.c2=b
s=this.eb
if(s.length<=a)B.a.sm(s,a+1)
if(!(a<s.length))return A.a(s,a)
r=s[a]
if(r==null){q=A.ik(b)
B.a.j(s,a,q)
return q}if(r.gu().length<b)r.aV(b,0)
return r},
ha(a){var s
for(s=this.hU;s.length<=a;)B.a.n(s,new Float64Array(6))
return s[a]}}
A.iv.prototype={
$2(a,b){var s
A.cg(a)
t.iQ.a(b)
if(b.a!==this.b)return!1
s=this.a
s.id=s.id-b.as
s.f7(b.Q)
return!0},
$S:63}
A.iw.prototype={
$2(a,b){var s,r,q,p,o,n,m
A.j(a)
t.fd.a(b)
for(s=J.z(b),r=s.gm(b)-1,q=this.b,p=this.a,o=p.go;r>=0;--r){n=s.h(b,r)
if(n.a===q){p.dy=p.dy-n.ax;--p.fr
m=n.at
if(p.k1!=null)B.a.n(o,m)
else m.a.a_()
s.bM(b,r)}}return s.gU(b)},
$S:66}
A.ix.prototype={
$2(a,b){var s
t.r.a(a)
t.be.a(b)
if(b.a!==this.b)return!1
s=this.a
s.k3=s.k3-b.d
return!0},
$S:70}
A.iy.prototype={
$2(a,b){A.cg(a)
return t.lP.a(b).a===this.a},
$S:73}
A.iz.prototype={
$2(a,b){A.cg(a)
return t.hN.a(b).a===this.a},
$S:80}
A.iA.prototype={
$2(a,b){t.iB.a(a)
t.oU.a(b)
if(b.a!==this.b)return!1
this.a.a=!0
b.b.a_()
return!0},
$S:85}
A.iB.prototype={
$2(a,b){var s,r,q,p
A.j(a)
t.pi.a(b)
for(s=J.z(b),r=s.gm(b)-1,q=this.b,p=this.a;r>=0;--r)if(s.h(b,r).a===q){s.h(b,r).d.a_()
s.bM(b,r);--p.c3}return s.gU(b)},
$S:92}
A.hw.prototype={}
A.d7.prototype={}
A.au.prototype={}
A.cX.prototype={}
A.cZ.prototype={
ll(a,b){var s,r,q,p,o
if(this.b!==a||this.c.length!==b.length)return!1
for(s=this.c,r=s.length,q=b.length,p=0;p<r;++p){o=s[p]
if(!(p<q))return A.a(b,p)
if(o!==b[p])return!1}return!0}}
A.kG.prototype={
$2(a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=a0.a
a1.p(0)
s=a0.b
s.p(0)
r=a0.c
A.d9(a2.a,r,a0.d,a1)
q=a0.e
p=a0.f
o=a0.r
n=a0.w
m=a0.x
l=a0.y
s.aK(a1,q,p,o,n,m,l)
k=a0.z
j=k.a
i=a0.Q
h=a0.as
g=a0.at
f=a0.ax
j.bp(s,!1,a3,i,h,g,f)
e=a2.e
if(e==null)d=null
else{r=e.k(r)
if(0>=r.length)return A.a(r,0)
r=r[0]
d=r}if(d==null)d=0
if(d!==0)r=a3.b===0&&d<0
else r=!0
if(r)return
c=k.gcD()
c.p(0)
A.rL(a1,d,a0.ay,c,k.gdN())
s.p(0)
s.aK(c,q,p,o,n,m,l)
a1=k.bJ
b=A.bF(a1,3)
a=A.bF(a1,4)
j.bp(s,!1,b,i,h,g,f)
a3.bw(a)
A.eE(a,b,a3,d>0?2:3)},
$S:93}
A.kF.prototype={
$2(a,b){var s,r=this,q=r.Q,p=r.a,o=r.b,n=r.c,m=r.d,l=r.e,k=r.f,j=r.r,i=r.w,h=r.x,g=r.y,f=r.z
if(A.da(a))A.dP(a,p,o,n,m,l,k,j,i,h,g,f,!1,b,q,r.as+1)
else{s=q.gaQ()
s.p(0)
A.bJ(a,p,o,n,m,l,k,j,0.0625,s,q,0,0)
q.a.bp(s,!1,b,i,h,g,f)}},
$S:28}
A.hj.prototype={
lC(a,b){var s
t.f9.a(a)
if(a==null)return b
s=a.h(0,this.a)
if(s==null)s=this.b
if(s==null){s=this.c
s.toString
s=A.k(s)}return s}}
A.j3.prototype={
iC(a,b){var s,r,q,p,o=A.eY(b,B.w)
for(s=a.gbe(),s=s.gK(s),r=this.a;s.v();){q=s.gD()
p=q.a
r.j(0,p,o.bZ(q.b,new A.e(new A.e(new A.e(B.l,"slots"),p),"p"),3,B.q,!0))}o.fg()}}
A.e.prototype={
bc(a){var s,r,q=this.a
if(q==null){a.a+="$"
return}q.bc(a)
s=this.b
if(A.n(s))a.a+="["+A.G(s)+"]"
else{r="."+A.G(s)
a.a+=r}},
E(a){var s,r=new A.b8("")
this.bc(r)
s=r.a
return s.charCodeAt(0)==0?s:s}}
A.c9.prototype={
b2(){return"_LayerEffect."+this.b}}
A.hm.prototype={
ct(a){var s=this.c,r=a===0?0:a
s.$flags&2&&A.c(s,13)
s.setFloat64(0,r,!0)
return(s.getUint32(0,!0)*2654435761^s.getUint32(4,!0))>>>0},
fa(a){var s,r,q=this.a,p=q.a,o=p.length
if(a<=o)return
s=o<64?64:o*2
while(s<a)s*=2
r=new Float64Array(s)
B.h.A(r,0,this.d,p)
q.a=r},
i3(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=(((((l.ct(a)*16777619^l.ct(b))>>>0)*16777619^l.ct(c))>>>0)*16777619^l.ct(d))&1073741823,j=l.a,i=j.a,h=l.b,g=h.h(0,k),f=A.n(g)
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
l.fa(s)
m=j.a
m.$flags&2&&A.c(m)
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
if(g==null)h.j(0,k,o)
else if(f)h.j(0,k,A.i([g,o],t.X))
else B.a.n(t.L.a(g),o)
return o},
hs(a,b){var s=this,r=s.d,q=r+b
s.fa(q)
B.h.A(s.a.a,r,q,a)
s.d=q
return r}}
A.jX.prototype={
i8(a){var s=new A.cR($.mG(),a,$.mH(),$.lz(),this.a.e),r=this.b
B.a.n(r==null?this.b=A.i([],t.jc):r,s)
return s},
hu(a,b){var s,r,q,p,o,n,m,l=this.r
for(s=this.c,r=l,q=b,p=0;q>0;){o=B.b.S(r,256)
n=r-o*256
if(o===s.length)B.a.n(s,new Float64Array(256))
m=Math.min(q,256-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.h.T(s[o],n,n+m,a,p)
r=this.r+=m
p+=m
q-=m}return l},
hv(a,b,c){var s,r,q,p,o,n,m,l,k,j=this
if(c){s=j.w
r=((s+3&4294967292)>>>0)-s
if(r>0){j.w=s+r
for(s=j.d;B.b.S(j.w+1024-1,1024)>s.length;)B.a.n(s,new Float32Array(1024))}}q=j.w
for(s=j.d,p=q,o=b,n=0;o>0;){m=B.b.S(p,1024)
l=p-m*1024
if(m===s.length)B.a.n(s,new Float32Array(1024))
k=Math.min(o,1024-l)
if(!(m>=0&&m<s.length))return A.a(s,m)
B.e.T(s[m],l,l+k,a,n)
p=j.w+=k
n+=k
o-=k}return q},
hr(a,b){var s,r,q,p,o,n,m,l=this.x
for(s=this.e,r=l,q=b,p=0;q>0;){o=B.b.S(r,512)
n=r-o*512
if(o===s.length)B.a.n(s,new Int32Array(512))
m=Math.min(q,512-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.f.T(s[o],n,n+m,a,p)
r=this.x+=m
p+=m
q-=m}return l},
ht(a,b){var s,r,q,p,o,n,m,l=this.y
for(s=this.f,r=l,q=b,p=0;q>0;){o=B.b.S(r,1024)
n=r-o*1024
if(o===s.length)B.a.n(s,new Float32Array(1024))
m=Math.min(q,1024-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.e.T(s[o],n,n+m,a,p)
r=this.y+=m
p+=m
q-=m}return l},
l5(a){var s,r,q,p,o,n,m,l,k,j=this,i=j.a
i.e=a
s=j.r
if(s>0){r=new Float64Array(s)
s=j.c
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.r))break
n=q+Math.min(256,j.r-q)
if(!(p<o))return A.a(s,p)
B.h.A(r,q,n,s[p]);++p
q=n}i.a=r}B.a.p(j.c)
s=j.w
if(s>0){r=new Float32Array(s)
s=j.d
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.w))break
n=q+Math.min(1024,j.w-q)
if(!(p<o))return A.a(s,p)
B.e.A(r,q,n,s[p]);++p
q=n}i.b=r}B.a.p(j.d)
i.f=null
s=j.x
if(s>0){r=new Int32Array(s)
s=j.e
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.x))break
n=q+Math.min(512,j.x-q)
if(!(p<o))return A.a(s,p)
B.f.A(r,q,n,s[p]);++p
q=n}i.c=r}B.a.p(j.e)
s=j.y
if(s>0){r=new Float32Array(s)
s=j.f
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.y))break
n=q+Math.min(1024,j.y-q)
if(!(p<o))return A.a(s,p)
B.e.A(r,q,n,s[p]);++p
q=n}i.d=r}B.a.p(j.f)
m=j.b
if(m!=null)for(s=m.length,l=0;l<s;++l){k=m[l]
k.a=i.a
k.c=i.c
k.d=i.d
k.e=a}}}
A.hz.prototype={
gdQ(){var s,r=this,q=r.c
if(q===$){s=J.mS(B.e.gaR(r.b))
r.c!==$&&A.aW()
r.c=s
q=s}return q},
aI(a){var s,r,q=this,p=q.b
p.$flags&2&&A.c(p)
p[0]=a
s=q.c
if(s===$){r=J.mS(B.e.gaR(p))
q.c!==$&&A.aW()
q.c=r
s=r}if(0>=s.length)return A.a(s,0)
return s[0]},
bK(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(!b){if(a===0)return $.W()
if(a===1)return $.dg()
if(a===100)return $.aX()}s=h.aI(a)
r=((b?16:1)*16777619^s)&1073741823
q=h.a.h(0,r)
if(q instanceof A.E){p=q.a
p.toString
o=!1
if((q.c&2)!==0===b){n=p.length
if(n===1){if(0>=n)return A.a(p,0)
p=h.aI(p[0])===s}else p=o}else p=o
if(p)return q}else if(t.x.b(q))for(p=h.b,o=p.$flags|0,m=0;m<q.length;++m){l=q[m]
n=l.a
n.toString
k=!1
if((l.c&2)!==0===b){j=n.length
if(j===1){if(0>=j)return A.a(n,0)
n=n[0]
o&2&&A.c(p)
p[0]=n
n=h.gdQ()
if(0>=n.length)return A.a(n,0)
n=n[0]===s}else n=k}else n=k
if(n)return l}p=new Float32Array(1)
p[0]=a
i=new A.E(p,null,b?2:0)
h.dE(r,q,i)
return i},
ek(a){return this.bK(a,!1)},
d0(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
if(!c){if(a===0&&b===0)return $.bd()
if(a===100&&b===100)return $.cL()}s=e.aI(a)
r=e.aI(b)
q=((((c?32:2)*16777619^s)>>>0)*16777619^r)&1073741823
p=e.a.h(0,q)
if(p instanceof A.E){o=p.a
o.toString
n=!1
if((p.c&2)!==0===c){m=o.length
if(m===2){if(0>=m)return A.a(o,0)
if(e.aI(o[0])===s){if(1>=m)return A.a(o,1)
o=e.aI(o[1])===r}else o=n}else o=n}else o=n
if(o)return p}else if(t.x.b(p))for(o=e.b,n=o.$flags|0,l=0;l<p.length;++l){k=p[l]
m=k.a
m.toString
j=!1
if((k.c&2)!==0===c){i=m.length
if(i===2){if(0>=i)return A.a(m,0)
h=m[0]
n&2&&A.c(o)
o[0]=h
h=e.gdQ()
if(0>=h.length)return A.a(h,0)
if(h[0]===s){if(1>=i)return A.a(m,1)
o[0]=m[1]
m=h[0]===r}else m=j}else m=j}else m=j
if(m)return k}g=new Float32Array(2)
g[0]=a
g[1]=b
f=new A.E(g,null,c?2:0)
e.dE(q,p,f)
return f},
d_(a,b){return this.d0(a,b,!1)},
d1(a,b,c,a0){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.aI(a),g=i.aI(b),f=i.aI(c),e=((((((a0?48:3)*16777619^h)>>>0)*16777619^g)>>>0)*16777619^f)&1073741823,d=i.a.h(0,e)
if(d instanceof A.E){s=d.a
s.toString
r=!1
if((d.c&2)!==0===a0){q=s.length
if(q===3){if(0>=q)return A.a(s,0)
if(i.aI(s[0])===h){if(1>=q)return A.a(s,1)
if(i.aI(s[1])===g){if(2>=q)return A.a(s,2)
s=i.aI(s[2])===f}else s=r}else s=r}else s=r}else s=r
if(s)return d}else if(t.x.b(d))for(s=i.b,r=s.$flags|0,p=0;p<d.length;++p){o=d[p]
q=o.a
q.toString
n=!1
if((o.c&2)!==0===a0){m=q.length
if(m===3){if(0>=m)return A.a(q,0)
l=q[0]
r&2&&A.c(s)
s[0]=l
l=i.gdQ()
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
j=new A.E(k,null,a0?2:0)
i.dE(e,d,j)
return j},
dE(a,b,c){if(b==null)this.a.j(0,a,c)
else if(b instanceof A.E)this.a.j(0,a,A.i([b,c],t.e))
else B.a.n(t.x.a(b),c)}}
A.c7.prototype={
gP(){var s,r,q,p=this,o=p.CW
if(o===$){s=p.e
s===$&&A.F()
r=p.f
r===$&&A.F()
q=p.lh(s,r)
p.CW!==$&&A.aW()
p.CW=q
o=q}return o},
gei(){var s,r=this,q=r.cx
if(q===$){s=B.a.b6(r.x,new A.jl())
r.cx!==$&&A.aW()
r.cx=s
q=s}return q},
fu(a){var s,r,q,p,o,n,m,l,k,j,i=a.z
if((i&40)===40)return $.by()
if((i&16)!==0){i=this.b
i=i.c||i.b.gbo()||a.f!=null||a.r!=null||a.w!=null||a.x!=null}else i=!0
if(i)return a
s=a.a
r=a.b
q=a.c
p=a.d
o=a.e
n=(((((((A.cJ(s)*16777619^A.cJ(r))>>>0)*16777619^A.cJ(q))>>>0)*16777619^A.cJ(p))>>>0)*16777619^A.cJ(o))&1073741823
m=this.k3
if(m==null)m=this.k3=A.C(t.S,t.K)
l=m.h(0,n)
if(l instanceof A.aB){if(l.a===s&&l.b===r&&l.c===q&&l.d===p&&l.e===o)return l
m.j(0,n,A.i([l,a],t.gt))
return a}if(t.fW.b(l)){for(i=l.length,k=0;k<i;++k){j=l[k]
if(j.a===s&&j.b===r&&j.c===q&&j.d===p&&j.e===o)return j}B.a.n(l,a)
return a}m.j(0,n,a)
return a},
h4(a){var s,r
if(a>=512)return new Float32Array(a)
s=this.id
if(s!=null&&s.length>=a)return s
r=Math.max(256,a)
return this.id=new Float32Array(r)},
fh(a){var s,r,q,p,o,n=this,m=n.dx
if(m!=null){s=m.d
if(s===0)m.a.a=$.oZ()
else{r=m.a
q=r.a
if(s<q.length){p=new Float64Array(s)
B.h.A(p,0,s,q)
r.a=p}}m.b.p(0)}m=n.dx
o=m==null?null:m.a
if(o==null)o=$.hO()
m=n.dy
if(m!=null)m.l5(o)
if(a)n.kk()
n.at=n.fr=n.dy=n.dx=null
n.a=B.w
n.k3=n.k2=n.cy=n.k1=n.id=n.go=n.fy=n.fx=null},
fg(){return this.fh(!0)},
kk(){var s,r,q,p,o
for(s=this.x,r=0;r<s.length;++r){q=s[r]
if(!q.e)p=!(q.b!=null||q.f!=null||q.r!=null)
else p=!0
if(p)continue
o=A.tv(q.c,q.d,q.a.e)
q.c=o.a
q.d=o.b}},
dZ(a,b){var s,r,q,p=this,o=!0
if(a>0)if(a<b){o=p.e
o===$&&A.F()
s=p.f
s===$&&A.F()
s=o+a>=s
o=s}if(o)return a
if(p.gP())return 0
if(b>8192)return a
r=p.k4
if(r==null||r.length!==b){o=p.e
o===$&&A.F()
q=new A.jH(o,new Uint16Array(b))
q.hG(p,0,1,0,b)
r=p.k4=q.l7()}if(!(a>=0&&a<r.length))return A.a(r,a)
return r[a]},
c6(a,b,c,d){return B.a.bf(this.x,new A.jm(a,b,d,c))},
lh(a,b){return this.c6(a,b,!1,!0)},
af(a,b){var s=this,r="Composition exceeds command budget (200000)",q=s.y+=a,p=s.cy
if(p!=null){B.a.j(p,0,p[0]+a)
if(p[0]>2e5)s.l(b,r)}else if(q>2e5)s.l(b,r)},
l(a,b){return A.k(new A.hd(b+" at "+a.E(0),null,null))},
aH(a,b,c){if(!t.P.b(b))this.l(c,"Expected object")
return b},
eq(a,b,c){var s
if(typeof a!="number"||!isFinite(a)){A:{if(A.n(c)){s=new A.e(b,c)
break A}if(typeof c=="string"){s=new A.e(b,c)
break A}s=b
break A}this.l(s,"Expected finite number")}return a},
a9(a,b){return this.eq(a,b,null)},
aU(a,b,c){var s,r=this.eq(a,b,c)
if(Math.abs(r)>34028234663852886e22){A:{if(A.n(c)){s=new A.e(b,c)
break A}s=b
break A}this.l(s,"Number exceeds float32 range")}return r},
c4(a,b){return this.aU(a,b,null)},
hD(a,b,c,d){var s,r,q,p,o,n
t.P.a(a)
s=t.gi
s.a(c)
s.a(d)
for(s=a.gav(),s=s.gK(s),r=this.b.e===B.t,q=b!==B.l;s.v();){p=s.gD()
if(c.ae(0,p))continue
if(r)o=!q||d.ae(0,p)
else o=!1
if(o){o=this.db
if(o!=null){n=new A.b8("")
new A.e(b,p).bc(n)
p=n.a
o.j(0,p.charCodeAt(0)==0?p:p,"Ignored extra metadata")}}else this.l(new A.e(b,p),"Unsupported field")}},
Y(a,b,c){return this.hD(a,b,c,B.am)},
ij(a,b,c){t.P.a(a)
if(a.h(0,b)!=null&&!J.p(a.h(0,b),0)&&!J.p(a.h(0,b),!1))this.l(new A.e(c,b),"Unsupported nonzero "+b)},
hH(j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1=this,i2="layers",i3=null,i4="w",i5="h",i6="ip",i7="op",i8="fr",i9="Expected object",j0="hasMask",j1="tp",j2="td",j3="masksProperties",j4="shapes",j5="Invalid solid color",j6="refId",j7="p",j8=t.P
j8.a(j9)
t.ji.a(k0)
t.eD.a(k1)
t.ls.a(k3)
t.h.a(k9)
t.gi.a(k7)
t.lx.a(k8)
t.kl.a(k2)
t.lG.a(l0)
i1.db=l0
s=k4===B.l
r=s?B.cp:new A.e(k4,i2)
if(k6==null){q=$.mQ()
A.pN(j9)
q=q.a.get(j9)}else q=k6
p=q!==!1
i1.cy=k2==null?A.i([1],t.X):k2
i1.Y(j9,B.l,B.bV)
i1.ij(j9,"ddd",B.l)
o=j9.h(0,"slots")
if(o!=null)q=!(t.j.b(o)&&J.bz(o))
else q=!1
if(q){k9=i1.aH(0,o,new A.e(B.l,"slots"))
if(k9.gai(k9))i1.Q=!0}for(q=i1.b,n=q.e===B.t,m=t.f,l=t.j,k=0;k<3;++k){j=B.b1[k]
if(n&&j==="fonts"){i=j9.h(0,j)
if(m.b(i)&&i.gm(i)===1&&l.b(i.h(0,"list"))&&J.bz(l.a(i.h(0,"list")))){h=i1.db
if(h!=null){g=new A.b8("")
new A.e(B.l,j).bc(g)
f=g.a
h.j(0,f.charCodeAt(0)==0?f:f,"Ignored empty font list")}continue}}e=j9.h(0,j)
h=!1
if(e!=null)if(!(l.b(e)&&J.bz(e)))h=!(m.b(e)&&e.gU(e))
if(h)i1.l(new A.e(B.l,j),"Unsupported "+j)}i1.c=i1.a9(j9.h(0,i4),new A.e(B.l,i4))
i1.d=i1.a9(j9.h(0,i5),new A.e(B.l,i5))
if(s)i1.ch=i1.jJ(j9.h(0,"markers"),new A.e(B.l,"markers"))
i1.e=i1.a9(j9.h(0,i6),new A.e(B.l,i6))
i1.f=i1.a9(j9.h(0,i7),new A.e(B.l,i7))
s=i1.r=i1.a9(j9.h(0,i8),new A.e(B.l,i8))
d=i1.f-i1.e
if(i1.c<=0||i1.d<=0||s<0.001||s>1e4||d<=0||d>36e3)i1.l(B.l,"Invalid bounds/timing")
s=k0==null
c=s?A.C(t.N,t.km):k0
if(s)for(k=0;k<2;++k){b=B.aY[k]
a=j9.h(0,b)
if(a==null)a=B.P
if(!l.b(a))i1.l(new A.e(B.l,b),"Expected asset definitions")
for(a0=0;s=J.z(a),a0<s.gm(a);++a0){a1=new A.e(new A.e(B.l,b),a0)
s=s.h(a,a0)
if(!j8.b(s))i1.l(a1,i9)
a2=s.h(0,"id")
if(typeof a2!="string")i1.l(new A.e(B.l,b),"Expected asset id")
c.j(0,a2,new A.w(s,a1))}}a3=j9.h(0,i2)
if(!l.b(a3))i1.l(r,"Expected layers")
a4=k8==null?A.C(t.ai,t.d):k8
s=k3==null
a5=s?A.C(t.N,t.b):k3
a6=new A.kc(i1,a3,r,new A.Z(t.eB),new A.b4(t.bY))
m=t.S
h=t.C
a7=A.C(m,h)
a8=A.C(h,m)
f=A.i([],t.G)
a9=new A.jq(i1,f)
b0=A.C(h,t.bj)
for(h=J.z(a3),b1=i1.x,b2=k5==null,b3=t.K,b4=t.g,b5=!b2,b6=t.N,b7=t.z,a0=0;a0<h.gm(a3);++a0){b8=new A.e(r,a0)
i1.af(1,b8)
b9=h.h(a3,a0)
if(!j8.b(b9))i1.l(b8,i9)
i1.hD(b9,b8,A.n(b9.h(0,"hix"))?B.bW:B.bT,B.al)
c0=b9.h(0,"bm")
if(c0==null)c1=0
else c1=A.n(c0)?c0:i3
if(c1==null||c1<0||c1>16)i1.l(new A.e(b8,"bm"),"Blend mode "+A.G(b9.h(0,"bm")))
i1.ij(b9,"ddd",b8)
c2=b9.h(0,"ao")
if(c2!=null){c0=J.ak(c2)
c0=!c0.C(c2,0)&&!c0.C(c2,1)&&!c0.C(c2,!1)&&!c0.C(c2,!0)}else c0=!1
if(c0)i1.l(new A.e(b8,"ao"),"Invalid auto-orient flag")
c0=J.ak(c2)
c3=c0.C(c2,1)||c0.C(c2,!0)
if(b9.h(0,j0)!=null&&!A.bc(b9.h(0,j0))&&!J.p(b9.h(0,j0),0)&&!J.p(b9.h(0,j0),1))i1.l(new A.e(b8,j0),"Expected boolean hasMask")
c0=b9.h(0,"tt")
if(c0==null)c4=0
else c4=A.n(c0)?c0:i3
if(c4==null||c4<0||c4>4)i1.l(new A.e(b8,"tt"),"Matte type")
if(b9.h(0,j1)!=null){c5=b9.h(0,j1)
c5=A.n(c5)?c5:i3
if(c5==null)i1.l(new A.e(b8,j1),"Invalid matte parent id")
if(c4===0&&c5!==0)i1.l(new A.e(b8,j1),"Unsupported nonzero tp without matte type")}if(b9.h(0,j2)!=null&&!J.p(b9.h(0,j2),0)&&!J.p(b9.h(0,j2),1))i1.l(new A.e(b8,j2),"Matte source flag")
c6=i1.iQ(b9.h(0,j3),new A.e(b8,j3))
if(p){j8.a(b9)
a9.kA(b9,l.a(l.b(b9.h(0,j4))?b9.h(0,j4):B.P),b8,f)}c0=b9.h(0,"sr")
if(c0==null)c0=1
c7=i1.a9(c0,new A.e(b8,"sr"))
if(c7===0)i1.l(new A.e(b8,"sr"),"Invalid zero time stretch")
c8=b9.h(0,"ty")
c0=J.ak(c8)
if(!c0.C(c8,4)&&!c0.C(c8,3)&&!c0.C(c8,0)&&!c0.C(c8,1)&&!c0.C(c8,2))i1.l(new A.e(b8,"ty"),"Layer type "+A.G(c8))
c9=i1.j5(b9.h(0,"ef"),new A.e(b8,"ef"),a3).a
d0=c9[0]
d1=c9[1]
d2=c9[2]
d3=c9[3]
d4=i1.jx(b9.h(0,"sy"),new A.e(b8,"sy"))
d5=d4.a
d6=d4.b
d7=d3==null?d6:d3
if(d5!=null&&d0!=null)i1.l(new A.e(b8,"ef"),"Fill with Inner Shadow")
c9=d1==null
d8=!c9
if(d8)d9=!c0.C(c8,4)||c4!==0||c1!==0
else d9=!1
if(d9)i1.l(d1.b,"Set Matte requires a normal shape layer without a track matte")
if(!b2){d9=b9.h(0,"nm")
e0=k5.d
B.a.n(e0,typeof d9=="string"?d9:"")}e1=i1.dO(b9.h(0,"ks"),new A.e(b8,"ks"),k9,c3)
if(c0.C(c8,4))e2=i1.jq(b9.h(0,j4),new A.e(b8,j4),a6,k9,k5)
else{e2=i3
if(c0.C(c8,1)){d9=b9.h(0,"sw")
if(d9==null)d9=0
e3=i1.a9(d9,new A.e(b8,"sw"))
d9=b9.h(0,"sh")
if(d9==null)d9=0
e4=i1.a9(d9,new A.e(b8,"sh"))
e5=b9.h(0,"sc")
d9=typeof e5=="string"
if(!(d9&&e5.length===0)){if(!d9||!B.m.cd(e5,"#"))i1.l(new A.e(b8,"sc"),j5)
e6=B.m.ce(e5,1)
d9=e6.length
if(d9===6&&A.nL(e6))e7=A.lZ(e6,16)
else if(d9===3&&A.nL(e6)){e8=A.lZ(e6,16)
e7=e8==null?i3:((B.b.J(e8,8)&15)*17<<16|(B.b.J(e8,4)&15)*17<<8|(e8&15)*17)>>>0}else e7=i3
if(e7==null)i1.l(new A.e(b8,"sc"),j5)
d9=B.b.J(e7,16)
e0=B.b.J(e7,8)
e9=i1.fr
if(e9==null)e9=i1.fr=new A.hz(A.C(m,b3),new Float32Array(1))
f0=new A.aJ(!1,!1,e9.d_(e3*0.5,e4*0.5),i1.fr.d_(e3,e4),$.W())
f1=i1.fr.d1((d9&255)/255,(e0&255)/255,(e7&255)/255,!0)
f2=$.aX()
f3=$.dg()
d9=[f0][0]
f4=new A.an(d9,f1,f2,f3,i3,20,4,i3,i3)
d9=$.by()
e0=[f0][0]
e9=[f4][0]
e2=new A.M(e0,e9,d9)
if(!b2)k5.i9(f4,b9)}}}f5=i3
if(c0.C(c8,2)){a2=b9.h(0,j6)
f6=c.h(0,a2)
if(typeof a2!="string"||f6==null)i1.l(new A.e(b8,j6),"Missing image asset")
f7=a5.h(0,a2)
if(f7==null){f8=f6.a
f9=f6.b
g0=f8.h(0,j7)
if(typeof g0!="string"||g0.length===0)i1.l(new A.e(f9,j7),"Missing image asset path")
g1=f8.h(0,"u")
g2=typeof g1=="string"?g1:""
g3=f8.h(0,i4)!=null?i1.a9(f8.h(0,i4),new A.e(f9,i4)):0
g4=f8.h(0,i5)!=null?i1.a9(f8.h(0,i5),new A.e(f9,i5)):0
g5=A.q6(g0)
if(g5==null)g5=A.ne(k1,g2,g0)
if(g5==null)if(n){c0=i1.db
if(c0!=null){g=new A.b8("")
new A.e(f9,j7).bc(g)
d9=g.a
c0.j(0,d9.charCodeAt(0)==0?d9:d9,'Ignored unavailable image asset "'+a2+'"')}}else i1.l(new A.e(f9,j7),"Missing embedded image data")
else{g6=A.nd(g4,g3,g5,a2)
if(g6==null)if(n){c0=i1.db
if(c0!=null){g=new A.b8("")
new A.e(f9,j7).bc(g)
d9=g.a
c0.j(0,d9.charCodeAt(0)==0?d9:d9,'Ignored unsupported or invalid image asset "'+a2+'"')}}else i1.l(new A.e(f9,j7),"Invalid or unsupported image data")
else{a5.j(0,a2,g6)
f7=g6}}}}else{if(c0.C(c8,0)){a2=b9.h(0,j6)
f6=c.h(0,a2)
if(typeof a2!="string"||f6==null||!l.b(f6.a.h(0,i2)))i1.l(new A.e(b8,j6),"Missing precomposition")
f8=f6.a
f9=f6.b
if(k7.ae(0,a2))i1.l(new A.e(b8,j6),"Cyclic precomposition")
c0=b9.h(0,i4)
if(c0==null)c0=i1.c
g7=i1.a9(c0,new A.e(b8,i4))
c0=b9.h(0,i5)
if(c0==null)c0=i1.d
g8=i1.a9(c0,new A.e(b8,i5))
g9=f8.h(0,i6)!=null?i1.a9(f8.h(0,i6),new A.e(b8,j6)):0
h0=f8.h(0,i7)!=null?i1.a9(f8.h(0,i7),new A.e(b8,j6)):g9+(i1.f-i1.e)
h1=h0>g9?h0:g9+(i1.f-i1.e)
h2=f8.h(0,i8)!=null?i1.a9(f8.h(0,i8),new A.e(b8,j6)):i1.r
if(h2<0.001||h2>1e4)i1.l(new A.e(b8,j6),"Invalid precomp frame rate")
h3=new A.dI([a2,g7,g8,g9,h1])
h4=a4.h(0,h3)
if(h4==null){h5=b2?i3:k5.b.length
h4=A.eY(q,i1.a)
c0=A.pZ(["w",g7,"h",g8,"ip",g9,"op",h1,"fr",i1.r,"layers",f8.h(0,i2)],b6,b7)
d9=A.q_(b6)
d9.an(0,k7)
d9.n(0,a2)
h4.hH(c0,c,k1,i1.cy,a5,f9,k5,p,d9,a4,k9,l0)
a4.j(0,h3,h4)
if(b5){h5.toString
k5.e.j(0,h4,new A.aQ(h5,k5.b.length,k5.d.length))}i1.y=i1.y+h4.y
f5=h4}else{i1.af(h4.y,new A.e(b8,j6))
h6=new A.d0(i3,i3,i3,new A.Z(b4))
f5=h6.bQ(h4)
if(!b2)k5.kM(h4,h6)}i1.z=B.M.d6(i1.z,f5.z)
i1.Q=B.M.d6(i1.Q,f5.Q)}f7=i3}h7=b9.h(0,"tm")!=null?i1.O(b9.h(0,"tm"),new A.e(b8,"tm"),1,B.j):i3
c0=b9.h(0,i6)
if(c0==null)c0=i1.e
c0=i1.a9(c0,new A.e(b8,i6))
d9=b9.h(0,i7)
if(d9==null)d9=i1.f
d9=i1.a9(d9,new A.e(b8,i7))
e0=J.p(b9.h(0,"hd"),!0)
e9=b9.h(0,"st")
if(e9==null)e9=0
e9=i1.a9(e9,new A.e(b8,"st"))
h8=new A.am(e1,e2,c0,d9,e0,f5,f7,e9,c7,h7,c9?c4:1,c6,c1,d5,d0,d2,d7,d8)
if(!b2)k5.bq(h8,b9.h(0,"ks"))
if(!b2){c0=k5.d
if(0>=c0.length)return A.a(c0,-1)
c0.pop()}if(d8)b0.j(0,h8,d1)
B.a.n(b1,h8)
c0=b9.h(0,"ind")
if(c0==null)a2=a0
else a2=A.n(c0)?c0:i3
if(a2==null||a7.ab(a2))i1.l(new A.e(b8,"ind"),"Invalid/duplicate layer id")
a7.j(0,a2,h8)
h9=b9.h(0,"parent")
if(h9!=null){i0=A.n(h9)?h9:i3
if(i0==null)i1.l(new A.e(b8,"parent"),"Invalid parent id")
a8.j(0,h8,i0)}}i1.jy(a3,a7,b0,r)
i1.jz(a7,a8,r)
i1.fT()
if(s&&a5.a!==0)i1.ay=A.bj(new A.bi(a5,A.m(a5).i("bi<2>")),t.b)
i1.fh(b2)
i1.db=null},
kH(a,b,c,d){var s=null
return this.hH(a,s,b,s,s,B.l,c,s,B.am,s,s,d)},
jJ(a,b){var s,r,q,p,o,n,m,l
if(!t.j.b(a)||J.bz(a))return B.y
s=A.i([],t.B)
for(r=J.z(a),q=t.P,p=0;p<r.gm(a);++p){o=r.h(a,p)
if(!q.b(o))continue
n=o.h(0,"cm")
m=o.h(0,"tm")
if(typeof n!="string"||typeof m!="number"||!isFinite(m))continue
l=o.h(0,"dr")
B.a.n(s,new A.cm(n,m,typeof l=="number"&&isFinite(l)&&l>=0?l:0))}return s.length===0?B.y:A.bj(s,t.bb)},
iQ(a,b){var s,r,q,p,o,n,m,l,k,j,i=this,h="pt"
if(a==null)return null
if(!t.j.b(a))i.l(b,"Expected list")
s=J.z(a)
if(s.gU(a))return null
r=A.i([],t.hi)
for(q=t.P,p=0;p<s.gm(a);++p){o=new A.e(b,p)
n=s.h(a,p)
if(!q.b(n))i.l(o,"Expected object")
i.Y(n,o,B.bS)
m=J.p(n.h(0,"inv"),!0)
l=A.dN(n.h(0,"mode"))
if(l==null)l="a"
if(!B.c4.ae(0,l))i.l(new A.e(o,"mode"),"Unsupported mask mode "+l)
if(n.h(0,h)==null)i.l(new A.e(o,h),"Missing mask path")
k=i.dC(n.h(0,h),new A.e(o,h))
j=n.h(0,"o")!=null?i.O(n.h(0,"o"),new A.e(o,"o"),1,B.x):$.aX()
B.a.n(r,new A.aA(k,l,j,m,n.h(0,"x")!=null?i.O(n.h(0,"x"),new A.e(o,"x"),1,B.j):null))}return r},
jy(a,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b="tp"
t.j.a(a)
t.fC.a(a0)
t.ly.a(a1)
s=new A.Z(t.f4)
for(r=c.x,q=J.z(a),p=t.P,o=0;o<r.length;++o)s.j(0,r[o],p.a(q.h(a,o)))
for(o=0;o<r.length;++o){n=r[o]
if(n.z!==0&&!n.CW){m=p.a(q.h(a,o)).h(0,b)
if(m==null)l=null
else l=A.n(m)?m:null
k=l!=null&&l!==0
if(k){j=a0.h(0,l)
if(j==null)c.l(new A.e(new A.e(a2,o),b),"Missing matte source "+A.G(l))
if(j===n)c.l(new A.e(new A.e(a2,o),b),"Self-referencing matte")
i=j}else{if(o===0)c.l(new A.e(new A.e(a2,o),"tt"),"Missing preceding matte source")
h=o-1
if(!(h>=0&&h<r.length))return A.a(r,h)
i=r[h]}if(i.z!==0){h=k?b:"tt"
c.l(new A.e(new A.e(a2,o),h),"Chained matte")}n.cx=i
if(!k)i.cy=!0
else{g=s.h(0,i)
if(J.p(g==null?null:g.h(0,"td"),1)||i.e){i.e=!1
i.cy=!0}}h=k?b:"tt"
c.af(4,new A.e(new A.e(a2,o),h))}}for(p=new A.aZ(a1,A.m(a1).i("aZ<1,2>")).gK(0);p.v();){f=p.d
j=f.a
e=f.b
d=e.b
i=a0.h(0,e.a)
h=!0
if(i!=null)if(i.b!=null)if(!i.e)h=i!==j&&i.z!==0
if(h)c.l(d,"Set Matte requires a visible shape source without its own matte")
j.cx=i
c.af(4,d)}for(o=0;o<r.length;++o){if(J.p(J.I(q.h(a,o),"td"),1)){if(!(o<r.length))return A.a(r,o)
p=!r[o].cy}else p=!1
if(p)c.l(new A.e(new A.e(a2,o),"td"),"Unpaired matte source")}},
jz(a,b,c){var s,r,q,p,o=this
t.fC.a(a)
t.ac.a(b)
if(b.a===0)return
for(s=new A.aZ(b,A.m(b).i("aZ<1,2>")).gK(0);s.v();){r=s.d
q=r.b
p=a.h(0,q)
if(p==null)o.l(c,"Missing parent "+q)
r.a.fr=p
if(++p.db===2)o.ax=!0}if(o.fs())o.l(c,"Cyclic parenting")},
fs(){var s,r,q,p,o
for(s=this.x,r=0;r<s.length;r=q){q=r+1
for(p=s[r];p!=null;p=p.fr){o=p.dx
if(o===q)return!0
if(o!==0)break
p.dx=q}}return!1},
fT(){var s,r,q,p,o,n
for(s=this.x,r=0,q=0;p=s.length,q<p;++q){o=s[q]
if(o.e){o.cx=o.ch=o.ay=o.ax=o.at=o.Q=o.r=o.f=o.b=null
if(o.db===0&&!o.cy)continue}if(r!==q){if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=o}n=r+1
o.dx=r
r=n}if(r!==p)B.a.sm(s,r)},
ii(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
for(s=this.x,r=s.length-1,q=!1,p=0,o=0,n=0,m=0;r>=0;--r){if(!(r<s.length))return A.a(s,r)
l=s[r]
if(!l.cy){if(!l.e)k=(l.b!=null||l.f!=null||l.r!=null)&&a1>=l.c&&a1<l.d
else k=!1
k=!k}else k=!0
if(k)continue
k=l.a.e.k(a1)
if(0>=k.length)return A.a(k,0)
if(B.c.R(B.b.B(B.c.N(255*A.aK(k[0])/100),0,255)*l.cb(a1)/255)===0)continue
if(!l.aN(a1,a2,a3))continue
j=a2[0]
i=a2[1]
h=a2[2]
g=a2[3]
f=l.cx
if(f!=null){k=l.z
e=k===2||k===4
if(!f.e)k=(f.b!=null||f.f!=null||f.r!=null)&&a1>=f.c&&a1<f.d
else k=!1
if(k){k=f.a.e.k(a1)
if(0>=k.length)return A.a(k,0)
d=B.c.R(B.b.B(B.c.N(255*A.aK(k[0])/100),0,255)*f.cb(a1)/255)>0}else d=!1
if(!d){if(!e)continue}else if(!e){if(!f.aN(a1,a2,a3))continue
c=a2[0]
if(c>j)j=c
b=a2[1]
if(b>i)i=b
a=a2[2]
if(a<h)h=a
a0=a2[3]
if(a0<g)g=a0
if(j>=h||i>=g)continue}}if(!q){m=g
n=h
o=i
p=j
q=!0}else{if(j<p)p=j
if(i<o)o=i
if(h>n)n=h
if(g>m)m=g}}if(!q)return!1
if(a4){if(p<0)p=0
if(o<0)o=0
s=this.c
s===$&&A.F()
if(n>s)n=s
s=this.d
s===$&&A.F()
if(m>s)m=s
if(p>=n||o>=m)return!1}a2.$flags&2&&A.c(a2)
if(0>=4)return A.a(a2,0)
a2[0]=p
if(1>=4)return A.a(a2,1)
a2[1]=o
if(2>=4)return A.a(a2,2)
a2[2]=n
if(3>=4)return A.a(a2,3)
a2[3]=m
return!0},
aN(a,b,c){return this.ii(a,b,c,!0)},
bi(a,b,c){var s,r,q,p,o,n=this,m="sid"
t.h.a(b)
if(!t.P.b(a)||!a.ab(m))return a
s=a.h(0,m)
if(typeof s!="string"||s.length===0)n.l(new A.e(c,m),"Invalid property slot ID")
r=n.Q=!0
q=A.fR(a,t.N,t.z)
q.M(0,m)
if(b!=null?!b.ab(s):r)return q
p=new A.e(new A.e(B.l,"slots"),s)
o=n.aH(0,b.h(0,s),p).h(0,"p")
if(o instanceof A.ct){q.j(0,"k",o.b)
r=o.a
if(r!=null)q.j(0,"a",r)
r=o.c
if(r!=null)q.j(0,"x",r)}else q.an(0,n.aH(0,o,new A.e(p,"p")))
return q},
dO(a8,a9,b0,b1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this,a6=null,a7="rz"
t.h.a(b0)
if(a8==null)return $.by()
s=a5.aH(0,a8,a9)
a5.Y(s,a9,B.ca)
r=new A.jh(a5,a9)
r.$4(s.h(0,"rx"),"rx",1,B.j)
r.$4(s.h(0,"ry"),"ry",1,B.j)
r.$4(s.h(0,"or"),"or",3,B.q)
if(s.h(0,"r")!=null&&s.h(0,a7)!=null)a5.l(new A.e(a9,a7),"3D transform")
q=s.h(0,"sk")
p=q==null?$.W():a5.O(q,new A.e(a9,"sk"),1,B.j)
o=s.h(0,"sa")
n=o==null?$.W():a5.O(o,new A.e(a9,"sa"),1,B.j)
m=a5.bi(s.h(0,"p"),b0,a9)
if(t.f.b(m)&&J.p(m.h(0,"s"),!0)){l=new A.e(a9,"p")
k=a5.aH(0,m,l)
a5.Y(k,l,B.bY)
j=k.h(0,"x")==null?$.W():a5.O(k.h(0,"x"),new A.e(l,"x"),1,B.j)
i=k.h(0,"y")==null?$.W():a5.O(k.h(0,"y"),new A.e(l,"y"),1,B.j)
m=a6}else{i=a6
j=i}h=s.h(0,"a")
g=h==null?$.bd():a5.bl(h,new A.e(a9,"a"),2,B.u,!0)
f=m==null?$.bd():a5.bl(m,new A.e(a9,"p"),2,B.u,!0)
e=a5.bi(s.h(0,"s"),b0,a9)
d=e==null?$.cL():a5.kr(e,new A.e(a9,"s"),2,B.aT,100)
r=s.h(0,"r")
c=a5.bi(r==null?s.h(0,a7):r,b0,a9)
b=s.h(0,"r")!=null?"r":a7
a=c==null?$.W():a5.O(c,new A.e(a9,b),1,B.j)
a0=a5.bi(s.h(0,"o"),b0,a9)
a1=a0==null?$.aX():a5.O(a0,new A.e(a9,"o"),1,B.x)
r=$.W()
a2=p===r?a6:p
a3=n===r?a6:n
a4=$.bd()
if(g===a4&&f===a4&&d===$.cL()&&a===r&&a1===$.aX()&&j==null&&i==null&&a2==null&&a3==null)return $.by()
return a5.fu(A.hE(g,f,d,a,a1,j,i,a2,a3,b1))},
ku(a,b,c){return this.dO(a,b,c,!1)},
kt(a,b){return this.dO(a,b,null,!1)},
j5(e0,e1,e2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2=this,d3=null,d4="Expected object",d5="ef",d6="Invalid effect parameters",d7="v",d8="Missing layer control target",d9=t.j
d9.a(e2)
if(e0==null)return B.bL
if(!d9.b(e0))d2.l(e1,"Expected effects array")
for(s=J.aD(e2),r=t.n,q=t.P,p=d2.b.e===B.t,o=d3,n=o,m=n,l=m,k=0;j=J.z(e0),k<j.gm(e0);++k){i=new A.e(e1,k)
j=j.h(e0,k)
if(!q.b(j))d2.l(new A.e(e1,k),d4)
h=j.h(0,"en")
if(h!=null){g=J.ak(h)
g=!g.C(h,0)&&!g.C(h,1)&&!g.C(h,!1)&&!g.C(h,!0)}else g=!1
if(g)d2.l(new A.e(i,"en"),"Invalid effect enabled flag")
g=J.ak(h)
if(g.C(h,0)||g.C(h,!1))continue
f=A.oq(j)
g=f==null
if(g&&p&&A.n(j.h(0,"ty"))){j=d2.db
if(j!=null){e=new A.b8("")
i.bc(e)
g=e.a
j.j(0,g.charCodeAt(0)==0?g:g,"Ignored unsupported visual effect")}continue}d2.Y(j,i,B.c6)
if(g)d2.l(i,"Unsupported visual effect")
if(f===B.aq){d=j.h(0,d5)
if(d!=null&&!d9.b(d))d2.l(new A.e(i,d5),d6)
continue}if(f===B.ar){d=j.h(0,d5)
if(!d9.b(d)||J.bz(d))d2.l(new A.e(i,d5),"Invalid Gaussian Blur parameters")
for(c=d3,b=1,a=0;j=J.z(d),a<j.gm(d);++a){a0=new A.e(new A.e(i,d5),a)
j=j.h(d,a)
if(!q.b(j))d2.l(a0,d4)
d2.Y(j,a0,B.J)
a1=j.h(0,"ty")
g=J.ak(a1)
if(g.C(a1,0)&&c==null&&j.h(0,d7)!=null)c=d2.O(j.h(0,d7),new A.e(a0,d7),1,B.j)
else if(g.C(a1,7)&&a===1&&j.h(0,d7)!=null){a2=d2.O(j.h(0,d7),new A.e(a0,d7),1,B.a6)
if(a2.a!=null){j=a2.k(0)
if(0>=j.length)return A.a(j,0)
a3=B.c.R(j[0])
if(a3>=1&&a3<=3)b=a3}}}if(c!=null){if(c.a!=null){j=c.k(0)
if(0>=j.length)return A.a(j,0)
j=j[0]<=0}else j=!1
j=!j}else j=!1
if(j){n=new A.hi(c,b)
d2.af(8,i)}continue}if(f===B.as){d=j.h(0,d5)
if(!d9.b(d)||J.bz(d))d2.l(new A.e(i,d5),"Invalid Drop Shadow parameters")
for(a4=d3,a5=a4,a6=a5,a7=a6,a8=a7,a9=!1,a=0;j=J.z(d),a<j.gm(d);++a){a0=new A.e(new A.e(i,d5),a)
j=j.h(d,a)
if(!q.b(j))d2.l(a0,d4)
d2.Y(j,a0,B.J)
b0=j.h(0,d7)
if(b0==null)continue
b1=A.dN(j.h(0,"nm"))
b2=A.dN(j.h(0,"mn"))
j=!0
if(b1!=="Shadow Color")if(b2!=="ADBE Drop Shadow-0001")j=b1==null&&a===0
if(j)a8=d2.O(b0,new A.e(a0,d7),3,B.q)
else{j=!0
if(b1!=="Opacity")if(b2!=="ADBE Drop Shadow-0002")j=b1==null&&a===1
if(j)a7=d2.O(b0,new A.e(a0,d7),1,B.ae)
else{j=!0
if(b1!=="Direction")if(b2!=="ADBE Drop Shadow-0003")j=b1==null&&a===2
if(j)a6=d2.O(b0,new A.e(a0,d7),1,B.a7)
else{j=!0
if(b1!=="Distance")if(b2!=="ADBE Drop Shadow-0004")j=b1==null&&a===3
if(j)a5=d2.O(b0,new A.e(a0,d7),1,B.F)
else{j=!0
if(b1!=="Softness")if(b2!=="ADBE Drop Shadow-0005")j=b1==null&&a===4
if(j)a4=d2.O(b0,new A.e(a0,d7),1,B.j)
else{j=!0
if(b1!=="Shadow Only")if(b2!=="ADBE Drop Shadow-0006")j=b1==null&&a===5
if(j){b3=d2.O(b0,new A.e(a0,d7),1,B.j)
if(b3.a!=null){j=b3.k(0)
if(0>=j.length)return A.a(j,0)
j=j[0]!==0}else j=!1
if(j)a9=!0}}}}}}}j=a8==null
if(!j||a7!=null||a5!=null||a4!=null){if(j){j=new Float32Array(A.aR(B.q))
j=new A.E(j,d3,0)}else j=a8
if(a7==null){g=new Float32Array(A.aR(B.ae))
g=new A.E(g,d3,0)}else g=a7
if(a6==null){b4=new Float32Array(A.aR(B.a7))
b4=new A.E(b4,d3,0)}else b4=a6
b5=a5==null?$.W():a5
o=new A.f0(j,g,b4,b5,a4==null?$.W():a4,1,!1,a9)
d2.af(10,i)}continue}if(f!==B.ap){b6=f===B.ao
if(l!=null||m!=null)d2.l(i,"Multiple visual effects")
b7=b6?B.aX:B.b4
d=j.h(0,d5)
if(!d9.b(d)||J.a3(d)!==b7.length)d2.l(new A.e(i,d5),d6)
b8=new A.j6(d2,i,d,b7,b6)
b9=new A.j7(d2,b8,i)
if(b6){for(j=[0,1,3,4,5],g=j.length,c0=0;c0<g;++c0)b9.$2(j[c0],0)
l=new A.hp(b8.$2$dimensions(2,3),b8.$1(6))}else{for(j=[B.bD,B.bE,B.bF,B.bG,B.bH],g=j.length,c0=0;c0<g;++c0){b4=j[c0]
b9.$2(b4.a,b4.b)}c1=b8.$1(0)
j=c1.k(0)
if(0>=j.length)return A.a(j,0)
c2=j[0]
c3=new A.e(new A.e(new A.e(i,d5),0),d7)
if(c1.a==null||c2<=0||c2!==B.c.es(c2))d2.l(c3,"Expected a static layer index")
m=new A.w(B.c.N(c2),c3)}continue}c4=j.h(0,d5)
if(!d9.b(c4)||J.a3(c4)!==1)d2.l(i,"Invalid layer control")
j=J.lE(c4)
if(!q.b(j))d2.l(new A.e(new A.e(i,d5),0),d4)
d2.Y(j,new A.e(new A.e(i,d5),0),B.J)
if(!J.p(j.h(0,"ty"),10)||!J.p(j.h(0,"mn"),"ADBE Layer Control-0001"))d2.l(i,"Unsupported effect control")
c1=d2.O(j.h(0,d7),new A.e(new A.e(new A.e(i,d5),0),d7),1,A.i([0],r))
c5=c1.a
if(c5!=null)for(j=c5.length,c0=0;c0<j;++c0){c2=c5[c0]
if(c2===B.c.es(c2))g=c2!==0&&!s.b6(e2,new A.j4(c2))
else g=!0
if(g)d2.l(i,d8)}else{j=c1.b
j.toString
c6=d2.dy
c7=j.f
c8=c7+j.r
for(j=j.a,g=j===c6.a,b4=c6.d,c9=c7;c9<c8;++c9){if(g){d0=B.b.S(c9,1024)
if(!(d0>=0&&d0<b4.length))return A.a(b4,d0)
b5=b4[d0]
d1=c9-d0*1024
if(!(d1>=0&&d1<1024))return A.a(b5,d1)
c2=b5[d1]}else{b5=j.b
if(!(c9>=0&&c9<b5.length))return A.a(b5,c9)
c2=b5[c9]}if(c2===B.c.es(c2))b5=c2!==0&&!s.b6(e2,new A.j5(c2))
else b5=!0
if(b5)d2.l(i,d8)}}}return new A.bv([l,m,n,o])},
jx(a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=this
if(a3!=null)s=t.j.b(a3)&&J.bz(a3)
else s=!0
if(s)return B.bJ
if(!t.j.b(a3))a2.l(a4,"Expected layer style list")
for(s=t.P,r=a2.b.e===B.t,q=null,p=null,o=0;n=J.z(a3),o<n.gm(a3);++o){m=new A.e(a4,o)
n=n.h(a3,o)
if(!s.b(n))a2.l(m,"Expected object")
l=n.h(0,"ty")
k=J.ak(l)
if(k.C(l,1)){a2.Y(n,m,B.c3)
p=new A.f0(a2.O(n.h(0,"c"),new A.e(m,"c"),3,B.q),a2.O(n.h(0,"o"),new A.e(m,"o"),1,B.aV),a2.O(n.h(0,"a"),new A.e(m,"a"),1,B.aU),a2.O(n.h(0,"d"),new A.e(m,"d"),1,B.F),a2.O(n.h(0,"s"),new A.e(m,"s"),1,B.F),2.55,!0,!1)
a2.af(10,m)
continue}if(!k.C(l,2)){if(r){n=A.G(l)
k=a2.db
if(k!=null){j=new A.b8("")
new A.e(m,"ty").bc(j)
i=j.a
k.j(0,i.charCodeAt(0)==0?i:i,"Ignored unsupported layer style "+n)}continue}a2.l(new A.e(m,"ty"),"Unsupported layer style")}if(q!=null)a2.l(m,"Multiple Inner Shadow styles")
a2.Y(n,m,B.bQ)
h=new A.jb(a2,n,m)
for(k=["s","ch","no"],i=k.length,g=0;g<i;++g){f=k[g]
if(!J.p(h.$2(f,0),0))a2.l(new A.e(m,f),"Unsupported Inner Shadow parameter")}if(!J.p(h.$2("bm",1),1))a2.l(new A.e(m,"bm"),"Inner Shadow requires Multiply")
e=a2.O(n.h(0,"c"),new A.e(m,"c"),3,B.q)
if(e.a==null)a2.l(new A.e(m,"c"),"Animated Inner Shadow")
d=e.k(0)
n=h.$2("o",100)
if(typeof n!=="number")return n.b1()
c=B.b.B(B.c.R(n*255/100),0,255)
n=h.$2("a",0)
if(typeof n!=="number")return n.ac()
b=B.c.ac(n,360)*3.141592653589793/180
a=h.$2("d",0)
if(a<0)a2.l(new A.e(m,"d"),"Negative Inner Shadow distance")
if(a===0||c===0)continue
n=Math.cos(b)
k=Math.sin(b)
i=d.length
if(0>=i)return A.a(d,0)
a0=B.b.B(B.c.R(d[0]*255),0,255)
if(1>=i)return A.a(d,1)
a1=B.b.B(B.c.R(d[1]*255),0,255)
if(2>=i)return A.a(d,2)
q=new A.hs(-n*a,k*a,(c<<24|a0<<16|a1<<8|B.b.B(B.c.R(d[2]*255),0,255))>>>0)}return new A.w(q,p)},
dC(a,b){var s,r,q,p=this,o={}
o.a=o.b=null
o.c=!1
s=p.ks(a,b,-1,A.i([],t.n),new A.jd(o),new A.je(o,p,a))
p.af(B.b.S(s.gbO(),6),b)
r=o.b
q=r!==!1
return new A.aq(s,q,p.eX(s,q,o.a),!1)},
dV(a,b,c,d){var s,r,q
if(!t.j.b(a)||J.a3(a)!==2)this.l(b,"Expected 2D path point")
s=J.z(a)
r=this.c4(s.h(a,0),b)
c.$flags&2&&A.c(c)
q=c.length
if(!(d>=0&&d<q))return A.a(c,d)
c[d]=r
r=d+1
s=this.c4(s.h(a,1),b)
if(!(r<q))return A.a(c,r)
c[r]=s},
eX(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=a.b
if(c==null||d==null)return B.b_
s=d.b
r=b?1:2
for(q=c.length,p=c.$flags|0,o=0;o<s;++o){n=o*2
if(!(n<q))return A.a(c,n)
if(c[n]===0){p&2&&A.c(c)
c[n]=r}m=n+1
if(!(m<q))return A.a(c,m)
r=c[m]
if(r===0)r=c[n]}p=this.dy
p.toString
l=A.b7(s,B.bI,!1,t.ni)
for(m=s-1,k=d.w,p=p.e,o=0;o<s;++o){j=o*2
if(!(j<q))return A.a(c,j)
i=c[j]===1;++j
if(!(j<q))return A.a(c,j)
h=c[j]
j=k+o
g=B.b.S(j,512)
if(!(g>=0&&g<p.length))return A.a(p,g)
f=p[g]
j-=g*512
if(!(j>=0&&j<512))return A.a(f,j)
j=f[j]
e=h!==0?h:B.o.h(c,Math.min(o+1,m)*2)
B.a.j(l,o,new A.w(i,(j&1)!==0?i:e===1))}return l},
jY(c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2=this,c3=null
t.P.a(c4)
t.u.a(c6)
t.R.a(c7)
s=new A.e(c5,"tr")
r=c2.aH(0,c4.h(0,"tr"),s)
c2.Y(r,s,B.bO)
q=c4.h(0,"m")
if(q==null)p=1
else p=A.n(q)?q:c3
q=p===1
if(!q&&p!==2)c2.l(new A.e(c5,"m"),"Repeater order")
if(c4.h(0,"c")==null)c2.l(new A.e(c5,"c"),"Missing repeater count")
o=c2.O(c4.h(0,"c"),new A.e(c5,"c"),1,B.j)
n=c2.O(c4.h(0,"o"),new A.e(c5,"o"),1,B.j)
m=c2.O(r.h(0,"so"),new A.e(s,"so"),1,B.x)
l=c2.O(r.h(0,"eo"),new A.e(s,"eo"),1,B.x)
k=A.fR(r,t.N,t.z)
k.M(0,"so")
k.M(0,"eo")
j=c2.kt(k,s)
k=n.a!=null
if(k){i=n.k(0)
if(0>=i.length)return A.a(i,0)
h=i[0]}else h=0
i=o.a!=null
g=!1
if(i)if(k){if((j.z&16)!==0)if(m.a!=null)if(l.a!=null)k=h===(h<0?Math.ceil(h):Math.floor(h))
else k=g
else k=g
else k=g
g=k}if(!g){if(i){q=o.k(0)
if(0>=q.length)return A.a(q,0)
f=B.c.aA(B.c.B(q[0],0,256))}else f=8
c2.af(Math.max(1,f)*(c8+2),c5)
q=$.by()
k=A.hr(c6)
i=A.jU(c7)
B.a.p(c6)
B.a.p(c7)
p.toString
B.a.n(c7,A.nU(new A.M(k,i,q),o,n,m,l,j,p))
return}k=o.k(0)
if(0>=k.length)return A.a(k,0)
e=k[0]
if(e<0||e>256)c2.l(new A.e(c5,"c"),"Repeater count outside 0..256")
d=B.c.aA(e)
c2.af(d*(c8+2),c5)
k=$.by()
c=new A.M(A.hr(c6),A.jU(c7),k)
B.a.p(c6)
B.a.p(c7)
k=j.a
i=k.a
i.toString
b=j.c.a
b.toString
a=j.b.a
a.toString
a0=j.f
if(a0==null)a1=c3
else{a0=a0.k(0)
if(0>=a0.length)return A.a(a0,0)
a0=a0[0]
a1=a0}if(a1==null){if(0>=a.length)return A.a(a,0)
a1=a[0]}a0=j.r
if(a0==null)a2=c3
else{a0=a0.k(0)
if(0>=a0.length)return A.a(a0,0)
a0=a0[0]
a2=a0}if(a2==null){if(1>=a.length)return A.a(a,1)
a2=a[1]}a3=c2.fr
if(a3==null)a3=c2.fr=A.kd()
a4=new A.jf(c2,s)
for(a=i.length,a0=j.d,a5=b.length,a6=d-1,a7=d===1,a8=0;a8<d;++a8){a9=(q?a8:a6-a8)+h
if(a7){b0=m.k(0)
if(0>=b0.length)return A.a(b0,0)
b1=b0[0]}else{b0=m.k(0)
if(0>=b0.length)return A.a(b0,0)
b0=b0[0]
b2=l.k(0)
if(0>=b2.length)return A.a(b2,0)
b2=b2[0]
b3=m.k(0)
if(0>=b3.length)return A.a(b3,0)
b1=b0+(b2-b3[0])*a8/a6}b0=a0.k(0)
if(0>=b0.length)return A.a(b0,0)
b4=a3.ek(a4.$1(b0[0]*a9))
if(0>=a5)return A.a(b,0)
b0=a4.$1(100*Math.pow(b[0]/100,a9))
if(1>=a5)return A.a(b,1)
b5=a3.d_(b0,a4.$1(100*Math.pow(b[1]/100,a9)))
b0=b4.k(0)
if(0>=b0.length)return A.a(b0,0)
if(b0[0]!==0){b0=b5.a
b2=b0.length
if(0>=b2)return A.a(b0,0)
b3=b0[0]
if(1>=b2)return A.a(b0,1)
b6=b3!==b0[1]}else b6=!1
if(b6){b0=$.cL()
b2=$.aX()
b3=A.nY(k,k,b0,b4,b2,c3,c3,c3,c3,!1)
b7=[c][0]
b8=[c][0]
b9=new A.M(b7,b8,new A.aB(k,k,b0,b4,b2,c3,c3,c3,c3,!1,b3))}else b9=c
if(0>=a)return A.a(i,0)
b0=a4.$1(i[0]+a1*a9)
if(1>=a)return A.a(i,1)
b0=a3.d_(b0,a4.$1(i[1]+a2*a9))
b2=b6?$.W():b4
b3=a3.ek(a4.$1(b1))
b7=A.nY(k,b0,b5,b2,b3,c3,c3,c3,c3,!1)
b8=[b9][0]
c0=[b9][0]
c1=new A.M(b8,c0,new A.aB(k,b0,b5,b2,b3,c3,c3,c3,c3,!1,b7))
B.a.n(c6,c1)
B.a.n(c7,c1)}},
dz(a,b){var s
t.u.a(a)
s=A.i([],t.lQ)
new A.jc(this,new A.b4(t.eP),b,s).$1(a)
return s},
jD(a,b,c){var s,r,q,p,o,n,m=this,l=null
t.h.a(c)
if(a==null)return new A.w($.lB(),l)
if(!t.P.b(a)||!a.ab("sid"))return new A.w(m.bZ(a,b,3,B.q,!0),l)
o=m.Q=!0
s=a.h(0,"sid")
if(typeof s=="string"?s.length===0:o)m.l(new A.e(b,"sid"),"Invalid color slot ID")
m.Y(a,b,B.bZ)
r=m.a.h(0,s)
try{q=m.kb(s,a,b,c)
o=r
if(o==null)o=q
return new A.w(o,new A.hj(s,q,l))}catch(n){o=A.aG(n)
if(o instanceof A.hd){p=o
if(r==null)throw n
return new A.w(r,new A.hj(s,l,p))}else throw n}},
kb(a,b,c,d){var s,r,q,p,o,n,m,l=this
A.H(a)
s=t.P
s.a(b)
t.h.a(d)
if(d==null||!d.ab(a)){s=A.fR(b,t.N,t.z)
s.M(0,"sid")
return l.bZ(s,c,3,B.q,!0)}r=new A.e(new A.e(B.l,"slots"),a)
q=l.aH(0,d.h(0,a),r).h(0,"p")
p=new A.e(r,"p")
o=q instanceof A.ct
if(!o&&!s.b(q))l.l(p,"Expected a color property")
if(!(o&&q.a!=null))n=t.f.b(q)&&q.ab("k")&&q.ab("a")
else n=!0
if(n){s=l.at
if(s==null)s=l.at=A.C(t.N,t.A)
return s.lu(a,new A.jg(l,q,p))}m=A.fR(b,t.N,t.z)
m.M(0,"sid")
if(o){m.j(0,"k",q.b)
s=q.c
if(s!=null)m.j(0,"x",s)}else m.an(0,s.a(q))
return l.bZ(m,p,3,B.q,!0)},
fn(f5,f6,f7,f8,f9,g0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7=this,e8=null,e9="d",f0="Path direction",f1="ks",f2="r",f3="ml",f4="fillEnabled"
t.h.a(f8)
if(g0>64)e7.l(f6,"Shape group nesting exceeds 64")
if(!t.j.b(f5))e7.l(f6,"Expected shape list")
s=e7.y
r=e7.k2
if(r==null)r=e7.k2=A.i([],t.eh)
if(g0===r.length)B.a.n(r,new A.w(A.i([],t.o),A.i([],t.Q)))
if(!(g0<r.length))return A.a(r,g0)
q=r[g0]
p=q.a
o=q.b
for(n=t.P,m=A.a5(p),l=m.i("o(1)"),m=m.i("eQ<1>"),k=m.i("l.E"),j=t.r,i=f9==null,h=t.t,g=t.o,f=t.S,e=t.p3,d=t.f,c=g0+1,b=e8,a=0;a0=J.z(f5),a<a0.gm(f5);++a){a1=new A.e(f6,a)
e7.af(1,a1)
a2=a0.h(f5,a)
if(!n.b(a2))e7.l(a1,"Expected object")
a3=a2.h(0,"ty")
a4=a2.h(0,"bm")
if(a4==null)a5=0
else a5=A.n(a4)?a4:e8
if(a5==null||a5<0||a5>16)e7.l(new A.e(a1,"bm"),"Blend mode "+A.G(a2.h(0,"bm")))
a6=J.p(a2.h(0,"hd"),!0)
switch(a3){case"tr":if(b!=null||a!==a0.gm(f5)-1)e7.l(a1,"Transform must be last and unique")
b=e7.ku(a2,a1,f8)
break
case"gr":e7.Y(a2,a1,B.bX)
if(!i){a0=a2.h(0,"nm")
a4=f9.d
B.a.n(a4,typeof a0=="string"?a0:"")}a0=a2.h(0,"it")
a2=a6?e8:f9
a7=e7.fn(a0,new A.e(a1,"it"),f7,f8,a2,c)
if(!i){a0=f9.d
if(0>=a0.length)return A.a(a0,-1)
a0.pop()}if(!a6){B.a.n(p,a7)
B.a.n(o,a7)}break
case"sh":e7.Y(a2,a1,B.c1)
if(a2.h(0,e9)!=null&&!J.p(a2.h(0,e9),1)&&!J.p(a2.h(0,e9),2)&&!J.p(a2.h(0,e9),3))e7.l(new A.e(a1,e9),f0)
if(a2.h(0,f1)==null)e7.l(new A.e(a1,f1),"Missing path data")
a8=f7.eE(a2.h(0,f1),new A.e(a1,f1))
if(J.p(a2.h(0,e9),3)&&!a8.f)a8=new A.aq(a8.c,a8.d,a8.e,!0)
if(!a6)B.a.n(p,new A.O(a8))
break
case"rc":case"el":e7.Y(a2,a1,B.c7)
if(a2.h(0,e9)!=null&&!J.p(a2.h(0,e9),1)&&!J.p(a2.h(0,e9),2)&&!J.p(a2.h(0,e9),3))e7.l(new A.e(a1,e9),f0)
a9=e7.bl(a2.h(0,"p"),new A.e(a1,"p"),2,B.u,!0)
b0=e7.bl(a2.h(0,"s"),new A.e(a1,"s"),2,B.u,!0)
b1=e7.O(a2.h(0,f2),new A.e(a1,f2),1,B.j)
e7.af(8,a1)
if(!a6)B.a.n(p,new A.O(new A.aJ(J.p(a3,"el"),J.p(a2.h(0,e9),3),a9,b0,b1)))
break
case"sr":e7.Y(a2,a1,B.c5)
b2=a2.h(0,"sy")
if(b2==null)b2=1
a0=J.ak(b2)
if(!a0.C(b2,1)&&!a0.C(b2,2))e7.l(new A.e(a1,"sy"),"PolyStar type "+A.G(b2))
if(a2.h(0,e9)!=null&&!J.p(a2.h(0,e9),1)&&!J.p(a2.h(0,e9),2)&&!J.p(a2.h(0,e9),3))e7.l(new A.e(a1,e9),f0)
b3=e7.O(a2.h(0,"pt"),new A.e(a1,"pt"),1,B.F)
a9=e7.bl(a2.h(0,"p"),new A.e(a1,"p"),2,B.u,!0)
b4=e7.O(a2.h(0,f2),new A.e(a1,f2),1,B.j)
b5=e7.O(a2.h(0,"or"),new A.e(a1,"or"),1,B.j)
b6=e7.O(a2.h(0,"os"),new A.e(a1,"os"),1,B.j)
if(a0.C(b2,1))b7=a2.h(0,"ir")!=null?e7.O(a2.h(0,"ir"),new A.e(a1,"ir"),1,B.j):$.W()
else b7=e8
if(a0.C(b2,1))b8=a2.h(0,"is")!=null?e7.O(a2.h(0,"is"),new A.e(a1,"is"),1,B.j):$.W()
else b8=e8
e7.af(12,a1)
if(!a6)B.a.n(p,new A.O(new A.bt(a0.C(b2,1),J.p(a2.h(0,e9),3),b3,a9,b4,b5,b6,b7,b8)))
break
case"rp":e7.Q=!0
e7.Y(a2,a1,B.c0)
if(!a6){if(a+1<a0.gm(f5))a0=a+2!==a0.gm(f5)||!d.b(a0.ga8(f5))||!J.p(J.I(a0.ga8(f5),"ty"),"tr")
else a0=!1
if(a0)e7.l(a1,"Repeater must follow its paints and precede the group transform")
e7.jY(a2,a1,p,o,e7.y-s)}break
case"op":e7.Q=!0
e7.Y(a2,a1,B.c_)
b9=a2.h(0,"a")==null?$.W():e7.O(a2.h(0,"a"),new A.e(a1,"a"),1,B.j)
a0=a2.h(0,"lj")
if(a0==null)c0=1
else c0=A.n(a0)?a0:e8
if(c0==null||c0<1||c0>3)e7.l(new A.e(a1,"lj"),"Offset path line join")
if(a2.h(0,f3)==null){a0=new Float32Array(A.aR(B.a8))
c1=new A.E(a0,e8,0)}else c1=e7.O(a2.h(0,f3),new A.e(a1,f3),1,B.a8)
if(!a6){a0=b9.a
if(a0!=null){if(0>=a0.length)return A.a(a0,0)
a0=a0[0]===0}else a0=!1
a0=!a0}else a0=!1
if(a0)for(a0=e7.dz(p,a1),a2=a0.length,c2=0;c2<a0.length;a0.length===a2||(0,A.a6)(a0),++c2){c3=a0[c2]
c4=c3.a
if(!(c4 instanceof A.b3))e7.l(a1,"Offset path after a non-geometry modifier")
a4=new Float32Array(512)
c5=new Float32Array(512)
c6=new Int32Array(32)
c7=new Int32Array(32)
c8=new Uint8Array(32)
c9=new Float32Array(512)
d0=new Float32Array(512)
d1=new Int32Array(32)
d2=new Int32Array(32)
c3.a=new A.cz(c4,b9,c0,c1,new A.b0(a4,c5,c6,c7,c8),new A.b0(c9,d0,d1,d2,new Uint8Array(32)))}break
case"rd":e7.Q=!0
e7.Y(a2,a1,B.cb)
if(a2.h(0,f2)==null)e7.l(new A.e(a1,f2),"Missing corner radius")
b1=e7.O(a2.h(0,f2),new A.e(a1,f2),1,B.j)
if(!a6){a0=b1.a
if(a0!=null){if(0>=a0.length)return A.a(a0,0)
a0=a0[0]===0}else a0=!1
a0=!a0}else a0=!1
if(a0)for(a0=e7.dz(p,a1),a2=a0.length,c2=0;c2<a0.length;a0.length===a2||(0,A.a6)(a0),++c2){c3=a0[c2]
c4=c3.a
if(c4 instanceof A.aJ&&c4.b)continue
a4=!0
if(c4 instanceof A.b3)if(!(c4 instanceof A.cc))a4=c4 instanceof A.aq&&c4.e.length!==0
if(a4)e7.l(a1,"Round corners after a modifier or on a changing closure")
c3.a=new A.cc(c4,b1)}break
case"tm":e7.Y(a2,a1,B.c9)
d3=a2.h(0,"m")
if(d3==null)d3=1
a0=J.ak(d3)
if(!a0.C(d3,1)&&!a0.C(d3,2))e7.l(new A.e(a1,"m"),"Trim mode")
a4=A.i([],g)
d4=new A.ce(a4,e7.O(a2.h(0,"s"),new A.e(a1,"s"),1,B.j),e7.O(a2.h(0,"e"),new A.e(a1,"e"),1,B.x),e7.O(a2.h(0,"o"),new A.e(a1,"o"),1,B.j),a0.C(d3,2),A.C(f,e))
if(!a6){d5=e7.dz(p,a1)
a0=A.a5(d5)
B.a.an(a4,new A.aw(d5,a0.i("L(1)").a(new A.j9()),a0.i("aw<1,L>")))
for(d6=0;d6<d5.length;++d6)d5[d6].a=new A.bw(d4,d6)}e7.af(1,a1)
break
case"fl":case"st":case"gf":case"gs":e7.Y(a2,a1,B.bU)
a0=J.ak(a3)
d7=a0.C(a3,"st")||a0.C(a3,"gs")
d8=a2.h(0,f4)
if(d8!=null){if(d7)e7.l(new A.e(a1,f4),"Unsupported field")
if(!A.bc(d8))e7.l(new A.e(a1,f4),"Expected boolean fillEnabled")}if(d7)e7.z=!0
d9=d7?e7.j4(a2.h(0,e9),new A.e(a1,e9)):e8
e0=a2.h(0,f2)
if(e0==null)e0=1
a4=J.ak(e0)
if(!a4.C(e0,1)&&!a4.C(e0,2))e7.l(new A.e(a1,f2),"Fill rule")
c5=a2.h(0,"lc")
if(c5==null)e1=1
else e1=A.n(c5)?c5:e8
c5=a2.h(0,"lj")
if(c5==null)e2=1
else e2=A.n(c5)?c5:e8
if(e1==null||e1<1||e1>3||e2==null||e2<1||e2>3)e7.l(a1,"Stroke cap/join")
e3=e7.jD(a2.h(0,"c"),new A.e(a1,"c"),f8)
e4=a2.h(0,"o")==null?$.aX():e7.O(e7.bi(a2.h(0,"o"),f8,a1),new A.e(a1,"o"),1,B.x)
if(!d7&&a2.h(0,"w")==null)e5=$.dg()
else e5=a2.h(0,"w")==null?$.dg():e7.O(e7.bi(a2.h(0,"w"),f8,a1),new A.e(a1,"w"),1,B.a6)
if(!a6&&!J.p(d8,!1)){e7.af(p.length+2,a1)
a4=a4.C(e0,2)
c5=a2.h(0,f3)
if(c5==null)c5=4
c5=e7.a9(c5,new A.e(a1,f3))
a0=a0.C(a3,"gf")||a0.C(a3,"gs")?e7.jp(a2,a1,f8):e8
c6=p.length
if(c6===1){if(0>=c6)return A.a(p,0)
c6=p[0]}else if(c6===0)c6=B.Q
else{c6=A.ac(p,h)
c6.$flags=1
c6=c6}c7=d7?1:0
a4=a4?2:0
B.a.n(o,new A.an(c6,e3.a,e4,e5,e3.b,c7|a4|(e1&3)<<2|(e2&3)<<4,c5,a0,d9))
if(!i)f9.i9(j.a(B.a.ga8(o)),a2)}else e7.af(2,a1)
break
case"mm":e7.Y(a2,a1,B.c2)
a0=a2.h(0,"mm")
if(a0==null)d3=1
else d3=A.n(a0)?a0:e8
if(d3==null||d3<1||d3>5)e7.l(new A.e(a1,"mm"),"Shape op mm mode "+A.G(a2.h(0,"mm")))
if(!a6&&p.length!==0){e7.af(p.length+1,a1)
e6=A.ac(new A.eQ(p,l.a(new A.ja()),m),k)
B.a.p(p)
a0=e6.length
if(a0===1){if(d3!==3)B.a.n(p,B.a.gap(e6))}else if(a0>1)B.a.n(p,new A.O(new A.ba(e6,d3)))}else e7.af(1,a1)
break
default:e7.l(new A.e(a1,"ty"),"Shape op "+A.G(a3))}}n=b==null
m=n?$.by():b
a7=new A.M(A.hr(p),A.jU(o),m)
B.a.p(p)
B.a.p(o)
if(g0===0)A.nM(a7)
else if(!i)f9.bq(a7,n?e8:a0.ga8(f5))
return a7},
jq(a,b,c,d,e){return this.fn(a,b,c,d,e,0)},
j4(a,b){var s,r,q,p,o,n,m,l,k=this
if(a==null)return null
if(!t.j.b(a))k.l(b,"Expected dash array")
s=A.i([],t.e)
for(r=t.P,q=null,p=0;o=J.z(a),p<o.gm(a);++p){n=new A.e(b,p)
o=o.h(a,p)
if(!r.b(o))k.l(new A.e(b,p),"Expected object")
k.Y(o,n,B.c8)
m=k.O(o.h(0,"v"),new A.e(n,"v"),1,B.j)
l=o.h(0,"n")
o=J.ak(l)
if(o.C(l,"o")){if(q!=null)k.l(n,"Duplicate dash offset")
q=m}else if(o.C(l,(s.length&1)===0?"d":"g"))B.a.n(s,m)
else k.l(new A.e(n,"n"),"Expected alternating dash/gap")}r=s.length
if(r===0)return null
if((r&1)===1)B.a.n(s,B.a.ga8(s))
return A.m9(s,q==null?$.W():q)},
jp(a,b,c){var s,r,q,p,o,n,m,l=this
t.P.a(a)
t.h.a(c)
s=l.aH(0,a.h(0,"g"),new A.e(b,"g"))
l.Y(s,new A.e(b,"g"),B.cc)
r=s.h(0,"p")
r=A.n(r)?r:null
if(r==null||r<=0)l.l(new A.e(new A.e(b,"g"),"p"),"Invalid gradient stop count")
q=l.kq(l.bi(s.h(0,"k"),c,b),new A.e(new A.e(b,"g"),"k"),-1,A.i([],t.n),new A.j8(l,r))
if(!J.p(a.h(0,"t"),1)&&!J.p(a.h(0,"t"),2))l.l(new A.e(b,"t"),"Gradient type")
p=l.bl(a.h(0,"s"),new A.e(b,"s"),2,B.u,!0)
o=l.bl(a.h(0,"e"),new A.e(b,"e"),2,B.u,!0)
n=J.p(a.h(0,"t"),2)
m=a.h(0,"h")==null?null:l.O(a.h(0,"h"),new A.e(b,"h"),1,B.j)
return A.mb(r,q,p,o,n,m,a.h(0,"a")==null?null:l.O(a.h(0,"a"),new A.e(b,"a"),1,B.j))},
bG(a,b,c,d,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null
t.bd.a(d)
t.hB.a(a1)
t.a5.a(a0)
if(a==null){s=f.fr
if(s!=null){r=d.length
if(r===1){if(0>=r)return A.a(d,0)
return s.bK(d[0],a2)}if(r===2){if(0>=r)return A.a(d,0)
q=d[0]
if(1>=r)return A.a(d,1)
return s.d0(q,d[1],a2)}if(r===3){if(0>=r)return A.a(d,0)
q=d[0]
if(1>=r)return A.a(d,1)
p=d[1]
if(2>=r)return A.a(d,2)
return s.d1(q,p,d[2],a2)}}if(a2){r=new Float32Array(A.aR(d))
r=new A.E(r,e,2)}else r=A.qR(d)
return r}if(a instanceof A.ct){o=a.a
n=a.c
m=a.b}else{l=f.aH(0,a,b)
f.Y(l,b,B.ak)
o=l.h(0,"a")
n=l.h(0,"x")
m=l.h(0,"k")}if(o!=null){r=J.ak(o)
r=!r.C(o,0)&&!r.C(o,1)}else r=!1
if(r)f.l(new A.e(b,"a"),"Invalid animated flag")
if(n!=null&&!J.p(n,""))f.l(new A.e(b,"x"),"Expressions")
k=new A.e(b,"k")
r=t.j.b(m)
j=!1
if(r){q=J.z(m)
if(q.gai(m)){if(!(q.ga0(m) instanceof A.cs&&t.a8.a(q.ga0(m)).a!=null))q=t.f.b(q.ga0(m))&&J.I(q.ga0(m),"t")!=null
else q=!0
j=q}}if(!J.p(o,1)&&!j){if(a1==null&&c<=3){q=f.fr
if(q==null){q=A.kd()
f.fr=q
s=q}else s=q
if(r){r=J.z(m)
if(r.gm(m)<c)f.l(k,"Expected "+c+" components")
if(c===1){r=s.bK(f.aU(r.h(m,0),k,0),a2)
return r}else if(c===2){i=f.aU(r.h(m,0),k,0)
h=f.aU(r.h(m,1),k,1)
if(r.gm(m)>2&&f.a9(r.h(m,2),k)!==a4)f.l(k,"Non-planar component")
r=s.d0(i,h,a2)
return r}else{r=s.d1(f.aU(r.h(m,0),k,0),f.aU(r.h(m,1),k,1),f.aU(r.h(m,2),k,2),a2)
return r}}else{if(c!==1)f.l(k,"Expected "+c+" components")
r=s.bK(f.aU(m,k,0),a2)
return r}}g=f.co(m,k,c,a4,a1,e,0,0)
return new A.E(g,e,a2?2:0)}if(!r||J.bz(m))f.l(k,"Expected keyframes")
return f.iJ(m,k,c,a4,a3,a1,a0,a2)},
O(a,b,c,d){return this.bG(a,b,c,d,null,null,!1,!1,0)},
bl(a,b,c,d,e){return this.bG(a,b,c,d,null,null,!1,e,0)},
kq(a,b,c,d,e){return this.bG(a,b,c,d,null,e,!1,!1,0)},
bZ(a,b,c,d,e){return this.bG(a,b,c,d,null,null,e,!1,0)},
ks(a,b,c,d,e,f){return this.bG(a,b,c,d,e,f,!1,!1,0)},
kr(a,b,c,d,e){return this.bG(a,b,c,d,null,null,!1,!1,e)},
cE(a,b,c,d){var s
A.j(c)
if(b==null)return new Float32Array(c)
if(c!==d){s=a.a
s.toString
this.l(s,"Morph topology/component count changes")}return b},
co(a,b,c,d,e,f,g,h){var s,r,q,p,o,n=this
t.hB.a(e)
if(e!=null)return e.$5(a,b,f,g,h)
if(f==null)s=new Float32Array(c)
else s=f
if(t.j.b(a)){r=J.z(a)
if(r.gm(a)<c)n.l(b,"Expected "+c+" components")
for(q=0;q<c;++q){p=g+q
o=n.aU(r.h(a,q),b,q)
s.$flags&2&&A.c(s)
if(!(p>=0&&p<s.length))return A.a(s,p)
s[p]=o}if(c===2&&r.gm(a)>2&&n.a9(r.h(a,2),b)!==d)n.l(b,"Non-planar component")}else{if(c!==1)n.l(b,"Expected "+c+" components")
r=n.aU(a,b,0)
s.$flags&2&&A.c(s)
if(!(g>=0&&g<s.length))return A.a(s,g)
s[g]=r}return s},
iJ(i4,i5,i6,i7,i8,i9,j0,j1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8=this,h9=null,i0="e",i1="Missing terminal keyframe",i2="Expected object",i3=t.j
i3.a(i4)
t.hB.a(i9)
t.a5.a(j0)
s=J.aD(i4)
r=s.ga8(i4)
if(r instanceof A.cs){if(r.c!=null&&!J.p(r.d,1))h8.l(new A.e(new A.e(i5,s.gm(i4)-1),i0),i1)}else if(t.P.b(r)&&r.h(0,i0)!=null&&!J.p(r.h(0,"h"),1))h8.l(new A.e(new A.e(i5,s.gm(i4)-1),i0),i1)
q=s.gm(i4)
p=h8.fy
if(p==null||p.length<q){o=Math.max(16,q)
p=h8.fy=new Float64Array(o)}n=h8.go
m=q*3
if(n==null||n.length<m){o=Math.max(48,m)
n=h8.go=new Int32Array(o)}for(o=s.gK(i4),l=t.P,k=0;o.v();){j=o.gD()
if(j instanceof A.cs){if(j.c!=null)++k}else if(l.b(j))k=j.h(0,i0)!=null?k+1:k}i=A.bH()
h=A.bH()
g=A.bH()
f=A.bH()
e=A.bH()
for(o=2*q,d=n.$flags|0,c=q-1,b=p.$flags|0,a=p.length,a0=q+k,a1=h8.b.d,a2=i6===2,a3=t.S,a4=t.K,a5=q,a6=h9,a7=!1,a8=0,a9=!1,b0=!0,b1=0,b2=0,b3=0;b3<s.gm(i4);++b3){b4=new A.e(i5,b3)
b5=s.h(i4,b3)
if(b5 instanceof A.cs){b6=b5.w
b7=b5.r
b8=b5.a
b9=b5.b
c0=b5.c
c1=b5.d
c2=b5.f
c3=b5.e}else{if(!l.b(b5))h8.l(b4,i2)
h8.Y(b5,b4,B.bR)
b6=b5.h(0,"to")
b7=b5.h(0,"ti")
b8=b5.h(0,"t")
b9=b5.h(0,"s")
c0=b5.h(0,i0)
c1=b5.h(0,"h")
c2=b5.h(0,"o")
c3=b5.h(0,"i")}c4=b6==null
c5=!c4
if(c5){c6=h8.hp(b6,"to",i6,b4,a6,b3*4,q)
if(c6!=null){a6=c6
a7=!0}}c7=b7==null
if(!c7){c6=h8.hp(b7,"ti",i6,b4,a6,b3*4+2,q)
if(c6!=null){a6=c6
a7=!0}}if(c4!==c7)h8.l(b4,"Incomplete spatial tangents")
c8=h8.eq(b8,b4,"t")
c4=b3===0
if(!c4){c7=b3-1
if(!(c7>=0&&c7<a))return A.a(p,c7)
c7=c8<=p[c7]}else c7=!1
if(c7)h8.l(b4,"Keyframe times must increase")
b&2&&A.c(p)
if(!(b3<a))return A.a(p,b3)
p[b3]=c8
if(c4){if(b9==null)h8.l(b4,"Missing initial keyframe value")
c9=h8.co(b9,new A.e(b4,"s"),i6,i7,i9,h9,0,0)
if(g.b!==g)A.k(A.fQ(""))
g.b=c9
if(f.b!==f)A.k(A.fQ(""))
c4=f.b=c9.length
if(a1)c7=c4>=32
else c7=!1
if(c7)c4=(c4+3&4294967292)>>>0
if(e.b!==e)A.k(A.fQ(""))
e.b=c4
c4=a0*c4
if(h.b!==h)A.k(A.fQ(""))
h.b=c4
c4=h8.h4(c4)
if(i.b!==i)A.k(A.fQ(""))
i.b=c4
c7=f.b
if(c7===f)A.k(A.x(""))
B.e.A(c4,0,c7,c9)
c4=e.b
if(c4===e)A.k(A.x(""))
c7=f.b
if(c7===f)A.k(A.x(""))
if(typeof c4!=="number")return c4.ao()
if(typeof c7!=="number")return A.R(c7)
if(c4>c7){d0=i.b
if(d0===i)A.k(A.x(""))
J.dY(d0,c7,c4,0)}}else{c4=e.b
if(c4===e)A.k(A.x(""))
if(typeof c4!=="number")return A.R(c4)
d1=b3*c4
if(b9==null){c4=i.b
if(c4===i)A.k(A.x(""))
c7=f.b
if(c7===f)A.k(A.x(""))
if(typeof c7!=="number")return A.R(c7)
J.lF(c4,d1,d1+c7,c4,a8)}else{c4=i.b
if(c4===i)A.k(A.x(""))
c7=f.b
if(c7===f)A.k(A.x(""))
h8.co(b9,new A.e(b4,"s"),i6,i7,i9,c4,d1,c7)}c4=e.b
if(c4===e)A.k(A.x(""))
c7=f.b
if(c7===f)A.k(A.x(""))
if(typeof c4!=="number")return c4.ao()
if(typeof c7!=="number")return A.R(c7)
if(c4>c7){d0=i.b
if(d0===i)A.k(A.x(""))
J.dY(d0,d1+c7,d1+c4,0)}}d2=J.p(c1,1)
d3=(d2?1:0)|8
if(c5)d3|=4
c4=e.b
if(c4===e)A.k(A.x(""))
if(typeof c4!=="number")return A.R(c4)
a8=b3*c4
if(c0!=null){d4=a5+1
d1=a5*c4
c4=i.b
if(c4===i)A.k(A.x(""))
c5=f.b
if(c5===f)A.k(A.x(""))
h8.co(c0,new A.e(b4,i0),i6,i7,i9,c4,d1,c5)
c4=e.b
if(c4===e)A.k(A.x(""))
c5=f.b
if(c5===f)A.k(A.x(""))
if(typeof c4!=="number")return c4.ao()
if(typeof c5!=="number")return A.R(c5)
if(c4>c5){c7=i.b
if(c7===i)A.k(A.x(""))
J.dY(c7,d1+c5,d1+c4,0)}B.f.j(n,q+b3,d1)
d3=(d3|2)>>>0
a8=d1
a5=d4}else{c5=Math.min(b3+1,c)
B.f.j(n,q+b3,c5*c4)}c4=o+b3
d&2&&A.c(n)
c5=n.length
if(!(c4>=0&&c4<c5))return A.a(n,c4)
n[c4]=0
if(!d2&&c2!=null&&c3!=null){if(c2 instanceof A.bl){d5=c2.a
d6=c2.b}else{if(!l.b(c2))h8.l(new A.e(b4,"o"),i2)
d5=c2.h(0,"x")
d6=c2.h(0,"y")}if(c3 instanceof A.bl){d7=c3.a
d8=c3.b}else{if(!l.b(c3))h8.l(new A.e(b4,"i"),i2)
d7=c3.h(0,"x")
d8=c3.h(0,"y")}d9=h8.cp(d5,b4)
e0=h8.cp(d6,b4)
e1=h8.cp(d7,b4)
e2=h8.cp(d8,b4)
e3=Math.max(Math.max(d9,e0),Math.max(e1,e2))
c7=!1
if(e3!==1){d0=f.b
if(d0===f)A.k(A.x(""))
if(e3!==d0)c7=!(a2&&e3===3)}if(c7)h8.l(b4,"Easing component count")
c7=!0
if(d9===1||d9===e3)if(e0===1||e0===e3)if(e1===1||e1===e3)c7=!(e2===1||e2===e3)
if(c7)h8.l(b4,"Easing component mismatch")
if(i8){c7=f.b
if(c7===f)A.k(A.x(""))}else{c7=f.b
if(c7===f)A.k(A.x(""))
c7=Math.min(A.kW(c7),1)}e4=Math.min(A.kW(c7),e3)
e5=h8.fx
if(e5==null||e5.length<e4*4){c7=Math.max(8,e4*4)
e5=h8.fx=new Float64Array(c7)}for(c7=e5.$flags|0,d0=i3.b(d8),e6=i3.b(d7),e7=i3.b(d6),e8=i3.b(d5),e9=0;e9<e4;++e9){if(e8){f0=J.z(d5)
f0=f0.h(d5,f0.gm(d5)===1?0:e9)}else f0=d5
f1=B.c.B(A.dM(f0),0,1)
if(e7){f0=J.z(d6)
f0=f0.h(d6,f0.gm(d6)===1?0:e9)}else f0=d6
A.dM(f0)
if(e6){f2=J.z(d7)
f2=f2.h(d7,f2.gm(d7)===1?0:e9)}else f2=d7
f3=B.c.B(A.dM(f2),0,1)
if(d0){f2=J.z(d8)
f2=f2.h(d8,f2.gm(d8)===1?0:e9)}else f2=d8
A.dM(f2)
f4=e9*4
c7&2&&A.c(e5)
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
if(f1!==f0||f3!==f2)d3=(d3&4294967287)>>>0}if((d3&8)===0){if(e4>1){c7=e5.length
e9=1
for(;;){if(!(e9<e4)){f7=!0
break}f4=e9*4
if(!(f4<c7))return A.a(e5,f4)
d0=e5[f4]
if(0>=c7)return A.a(e5,0)
e6=!0
if(d0===e5[0]){d0=f4+1
if(!(d0<c7))return A.a(e5,d0)
d0=e5[d0]
if(1>=c7)return A.a(e5,1)
if(d0===e5[1]){d0=f4+2
if(!(d0<c7))return A.a(e5,d0)
d0=e5[d0]
if(2>=c7)return A.a(e5,2)
if(d0===e5[2]){d0=f4+3
if(!(d0<c7))return A.a(e5,d0)
d0=e5[d0]
if(3>=c7)return A.a(e5,3)
d0=d0!==e5[3]}else d0=e6}else d0=e6}else d0=e6
if(d0){f7=!1
break}++e9}if(f7)e4=1}for(c7=e5.length,e9=0;e9<e4;++e9){d0=e9*4
e6=d0+1
if(!(e6<c7))return A.a(e5,e6)
f8=e5[e6]
d0+=3
if(!(d0<c7))return A.a(e5,d0)
f9=e5[d0]
if(!isFinite(f8)||Math.abs(f8)>1e15||!isFinite(f9)||Math.abs(f9)>1e15)b0=!1}g0=h8.dx
if(g0==null){d0=new Float64Array(64)
g0=h8.dx=new A.hm(new A.e3(d0),A.C(a3,a4),new DataView(new ArrayBuffer(8)))}if(e4===1){if(0>=c7)return A.a(e5,0)
d0=e5[0]
if(1>=c7)return A.a(e5,1)
e6=e5[1]
if(2>=c7)return A.a(e5,2)
e7=e5[2]
if(3>=c7)return A.a(e5,3)
g1=g0.i3(d0,e6,e7,e5[3])}else g1=g0.hs(e5,e4*4)
n[c4]=g1
d3=(d3|e4<<4)>>>0
if(e4>b1)b1=e4
if(g1>b2)b2=g1
a9=!0}}if(!(b3<c5))return A.a(n,b3)
n[b3]=d3}if(q===1){i3=g.a3()
return new A.E(i3,h9,j1?2:0)}if(!a7){g2=j0==null?h9:j0.$0()
if(g2==null)g2=!0
for(i3=n.length,g3=!1,b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
d&2&&A.c(n)
n[b3]=(s&4294967291)>>>0
if(b3<c&&(n[b3]&1)===0){g4=!1
if(g2){s=e.b
if(s===e)A.k(A.x(""))
if(typeof s!=="number")return A.R(s)
g5=b3*s
s=q+b3
if(!(s<i3))return A.a(n,s)
g6=n[s]
g7=0
for(;;){s=f.b
if(s===f)A.k(A.x(""))
if(typeof s!=="number")return A.R(s)
if(!(g7<s)){g4=!0
break}s=i.b
if(s===i)A.k(A.x(""))
s=J.I(s,g5+g7)
l=i.b
if(l===i)A.k(A.x(""))
if(s!==J.I(l,g6+g7))break;++g7}}if(g4)n[b3]=(n[b3]|1)>>>0
else g3=!0}}if(!g3){for(b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
d&2&&A.c(n)
n[b3]=s&15
s=o+b3
if(!(s>=0&&s<i3))return A.a(n,s)
n[s]=0}a9=!1
b0=!0
b1=0
b2=0}a6=h9}g8=k===0&&b1<16&&B.b.J(b2,2)<8388608
if(g8){for(i3=n.length,b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
l=o+b3
if(!(l>=0&&l<i3))return A.a(n,l)
l=B.b.J(n[l],2)
d&2&&A.c(n)
n[b3]=(s&255|l<<8)>>>0}g9=q}else g9=m
h0=a9?h8.dx.a:$.hO()
h1=h8.dy
if(h1==null)h1=h8.dy=A.nO(h0)
h2=h1.hu(p,q)
i3=h.a3()
if(typeof i3!=="number")return i3.b7()
h3=i3>=512
if(h3)h4=0
else{i3=i.a3()
s=h.a3()
if(a1){o=f.a3()
if(typeof o!=="number")return o.b7()
o=o>=32}else o=!1
h4=h1.hv(i3,s,o)}h5=h1.hr(n,g9)
h6=a6!=null?h1.ht(a6,q*4):-1
h7=A.lR(i.a3(),0,h.a3())
i3=h3?h1.i8(i.a3()):h1.a
s=f.a3()
s=A.i7(i3,g8,q,b0,h5,a1,e.a3(),h6,h2,h.a3(),h4,h7,s)
i3=a1?1:0
return new A.E(h9,s,i3|(j1?2:0))},
hp(a,b,c,d,e,f,g){var s,r,q,p,o,n,m=this
if(!t.j.b(a)||J.a3(a)<2)m.l(new A.e(d,b),"Invalid spatial tangent")
if(c!==2&&J.po(a,new A.jk()))m.l(new A.e(d,b),"Spatial tangent on non-position")
s=J.z(a)
r=m.c4(s.h(a,0),d)
q=m.c4(s.h(a,1),d)
if(r===0&&q===0)return null
if(e==null){p=g*4
o=m.k1
if(o==null||o.length<p){s=Math.max(64,p)
o=new Float32Array(s)
m.k1=o}else B.e.ar(o,0,p,0)}else o=e
o.$flags&2&&A.c(o)
s=o.length
if(!(f<s))return A.a(o,f)
o[f]=r
n=f+1
if(!(n<s))return A.a(o,n)
o[n]=q
return o},
cp(a,b){var s,r
if(!t.j.b(a)){this.a9(a,b)
return 1}for(s=J.aD(a),r=s.gK(a);r.v();)this.a9(r.gD(),b)
return s.gm(a)},
si2(a){this.ay=t.aG.a(a)},
si7(a){this.ch=t.e7.a(a)}}
A.jl.prototype={
$1(a){var s,r,q
t.C.a(a)
s=a.k2
if(s===$){if(a.as===0){r=a.f
r=r==null?null:r.gei()
q=r===!0}else q=!0
a.k2!==$&&A.aW()
s=a.k2=q}return s},
$S:17}
A.jm.prototype={
$1(a){var s=this
return t.C.a(a).c6(s.a,s.b,s.d,s.c)},
$S:17}
A.jh.prototype={
$4(a,b,c,d){var s,r,q,p,o="3D transform"
t.bd.a(d)
if(a==null)return
s=new A.e(this.b,b)
r=this.a
q=r.O(a,s,c,d).a
if(q==null)r.l(s,o)
for(p=0;p<q.length;++p)if(q[p]!==0)r.l(s,o)},
$S:30}
A.j6.prototype={
$2$dimensions(a,b){var s,r,q,p,o=this,n=new A.e(new A.e(o.b,"ef"),a),m=o.a,l=m.aH(0,J.I(o.c,a),n)
m.Y(l,n,B.J)
s=l.h(0,"ty")
r=o.d
if(!(a>=0&&a<r.length))return A.a(r,a)
q=J.ak(s)
if(!q.C(s,r[a]))p=o.e&&a===0&&q.C(s,3)
else p=!0
if(!p||l.h(0,"v")==null)m.l(n,"Invalid effect parameter")
return m.O(l.h(0,"v"),new A.e(n,"v"),b,A.i([],t.n))},
$1(a){return this.$2$dimensions(a,1)},
$S:31}
A.j7.prototype={
$2(a,b){var s,r=this.b.$1(a)
if(r.a!=null){s=r.k(0)
if(0>=s.length)return A.a(s,0)
s=s[0]!==b}else s=!0
if(s)this.a.l(new A.e(new A.e(new A.e(this.c,"ef"),a),"v"),"Unsupported effect parameter value")},
$S:7}
A.j4.prototype={
$1(a){return J.p(J.I(a,"ind"),this.a)},
$S:8}
A.j5.prototype={
$1(a){return J.p(J.I(a,"ind"),this.a)},
$S:8}
A.jb.prototype={
$2(a,b){var s=this.a,r=this.c,q=s.O(this.b.h(0,a),new A.e(r,a),1,A.i([b],t.n))
if(q.a==null)s.l(new A.e(r,a),"Animated Inner Shadow")
s=q.k(0)
if(0>=s.length)return A.a(s,0)
return s[0]},
$S:34}
A.je.prototype={
$5(c0,c1,c2,c3,c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this,b6="Number exceeds float32 range",b7="Invalid path topology",b8=t.j,b9=!1
if(b8.b(c0)){s=J.z(c0)
if(s.gm(c0)===1)b9=s.ga0(c0) instanceof A.cr||t.f.b(s.ga0(c0))}if(b9)c0=J.lD(c0)
b9=c0 instanceof A.cr
if(b9){r=c0.a
q=c0.b
p=c0.c
o=c0.d}else{s=b5.b
n=s.aH(0,c0,c1)
s.Y(n,c1,B.bP)
r=n.h(0,"c")
q=n.h(0,"v")
p=n.h(0,"i")
o=n.h(0,"o")}if(!A.bc(r))b5.b.l(new A.e(c1,"c"),"Expected closed flag")
s=b5.a
m=s.b
if(m==null){s.b=r
m=r}if(r!==m)s.c=!0
m=c1.a
l=m==null?null:m.b
if(A.n(l))m=s.c||s.a!=null
else m=!1
if(m){m=b5.c
k=m instanceof A.ct?b8.a(m.b):b8.a(J.I(m,"k"))
j=s.a
if(j==null){m=J.a3(k)*2
i=s.a=new Uint8Array(m)
s=s.b
s.toString
h=s?1:2
for(g=0;g<l;++g){s=g*2
if(!(s<m))return A.a(i,s)
i[s]=h}if(c1.b==="e"){s=l*2
if(!(s>=0&&s<m))return A.a(i,s)
i[s]=h}j=i}s=c1.b==="e"?1:0
s=l*2+s
m=r?1:2
j.$flags&2&&A.c(j)
if(!(s>=0&&s<j.length))return A.a(j,s)
j[s]=m}if(b9&&c0.z>=0){f=c0.z
b8=b5.b
e=b8.cE(c1,c2,f*6,c4)
b9=c0.e
b9.toString
s=c0.r
s.toString
d=c0.x
c=c0.f
b=c0.w
a=c0.y
for(m=b9.length,a0=s.length,a1=d.length,a2=0;a2<f;++a2){a3=a2*2
a4=c3+a2*6
a5=c+a3
if(!(a5<m))return A.a(b9,a5)
a6=b9[a5];++a5
if(!(a5<m))return A.a(b9,a5)
a7=b9[a5]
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
if(!isFinite(a6)||!isFinite(a7)||!isFinite(a8)||!isFinite(a9)||!isFinite(b0)||!isFinite(b1))b8.l(c1,b6)
e.$flags&2&&A.c(e)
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
e[b2]=b1}return e}if(q instanceof A.aI&&p instanceof A.aI&&o instanceof A.aI){f=q.c
if(f!==p.c||f!==o.c)b5.b.l(c1,b7)
b8=b5.b
e=b8.cE(c1,c2,f*6,c4)
b3=q.a
b4=p.a
d=o.a
c=q.b
b=p.b
a=o.b
for(b9=b3.length,s=b4.length,m=d.length,a2=0;a2<f;++a2){a3=a2*2
a4=c3+a2*6
a0=c+a3
if(!(a0<b9))return A.a(b3,a0)
a6=b3[a0];++a0
if(!(a0<b9))return A.a(b3,a0)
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
if(!isFinite(a6)||!isFinite(a7)||!isFinite(a8)||!isFinite(a9)||!isFinite(b0)||!isFinite(b1))b8.l(c1,b6)
e.$flags&2&&A.c(e)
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
e[a1]=b1}return e}b9=!0
if(b8.b(q))if(b8.b(p))if(b8.b(o)){b8=J.z(q)
b8=b8.gm(q)!==J.a3(p)||b8.gm(q)!==J.a3(o)}else b8=b9
else b8=b9
else b8=b9
if(b8)b5.b.l(c1,b7)
b8=J.z(q)
b9=b5.b
e=b9.cE(c1,c2,b8.gm(q)*6,c4)
for(a2=0;a2<b8.gm(q);++a2){a4=c3+a2*6
b9.dV(b8.h(q,a2),c1,e,a4)
b9.dV(J.I(p,a2),c1,e,a4+2)
b9.dV(J.I(o,a2),c1,e,a4+4)}return e},
$S:18}
A.jd.prototype={
$0(){return!this.a.c},
$S:36}
A.jf.prototype={
$1(a){return this.a.c4(a,this.b)},
$S:19}
A.jc.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j=this,i=t.u
for(s=J.be(i.a(a)),r=j.a,q=j.c,p=j.b,o=j.d,n=t.t,m=t.o,l=t.j;s.v();){k=s.gD()
if(!p.n(0,k))continue
r.af(1,q)
if(k instanceof A.O)B.a.n(o,k)
if(k instanceof A.M){k=k.a
j.$1(l.b(k)?i.a(k):A.i([n.a(k)],m))}}},
$S:20}
A.jg.prototype={
$0(){return this.a.bZ(this.b,this.c,3,B.q,!0)},
$S:39}
A.j9.prototype={
$1(a){return t.kx.a(a).a},
$S:40}
A.ja.prototype={
$1(a){t.t.a(a)
return!(a instanceof A.M)||a.gla()},
$S:2}
A.jj.prototype={
$1(a){var s,r,q,p,o
t.u.a(a)
for(s=this.a,r=0;r<a.length;++r){q=a[r]
if(q instanceof A.O){p=q.a
while(p instanceof A.O)p=p.a
B.a.j(a,r,p)
q=p}o=s.b
if(o===s)A.k(A.x(""))
o.$1(q)}},
$S:20}
A.ji.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.t.a(a)
A:{s=a instanceof A.M
r=s?a:null
if(s){s=r.d
if((s&64)!==0)return
r.d=s|64
s=h.b
r.eD(s.a3())
q=r.b
p=t.p
o=t.j.b(q)
n=t.R
m=0
for(;;){if(!(m<(o?J.a3(q):1)))break
l=o?J.I(n.a(q),m):p.a(q)
if(l instanceof A.an){k=s.b
if(k===s)A.k(A.x(""))
l.eD(k)}else if(l instanceof A.M){k=s.b
if(k===s)A.k(A.x(""))
k.$1(l)}else if(l instanceof A.bI){k=s.b
if(k===s)A.k(A.x(""))
k.$1(l.a)}++m}break A}s=a instanceof A.ba
j=s?a:null
if(s){s=h.a
q=s.a
if((q==null?s.a=new A.b4(t.gF):q).n(0,j))h.c.$1(j.a)
break A}s=a instanceof A.bw
i=s?a:null
if(s){s=h.a
q=s.a
s=q==null?s.a=new A.b4(t.gF):q
q=i.a
if(s.n(0,q))h.c.$1(q.a)}}},
$S:42}
A.j8.prototype={
$5(a,b,c,d,e){var s,r,q,p,o,n,m=this
if(t.j.b(a)){s=J.z(a)
r=m.b*4
s=s.gm(a)<r||(s.gm(a)-r&1)===1}else s=!0
if(s)m.a.l(b,"Invalid gradient stops")
s=m.a
r=J.z(a)
q=s.cE(b,c,r.gm(a),e)
for(p=0;p<r.gm(a);++p){o=d+p
n=s.aU(r.h(a,p),b,p)
q.$flags&2&&A.c(q)
if(!(o>=0&&o<q.length))return A.a(q,o)
q[o]=n}A.or(q,d,m.b)
return q},
$S:18}
A.jk.prototype={
$1(a){return!J.p(a,0)},
$S:8}
A.jq.prototype={
dU(a,b,c,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
t.ez.a(a0)
t.ja.a(a1)
s=t.P
if(s.b(a)){r=a.h(0,"x")
if(typeof r=="string"&&r.length!==0){if(a2){q=$.mO()
q=q.b.test(r)}else q=!1
if(q)return
for(q=a0.length,p=c,o=0;o<q;++o){n=a0[o]
p=A.n(n)?new A.e(p,n):new A.e(p,A.H(n))}if(d.k5(a,r,b,p,a1==null?new A.b4(t.gF):a1))return}for(q=a.gav(),q=q.gK(q),m=d.a.b.e===B.t,l=t.j,k=t.jv;q.v();){j=q.gD()
if(j!=="k")i=m&&a0.length===0&&B.al.ae(0,j)
else i=!0
if(i)continue
h=a.h(0,j)
if(!s.b(h))i=!l.b(h)||k.b(h)
else i=!1
if(i)continue
B.a.n(a0,j)
d.dU(h,b,c,a0,a1,j==="ks"&&J.p(a.h(0,"ty"),"sh"))
if(0>=a0.length)return A.a(a0,-1)
a0.pop()}}else{q=t.j
if(q.b(a)&&!t.jv.b(a)){g=a0.length===1&&B.a.gap(a0)==="ef"
f=d.a.b.e===B.t&&g
for(m=J.z(a),l=t.jv,e=0;e<m.gm(a);++e){h=m.h(a,e)
k=!1
if(g)if(s.b(h))k=J.p(h.h(0,"en"),0)||J.p(h.h(0,"en"),!1)
if(k)continue
if(f&&s.b(h)&&A.n(h.h(0,"ty"))&&A.oq(h)==null)continue
if(!s.b(h))k=!q.b(h)||l.b(h)
else k=!1
if(k)continue
B.a.n(a0,e)
d.hm(h,b,c,a0,a1)
if(0>=a0.length)return A.a(a0,-1)
a0.pop()}}}},
kA(a,b,c,d){return this.dU(a,b,c,d,null,!1)},
hm(a,b,c,d,e){return this.dU(a,b,c,d,e,!1)},
k5(a,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=null
t.P.a(a)
t.in.a(a3)
if(!a3.n(0,a))c.a.l(a2,"Cyclic expression reference")
try{i=$.pg()
if(i.b.test(a0)){a.M(0,"x")
return!0}s=new A.e(a2,"x")
r=$.pe().hZ(a0)
if(r==null)c.a.l(s,"Unsupported expression syntax")
q=a1
p=null
i=$.mP()
h=r.b
if(1>=h.length)return A.a(h,1)
h=h[1]
h.toString
h=i.hq(0,h)
h=new A.dy(h.a,h.b,h.c)
i=t.j
g=t.lu
f=c.a
while(h.v()){e=h.d
o=e==null?g.a(e):e
d=o.b
if(1>=d.length)return A.a(d,1)
d=d[1]
d.toString
n=d
d=$.pf()
m=d.b.test(n)?B.C.c0('"'+n+'"',b):n
p=c.dR(q,"nm",A.H(m))
if(p==null)f.l(s,"Missing/ambiguous content reference")
q=i.a(i.b(p.h(0,"it"))?p.h(0,"it"):B.P)}l=null
i=r.b
if(2>=i.length)return A.a(i,2)
switch(i[2]){case"transform.scale":i=c.dR(q,"ty","tr")
l=i==null?b:i.h(0,"s")
break
case"transform.rotation":i=c.dR(q,"ty","tr")
l=i==null?b:i.h(0,"r")
break
default:i=p
l=i==null?b:i.h(0,"o")
break}k=l
j=f.aH(0,k,s)
if(j===a){a.M(0,"x")
return!0}c.hm(j,a1,s,A.i([],t.G),a3)
a.p(0)
a.an(0,j)
return!1}finally{a3.M(0,a)}},
dR(a,b,c){var s,r,q,p
for(s=J.be(a),r=t.P,q=null;s.v();){p=s.gD()
if(!r.b(p)||!J.p(p.h(0,b),c))continue
if(q!=null)return null
q=p}return q}}
A.kc.prototype={
eE(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(a instanceof A.ct)return h.a.dC(a,b)
m=h.a
s=m.aH(0,a,b)
l=h.d
k=l.h(0,s)
if(k!=null)return k
j=s.h(0,"x")
r=typeof j=="string"?$.mO().hZ(j):null
if(r==null){m=m.dC(s,b)
l.j(0,s,m)
return m}q=new A.e(b,"x")
m.Y(s,b,B.ak)
if(s.h(0,"a")!=null&&!J.p(s.h(0,"a"),0)&&!J.p(s.h(0,"a"),1))m.l(new A.e(b,"a"),"Invalid animated flag")
i=h.e
if(!i.n(0,s))m.l(q,"Cyclic path reference")
try{p=null
o=null
n=h.kj(r,q)
p=n.a
o=n.b
m=h.eE(p,o)
l.j(0,s,m)
return m}finally{i.M(0,s)}},
kj(a,b){var s,r,q,p,o,n,m,l,k,j=this,i=a.b
if(1>=i.length)return A.a(i,1)
s=i[1]
s.toString
r=j.fB(j.b,s,j.c,b,"layer")
q=r.a
if(!J.p(q.h(0,"ty"),4))j.a.l(b,"VectorPath reference needs a shape layer")
p=q.h(0,"shapes")
o=new A.e(r.b,"shapes")
s=$.mP()
if(2>=i.length)return A.a(i,2)
i=i[2]
i.toString
i=s.hq(0,i)
i=new A.dy(i.a,i.b,i.c)
s=t.lu
while(i.v()){n=i.d
m=(n==null?s.a(n):n).b
if(1>=m.length)return A.a(m,1)
m=m[1]
m.toString
l=j.fB(p,m,o,b,"content")
q=l.a
o=l.b
p=J.p(q.h(0,"ty"),"gr")?q.h(0,"it"):null
if(p!=null)o=new A.e(o,"it")}k=q.h(0,"ks")
if(!J.p(q.h(0,"ty"),"sh")||!t.P.b(k))j.a.l(b,"VectorPath reference needs a B\xe9zier path")
return new A.w(k,new A.e(o,"ks"))},
fB(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(t.j.b(a)){for(s=J.z(a),r=t.P,q=this.a,p="Ambiguous "+e+" reference: "+b,o=null,n=0,m=0;m<s.gm(a);++m){l=s.h(a,m)
if(r.b(l)&&J.p(l.h(0,"nm"),b)){if(o!=null)q.l(d,p)
n=m
o=l}}if(o!=null)return new A.w(o,new A.e(c,n))}this.a.l(d,"Missing "+e+" reference: "+b)}}
A.jr.prototype={
l6(a){var s,r,q,p,o,n,m=this,l=m.db,k=l.length,j=k-1
if(0>=k)return A.a(l,0)
if(!(a<l[0])){if(!(j>=0))return A.a(l,j)
s=a>=l[j]}else s=!0
if(s)return-1
r=m.fr
if(r<j&&a>=l[r]&&a<l[r+1])return r
s=r+1
q=!1
if(s<j)if(a>=l[s]){q=r+2
if(!(q<k))return A.a(l,q)
q=a<l[q]}if(q)return m.fr=s
p=j-1
for(o=0;o<=p;){n=o+p>>>1
if(!(n<k))return A.a(l,n)
if(a<l[n])p=n-1
else{o=n+1
if(!(o<k))return A.a(l,o)
if(!(a>=l[o]))return m.fr=n}}return-1},
cq(b6,b7,b8,b9,c0,c1,c2,c3,c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1=this,b2=c4.b,b3=c4.c,b4=b6*6,b5=b2.length
if(!(b6>=0&&b6<b5))return A.a(b2,b6)
if(b2[b6]===b3)return b4
s=b1.b
if(!(b6<s.length))return A.a(s,b6)
r=s[b6]
s=r<0
if(!s){if(!(r>=0&&r<b5))return A.a(b2,r)
b5=b2[r]===b3}else b5=!0
if(b5){q=c4.a
if(s){p=c3
o=c2
n=c1
m=c0
l=b9
k=b8}else{j=r*6
b5=q.length
if(!(j>=0&&j<b5))return A.a(q,j)
k=q[j]
s=j+1
if(!(s<b5))return A.a(q,s)
l=q[s]
s=j+2
if(!(s<b5))return A.a(q,s)
m=q[s]
s=j+3
if(!(s<b5))return A.a(q,s)
n=q[s]
s=j+4
if(!(s<b5))return A.a(q,s)
o=q[s]
s=j+5
if(!(s<b5))return A.a(q,s)
p=q[s]}b5=b1.c
if(!(b6<b5.length))return A.a(b5,b6)
i=b5[b6]
h=i>>>3
if((i&1)!==0){b5=b1.d
s=h+4
g=h+5
f=b4+1
e=b4+2
d=b4+3
c=b4+4
b=b4+5
a=q.$flags|0
a0=b5.length
if((i&4)!==0){if(!(s<a0))return A.a(b5,s)
a1=b5[s]
if(!(g<a0))return A.a(b5,g)
a2=b5[g]
a&2&&A.c(q)
b5=q.length
if(!(b4>=0&&b4<b5))return A.a(q,b4)
q[b4]=k
if(!(f>=0&&f<b5))return A.a(q,f)
q[f]=l
if(!(e>=0&&e<b5))return A.a(q,e)
q[e]=m
if(!(d>=0&&d<b5))return A.a(q,d)
q[d]=n
if(!(c>=0&&c<b5))return A.a(q,c)
q[c]=o+k*a1+m*a2
if(!(b>=0&&b<b5))return A.a(q,b)
q[b]=p+l*a1+n*a2}else{if(!(h<a0))return A.a(b5,h)
a3=b5[h]
a4=h+1
if(!(a4<a0))return A.a(b5,a4)
a5=b5[a4]
a4=h+2
if(!(a4<a0))return A.a(b5,a4)
a6=b5[a4]
a4=h+3
if(!(a4<a0))return A.a(b5,a4)
a7=b5[a4]
if(!(s<a0))return A.a(b5,s)
a8=b5[s]
if(!(g<a0))return A.a(b5,g)
a9=b5[g]
a&2&&A.c(q)
a=q.length
if(!(b4>=0&&b4<a))return A.a(q,b4)
q[b4]=k*a3+m*a5
if(!(f>=0&&f<a))return A.a(q,f)
q[f]=l*a3+n*a5
if(!(e>=0&&e<a))return A.a(q,e)
q[e]=k*a6+m*a7
if(!(d>=0&&d<a))return A.a(q,d)
q[d]=l*a6+n*a7
if(!(c>=0&&c<a))return A.a(q,c)
q[c]=k*a8+m*a9+o
if(!(b>=0&&b<a))return A.a(q,b)
q[b]=l*a8+n*a9+p}}else{if(h===0)b0=b7
else{b5=b1.f
s=h*2
g=b5.length
if(!(s<g))return A.a(b5,s)
f=b5[s];++s
if(!(s<g))return A.a(b5,s)
b0=b7*f+b5[s]}b5=b1.e
if(!(b6<b5.length))return A.a(b5,b6)
b5=b5[b6]
b5.toString
A.bL(b5,b0,k,l,m,n,o,p,q,b4)}b2.$flags&2&&A.c(b2)
b2[b6]=b3
return b4}return b1.k0(b6,b7,b8,b9,c0,c1,c2,c3,b2,c4.a,b3,!1)},
k0(c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=this,c7=d6.length
if(!(c8>=0&&c8<c7))return A.a(d6,c8)
if(d6[c8]===d8)return c8*6
for(s=d6.$flags|0,r=c6.b,q=r.length,p=c8,o=-1;;o=p,p=n){if(!(p>=0&&p<q))return A.a(r,p)
n=r[p]
if(n>=0){if(!(n>=0&&n<c7))return A.a(d6,n)
m=d6[n]===d8}else m=!0
if(m)break
s&2&&A.c(d6)
if(!(p<c7))return A.a(d6,p)
d6[p]=~o>>>0}for(m=c6.e,l=m.length,k=c6.f,j=k.length,i=c6.c,h=i.length,g=c6.d,f=g.length,e=d7.length,d=d7.$flags|0;;p=o,o=c5){c=p*6
if(!(p>=0&&p<q))return A.a(r,p)
b=r[p]
if(b<0){a=d5
a0=d4
a1=d3
a2=d2
a3=d1
a4=d0}else{a5=b*6
if(!(a5>=0&&a5<e))return A.a(d7,a5)
a4=d7[a5]
a6=a5+1
if(!(a6<e))return A.a(d7,a6)
a3=d7[a6]
a6=a5+2
if(!(a6<e))return A.a(d7,a6)
a2=d7[a6]
a6=a5+3
if(!(a6<e))return A.a(d7,a6)
a1=d7[a6]
a6=a5+4
if(!(a6<e))return A.a(d7,a6)
a0=d7[a6]
a6=a5+5
if(!(a6<e))return A.a(d7,a6)
a=d7[a6]}if(!(p<h))return A.a(i,p)
a7=i[p]
a8=a7>>>3
if((a7&1)!==0){a6=a8+4
a9=a8+5
b0=c+1
b1=c+2
b2=c+3
b3=c+4
b4=c+5
if((a7&4)!==0){if(!(a6<f))return A.a(g,a6)
b5=g[a6]
if(!(a9<f))return A.a(g,a9)
b6=g[a9]
d&2&&A.c(d7)
if(!(c>=0&&c<e))return A.a(d7,c)
d7[c]=a4
if(!(b0>=0&&b0<e))return A.a(d7,b0)
d7[b0]=a3
if(!(b1>=0&&b1<e))return A.a(d7,b1)
d7[b1]=a2
if(!(b2>=0&&b2<e))return A.a(d7,b2)
d7[b2]=a1
if(!(b3>=0&&b3<e))return A.a(d7,b3)
d7[b3]=a0+a4*b5+a2*b6
if(!(b4>=0&&b4<e))return A.a(d7,b4)
d7[b4]=a+a3*b5+a1*b6}else{if(!(a8<f))return A.a(g,a8)
b7=g[a8]
b8=a8+1
if(!(b8<f))return A.a(g,b8)
b9=g[b8]
b8=a8+2
if(!(b8<f))return A.a(g,b8)
c0=g[b8]
b8=a8+3
if(!(b8<f))return A.a(g,b8)
c1=g[b8]
if(!(a6<f))return A.a(g,a6)
c2=g[a6]
if(!(a9<f))return A.a(g,a9)
c3=g[a9]
d&2&&A.c(d7)
if(!(c>=0&&c<e))return A.a(d7,c)
d7[c]=a4*b7+a2*b9
if(!(b0>=0&&b0<e))return A.a(d7,b0)
d7[b0]=a3*b7+a1*b9
if(!(b1>=0&&b1<e))return A.a(d7,b1)
d7[b1]=a4*c0+a2*c1
if(!(b2>=0&&b2<e))return A.a(d7,b2)
d7[b2]=a3*c0+a1*c1
if(!(b3>=0&&b3<e))return A.a(d7,b3)
d7[b3]=a4*c2+a2*c3+a0
if(!(b4>=0&&b4<e))return A.a(d7,b4)
d7[b4]=a3*c2+a1*c3+a}}else{if(a8===0)c4=c9
else{a6=a8*2
if(!(a6<j))return A.a(k,a6)
a9=k[a6];++a6
if(!(a6<j))return A.a(k,a6)
c4=c9*a9+k[a6]}if(!(p<l))return A.a(m,p)
a6=m[p]
a6.toString
A.bL(a6,c4,a4,a3,a2,a1,a0,a,d7,c)}s&2&&A.c(d6)
if(!(p<c7))return A.a(d6,p)
d6[p]=d8
if(p===c8)return c
if(!(o>=0&&o<c7))return A.a(d6,o)
c5=~d6[o]>>>0}}}
A.jw.prototype={
$2(a,b){var s,r,q,p,o,n,m
if(Math.abs(a-1)<1e-12&&Math.abs(b)<1e-12)return 0
s=this.a
r=s.r
q=r>>>1
if(q>=65535)return-1
p=s.f
o=p.length
if(r+2>o){n=new Float64Array(o*2)
B.h.A(n,0,r,p)
s.f=n
r=n}else r=p
p=s.r
m=s.r=p+1
r.$flags&2&&A.c(r)
o=r.length
if(!(p<o))return A.a(r,p)
r[p]=a
s.r=m+1
if(!(m<o))return A.a(r,m)
r[m]=b
return q},
$S:43}
A.jy.prototype={
$3(a,b,c){var s,r,q,p=this.a,o=p.c++,n=p.a
if(o===n.length){s=o*2
r=new Int32Array(s)
B.f.A(r,0,o,n)
p.a=r
q=new Uint32Array(s)
B.k.A(q,0,o,p.b)
p.b=q}n=p.a
n.$flags&2&&A.c(n)
if(!(o<n.length))return A.a(n,o)
n[o]=a
p=p.b
p.$flags&2&&A.c(p)
if(!(o<p.length))return A.a(p,o)
p[o]=b
B.a.n(this.b,c)
return o},
$S:44}
A.jx.prototype={
$8(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m,l=Math.abs(c-1)<1e-12
if(l&&Math.abs(d)<1e-12&&Math.abs(e)<1e-12&&Math.abs(f-1)<1e-12&&Math.abs(g)<1e-12&&Math.abs(h)<1e-12)return a
s=l&&Math.abs(d)<1e-12&&Math.abs(e)<1e-12&&Math.abs(f-1)<1e-12
r=b?3:1
if(s)r|=4
l=this.a
q=l.e
p=q+6
l.e=p
o=l.d
if(p>o.length){n=Math.max(48,q*2)
m=new Float64Array(n)
B.h.A(m,0,q,o)
l.d=m
l=m}else l=o
l.$flags&2&&A.c(l)
o=l.length
if(!(q<o))return A.a(l,q)
l[q]=c
n=q+1
if(!(n<o))return A.a(l,n)
l[n]=d
n=q+2
if(!(n<o))return A.a(l,n)
l[n]=e
n=q+3
if(!(n<o))return A.a(l,n)
l[n]=f
n=q+4
if(!(n<o))return A.a(l,n)
l[n]=g
n=q+5
if(!(n<o))return A.a(l,n)
l[n]=h
return this.b.$3(a,(q<<3|r)>>>0,null)},
$S:45}
A.jv.prototype={
$3(a,b,c){return this.a.$3(a,c<<3>>>0,b)},
$S:46}
A.jF.prototype={
$2(a,b){A.bL(a,0,1,0,0,1,0,0,b,0)},
$S:47}
A.jE.prototype={
$5(a,b,c,d,e){var s,r,q=this.a,p=q.w++,o=p*4,n=q.x
if(o===n.length){s=Math.max(32,o*2)
r=new Int32Array(s)
B.f.A(r,0,o,n)
q.x=r
q=r}else q=n
q.$flags&2&&A.c(q)
n=q.length
if(!(o>=0&&o<n))return A.a(q,o)
q[o]=b
s=o+1
if(!(s<n))return A.a(q,s)
q[s]=c
s=o+2
if(!(s<n))return A.a(q,s)
q[s]=d
s=o+3
if(!(s<n))return A.a(q,s)
q[s]=(e<<3|a)>>>0
return p},
$S:48}
A.jG.prototype={
$2(a,b){var s=this.a.x,r=a*4+1
s.$flags&2&&A.c(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=b},
$S:7}
A.jz.prototype={
$8(d4,d5,d6,d7,d8,d9,e0,e1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2=this,d3={}
d3.a=null
s=A.i([],t.k)
if(d5!==-1){r=d2.a.b
if(!(d5>=0&&d5<r.length))return A.a(r,d5)
q=(r[d5]&2)!==0}else q=!0
r=d2.a
p=d2.b
o=new A.jD(r,p)
n=d2.c
m=d2.d
l=d2.e
k=new A.jC(d3,r,d5,s,q,m,p,new A.jA(n,m,o,l,d7))
p=d2.r
j=d2.x
i=new A.jB(r,d2.f,p,m,n,o,l,d7,d2.w,j)
h=d4.x
for(g=h.length-1,n=d2.ay,m=d2.ch,l=d2.CW,f=e0<16,e=d2.at,d=d2.Q,c=d2.as,b=e0+1,a=e0<<1,a0=d2.ax,a1=d2.y,a2=d2.z;g>=0;--g){if(!(g<h.length))return A.a(h,g)
a3=h[g]
a4=!0
if(!a3.e)if(!a3.cy)a4=!(a3.b!=null||a3.f!=null||a3.r!=null)
if(a4)continue
a5=!1
if(a3.cx==null)if(!a3.geg()){if(a3.as===0)if(a3.at==null)if(a3.ax==null)if(a3.ay==null)if(a3.ch==null){a4=a3.b
a4=a4==null?null:a4.gi1()
a4=a4!==!0}else a4=a5
else a4=a5
else a4=a5
else a4=a5
else a4=a5
a5=a4}a4=!1
if(a5)if(a3.f==null)a4=a3.b!=null||a3.r!=null
if(a4){a4=a3.a
a6=a4.e
a7=255
if((a4.z&32)===0){a8=a6.a==null
if(!a8){a4=a6.k(0)
if(0>=a4.length)return A.a(a4,0)
a7=B.b.B(B.c.N(A.aK(a4[0])*255/100),0,255)
if(a7===0)continue}}else a8=!1
a4=r.Q++
a9=r.y
if(a4===a9.length){b0=Math.max(8,a4*2)
b1=new Float64Array(b0)
B.h.A(b1,0,a4,a9)
r.y=b1
b2=new Float64Array(b0)
B.h.A(b2,0,a4,r.z)
r.z=b2}a9=r.y
b3=a3.c
a9.$flags&2&&A.c(a9)
if(!(a4>=0&&a4<a9.length))return A.a(a9,a4)
a9[a4]=b3
b3=r.z
a9=a3.d
b3.$flags&2&&A.c(b3)
if(!(a4<b3.length))return A.a(b3,a4)
b3[a4]=a9
B.a.n(a1,a8?a6:null)
b4=p.$5(0,a4,0,a7,a8?1:0)
b5=k.$1(a3)
b6=r.w
a4=a3.b
if(a4!=null)i.$12(a4,b5,!1,1,0,0,1,0,0,1,0,d6&&(a3.gaO()&2)===0)
a4=a3.r
if(a4!=null){b7=a2.length
B.a.n(a2,a4)
p.$5(7,b7,b5,255,d6&&(a3.gaO()&2)===0?1:0)}a4=r.w
if(a4===b6){r.w=a4-1;--r.Q
if(0>=a1.length)return A.a(a1,-1)
a1.pop()
continue}j.$2(b4,a4)
if(e1){B.a.n(d,a3)
B.a.n(c,r.w)}continue}b8=a3.f
if(a5&&b8!=null&&a3.b==null&&a3.r==null&&f&&a3.y==null&&a3.x!==0&&!b8.gei()&&(a3.gaO()&4)===0){b9=1/a3.x
c0=d8*b9
a4=a3.w
c1=(d9-a4)*b9
c2=e.$2(c0,c1)
if(c2>=0){a9=a3.a
a6=a9.e
a7=255
if((a9.z&32)===0){a8=a6.a==null
if(!a8){a9=a6.k(0)
if(0>=a9.length)return A.a(a9,0)
a7=B.b.B(B.c.N(A.aK(a9[0])*255/100),0,255)
if(a7===0)continue}}else a8=!1
b5=k.$1(a3)
c3=a0.length
a9=r.at
b3=r.as
if(a9+6>b3.length){c4=Math.max(24,a9*2)
c5=new Float64Array(c4)
B.h.A(c5,0,a9,b3)
r.as=c5
a9=c5}else a9=b3
b3=r.at
c6=r.at=b3+1
c4=a3.c
a9.$flags&2&&A.c(a9)
c7=a9.length
if(!(b3>=0&&b3<c7))return A.a(a9,b3)
a9[b3]=c4
c8=r.at=c6+1
c4=a3.d
if(!(c6>=0&&c6<c7))return A.a(a9,c6)
a9[c6]=c4
c6=r.at=c8+1
if(!(c8>=0&&c8<c7))return A.a(a9,c8)
a9[c8]=a4
c8=r.at=c6+1
if(!(c6>=0&&c6<c7))return A.a(a9,c6)
a9[c6]=b9
c6=r.at=c8+1
a4=b8.c
a4===$&&A.F()
if(!(c8>=0&&c8<c7))return A.a(a9,c8)
a9[c8]=a4
r.at=c6+1
a4=b8.d
a4===$&&A.F()
if(!(c6>=0&&c6<c7))return A.a(a9,c6)
a9[c6]=a4
B.a.n(a0,a8?a6:null)
a4=a8?1:0
c9=p.$5(5,c3,0,b5,(a7<<8|a|a4)>>>0)
d0=r.w
d2.$8(b8,b5,d6&&(a3.gaO()&2)===0,c2,c0,c1,b,!1)
a4=r.w
if(a4===d0){r.w=a4-1
r.at-=6
if(0>=a0.length)return A.a(a0,-1)
a0.pop()
continue}p.$5(6,e0,0,0,0)
j.$2(c9,r.w)
if(e1){B.a.n(d,a3)
B.a.n(c,r.w)}continue}}d1=n.length
B.a.n(n,a3)
B.a.n(m,d4)
B.a.n(l,d5)
p.$5(4,d1,0,0,0)
if(e1){B.a.n(d,a3)
B.a.n(c,r.w)}}},
$S:49}
A.jD.prototype={
$7(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j=this
if(a<0)return j.b.$8(-1,!0,b,c,d,e,f,g)
s=j.a
r=s.b
if(!(a<r.length))return A.a(r,a)
r=r[a]
if((r&2)===0)return j.b.$8(a,!1,b,c,d,e,f,g)
q=r>>>3
s=s.d
r=s.length
if(!(q<r))return A.a(s,q)
p=s[q]
o=q+1
if(!(o<r))return A.a(s,o)
n=s[o]
o=q+2
if(!(o<r))return A.a(s,o)
m=s[o]
o=q+3
if(!(o<r))return A.a(s,o)
l=s[o]
o=q+4
if(!(o<r))return A.a(s,o)
o=s[o]
k=q+5
if(!(k<r))return A.a(s,k)
return j.b.$8(-1,!0,p*b+m*c,n*b+l*c,p*d+m*e,n*d+l*e,p*f+m*g+o,n*f+l*g+s[k])},
$S:50}
A.jA.prototype={
$2(a,b){var s=this,r=a.a,q=r.z
if((q&8)!==0)return b
if((q&1)!==0){q=s.b
s.a.$2(r,q)
return s.c.$7(b,q[0],q[1],q[2],q[3],q[4],q[5])}return s.d.$3(b,r,s.e)},
$S:51}
A.jC.prototype={
$1(a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=this
if((a2.gaO()&8)===0)return a1.c
if(a2.db!==0){s=a1.a.a
r=s==null?null:s.h(0,a2)
if(r!=null)return r}s=a1.d
B.a.p(s)
q=a1.c
p=a1.e
o=a1.a
n=a2
for(;;){if(!(n!=null&&(n.gaO()&8)!==0))break
if((n.gaO()&2)===0&&p){m=s.length
for(l=n;l!=null;l=l.fr){p=o.a
r=p==null?null:p.h(0,l)
if(r!=null&&r>=0){q=r
break}if((l.a.z&8)===0||l.db>1||l.b!=null||l.f!=null||l.r!=null)B.a.n(s,l)}if(q!==-1){p=a1.b
k=p.b
if(!(q>=0&&q<k.length))return A.a(k,q)
j=k[q]>>>3
p=p.d
k=p.length
if(!(j<k))return A.a(p,j)
i=p[j]
h=j+1
if(!(h<k))return A.a(p,h)
g=p[h]
h=j+2
if(!(h<k))return A.a(p,h)
f=p[h]
h=j+3
if(!(h<k))return A.a(p,h)
e=p[h]
h=j+4
if(!(h<k))return A.a(p,h)
d=p[h]
h=j+5
if(!(h<k))return A.a(p,h)
c=p[h]}else{i=1
g=0
f=0
e=1
d=0
c=0}for(b=s.length-1,p=a1.f,k=a1.r,h=t.f8;b>=m;--b){if(!(b<s.length))return A.a(s,b)
a=s[b]
A.bL(a.a,0,i,g,f,e,d,c,p,0)
i=p[0]
g=p[1]
f=p[2]
e=p[3]
d=p[4]
c=p[5]
if(b>m)a0=a.db>1||a.b!=null||a.f!=null||a.r!=null
else a0=!1
if(a0){a0=o.a
if(a0==null)a0=o.a=new A.Z(h)
a0.j(0,a,k.$8(-1,!0,i,g,f,e,d,c))}}B.a.sm(s,m)
q=k.$8(-1,!0,i,g,f,e,d,c)
if(n.db!==0){p=o.a;(p==null?o.a=new A.Z(h):p).j(0,n,q)}break}B.a.n(s,n)
n=n.fr
if(n!=null){k=o.a
r=k==null?null:k.h(0,n)
if(r!=null){q=r
break}}}for(b=s.length-1,p=a1.w,k=t.f8;b>=0;--b){if(!(b<s.length))return A.a(s,b)
a=s[b]
q=p.$2(a,q)
if(a.db!==0){h=o.a;(h==null?o.a=new A.Z(k):h).j(0,a,q)}}return q},
$S:52}
A.jB.prototype={
$12(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=b0.c,a8=a7.z,a9=-1
if((a8&32)===0){s=a7.e
if(s.a!=null){s=s.k(0)
if(0>=s.length)return A.a(s,0)
r=A.aK(s[0])
if(r<=0)return
q=b9*(r/100)
p=c0}else{o=a6.b
n=o.length
B.a.n(o,s)
a9=a6.c.$5(1,n,0,c0,0)
p=c0+1
q=b9}}else{p=c0
q=b9}m=c1&&(a8&1)!==0
if((a8&8)===0)if((a8&1)!==0){a8=a6.d
if(b2){A.bL(a7,0,b3,b4,b5,b6,b7,b8,a8,0)
l=a8[0]
k=a8[1]
j=a8[2]
i=a8[3]
h=a8[4]
g=a8[5]
f=b2}else{a6.e.$2(a7,a8)
l=a8[0]
k=a8[1]
j=a8[2]
i=a8[3]
h=a8[4]
g=a8[5]
f=!0}e=b1}else{if(b2){e=a6.f.$7(b1,b3,b4,b5,b6,b7,b8)
f=!1
l=1
k=0
j=0
i=1
h=0
g=0}else{g=b8
h=b7
i=b6
j=b5
k=b4
l=b3
f=b2
e=b1}e=a6.r.$3(e,a7,a6.w)}else{g=b8
h=b7
i=b6
j=b5
k=b4
l=b3
f=b2
e=b1}d=f?-2:e
for(c=b0.gcL()-1,a8=b0.b,s=t.p,o=t.j.b(a8),b=t.R,a=a6.c,a0=a6.x,a1=q*255,a2=a6.f;c>=0;--c){a3=o?J.I(b.a(a8),c):s.a(a8)
if(a3 instanceof A.M)a6.$12(a3,e,f,l,k,j,i,h,g,q,p,m)
else if(a3 instanceof A.an){a4=B.b.B(B.c.R(a1),0,255)
if(a4===0)continue
a5=a0.length
B.a.n(a0,a3)
if(d===-2)d=a2.$7(e,l,k,j,i,h,g)
a.$5(3,a5,d,a4,m?1:0)}}if(a9!==-1){a.$5(2,c0,0,0,0)
a6.y.$2(a9,a6.a.w)}},
$S:53}
A.js.prototype={
$1(a){var s,r,q,p,o=this.a
if(a<=B.h.ga0(o))return 0
if(a>=B.h.ga8(o))return this.b
s=this.b
for(r=o.length,q=0;q<s;){p=q+s>>>1
if(!(p<r))return A.a(o,p)
if(o[p]<a)q=p+1
else s=p}return q},
$S:54}
A.jt.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=new A.ju(a,f.a,f.b)
for(s=f.c,r=f.e,q=f.d,p=0,o=0,n=0;m=s.length,n<=m;++n,o=k,p=l){l=0
k=0
if(n<m){j=s[n]
i=q.$1(j.c)
h=q.$1(j.d)
if(!(i>=h)){k=h
l=i}}if(n===0)g=0
else{m=n-1
if(!(m>=0&&m<r.length))return A.a(r,m)
g=r[m]}if(o<=l||k<=p){e.$3(p,o,g)
e.$3(l,k,g)}else{e.$3(Math.min(p,l),Math.max(p,l),g)
e.$3(Math.min(o,k),Math.max(o,k),g)}}},
$S:55}
A.ju.prototype={
$3(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(a>=b)return
s=k.a
if(s==null){s=k.b
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
s.$flags&2&&A.c(s)
s[a]=q+1
if(!(b>=0&&b<r))return A.a(s,b)
s[b]=s[b]-1}else{r=k.c
q=r.length
if(!(a>=0&&a<q))return A.a(r,a)
p=r[a]
o=k.b
n=o.length
m=o.$flags|0
while(p<b){if(!(p>=0&&p<n))return A.a(o,p)
l=o[p]
m&2&&A.c(o)
o[p]=l+1
s.$flags&2&&A.c(s)
if(!(l>=0&&l<s.length))return A.a(s,l)
s[l]=c
l=p+1
if(!(l<q))return A.a(r,l)
p=r[l]}}},
$S:21}
A.d0.prototype={
ag(a,b,c){A.oG(c,t.K,"T","_remember")
c.a(a)
c.a(b)
this.e.j(0,a,b)
return b},
F(a){var s,r,q=t.A
q.a(a)
s=a.a
if(s!=null)return a
r=t.mc.a(this.e.h(0,a))
return r==null?this.ag(a,new A.E(s,a.b,a.c),q):r},
bq(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null,d=f.c
if(d!=null){s=d.h(0,new A.w(b,B.D))
r=d.h(0,new A.w(b,B.z))
q=d.h(0,new A.w(b,B.S))
p=d.h(0,new A.w(b,B.v))
o=s==null
if(!o||r!=null||q!=null||p!=null){n=f.F(a.a)
m=f.F(o?a.b:s)
l=f.F(r==null?a.c:r)
k=f.F(q==null?a.d:q)
j=f.F(p==null?a.e:p)
if(!o||a.f==null)i=e
else{i=a.f
i.toString
i=f.F(i)}if(!o||a.r==null)o=e
else{o=a.r
o.toString
o=f.F(o)}h=a.w
h=h==null?e:f.F(h)
g=a.x
g=g==null?e:f.F(g)
return A.hE(n,m,l,k,j,i,o,h,g,a.y)}}if((a.z&40)===40)return $.by()
o=t.iw.a(f.e.h(0,a))
if(o==null){o=f.F(a.a)
n=f.F(a.b)
m=f.F(a.c)
l=f.F(a.d)
k=f.F(a.e)
j=a.f
j=j==null?e:f.F(j)
i=a.r
i=i==null?e:f.F(i)
h=a.w
h=h==null?e:f.F(h)
g=a.x
g=g==null?e:f.F(g)
g=f.ag(a,A.hE(o,n,m,l,k,j,i,h,g,a.y),t.cl)
o=g}return o},
bu(a){var s,r,q,p,o,n,m,l,k=this,j=t.t
j.a(a)
s=k.e
r=s.h(0,a)
if(r!=null)return j.a(r)
if(a instanceof A.M)return k.dr(a)
if(a instanceof A.O)return k.ag(a,new A.O(k.bu(a.a)),j)
if(a instanceof A.bw){q=a.a
s=t.gH.a(s.h(0,q))
if(s==null){s=q.a
p=A.a5(s)
o=p.i("aw<1,L>")
s=A.ac(new A.aw(s,p.i("L(1)").a(k.geL()),o),o.i("ap.E"))
s=k.ag(q,A.nZ(s,k.F(q.b),k.F(q.c),k.F(q.d),q.e),t.a9)}return k.ag(a,new A.bw(s,a.b),j)}if(a instanceof A.ba){s=a.a
q=A.a5(s)
p=q.i("aw<1,L>")
s=A.ac(new A.aw(s,q.i("L(1)").a(k.geL()),p),p.i("ap.E"))
s.$flags=1
return k.ag(a,A.nQ(s,a.b),j)}if(a instanceof A.cz)return k.ag(a,new A.cz(t.eq.a(k.bu(a.b)),k.F(a.c),a.d,k.F(a.e),A.bE(32,512),A.bE(32,512)),j)
if(a instanceof A.cc)return k.ag(a,new A.cc(t.eq.a(k.bu(a.b)),k.F(a.c)),j)
if(a instanceof A.aq)return k.ag(a,new A.aq(k.F(a.c),a.d,a.e,a.f),j)
if(a instanceof A.aJ)return k.ag(a,new A.aJ(a.b,a.c,k.F(a.d),k.F(a.e),k.F(a.f)),j)
if(a instanceof A.bt){s=k.F(a.d)
q=k.F(a.e)
p=k.F(a.f)
o=k.F(a.r)
n=k.F(a.w)
m=a.x
m=m==null?null:k.F(m)
l=a.y
l=l==null?null:k.F(l)
return k.ag(a,new A.bt(a.b,a.c,s,q,p,o,n,m,l),j)}throw A.b(A.at("Unknown compiled geometry"))},
hM(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=g.e,d=e.h(0,a)
if(d!=null)return t.p.a(d)
if(a instanceof A.M)return g.dr(a)
if(a instanceof A.bI)return g.ag(a,A.nU(g.io(a.a),g.F(a.b),g.F(a.c),g.F(a.d),g.F(a.e),g.bq(a.f,a),a.r),t.p)
if(a instanceof A.an){s=g.dL(a.a)
r=g.c
q=r==null
p=q?f:r.h(0,new A.w(a,B.r))
if(p==null){p=a.e
p=p==null?f:p.lC(g.b,a.b)}p=g.F(p==null?a.b:p)
o=q?f:r.h(0,new A.w(a,B.v))
o=g.F(o==null?a.c:o)
n=q?f:r.h(0,new A.w(a,B.H))
n=g.F(n==null?a.d:n)
m=a.w
if(m==null)r=f
else{l=t.ku.a(e.h(0,m))
if(l==null){l=m.a
r=q?f:r.h(0,new A.w(a,B.A))
r=g.F(r==null?m.c:r)
q=g.F(m.d)
k=g.F(m.e)
j=m.w
i=m.f
i=i==null?f:g.F(i)
h=m.r
r=g.ag(m,A.mb(l,r,q,k,j,i,h==null?f:g.F(h)),t.iB)}else r=l}q=a.x
if(q==null)e=f
else{e=t.dU.a(e.h(0,q))
if(e==null){e=q.a
m=A.a5(e)
l=m.i("aw<1,E>")
e=A.ac(new A.aw(e,m.i("E(1)").a(g.glI()),l),l.i("ap.E"))
e=g.ag(q,A.m9(e,g.F(q.b)),t.oh)}}return g.ag(a,new A.an(s,p,o,n,a.e,a.f&63,a.r,r,e),t.p)}throw A.b(A.at("Unknown compiled paint"))},
dL(a){var s,r,q,p,o=t.t
if(o.b(a))return this.bu(a)
t.u.a(a)
s=J.z(a)
if(s.gU(a))return B.Q
r=s.gm(a)
q=J.n7(r,o)
for(p=0;p<r;++p)q[p]=this.bu(s.h(a,p))
return q},
f9(a){var s,r,q,p,o=t.p
if(o.b(a))return this.hM(a)
t.R.a(a)
s=J.z(a)
if(s.gU(a))return B.N
r=s.gm(a)
q=J.n7(r,o)
for(p=0;p<r;++p)q[p]=this.hM(s.h(a,p))
return q},
io(a){var s=t.bQ.a(this.e.h(0,a))
return s==null?this.dr(a):s},
dr(a){var s=this
return s.ag(a,new A.M(s.dL(a.a),s.f9(a.b),s.bq(a.c,a)),t.ct)},
lk(a){var s,r,q,p,o=this,n=t.J
n.a(a)
s=t.ib.a(o.e.h(0,a))
if(s==null){s=a.a
r=o.F(s.c)
q=o.F(a.c)
p=a.e
p=p==null?null:o.F(p)
n=o.ag(a,A.r5(new A.aq(r,s.d,s.e,s.f),a.b,q,a.d,p),n)}else n=s
return n},
bQ(b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.e,b2=b1.h(0,b3)
if(b2!=null)return t.d.a(b2)
s=a9.a
r=A.eY(s==null?b3.b:s,B.w)
s=b3.c
s===$&&A.F()
r.c=s
s=b3.d
s===$&&A.F()
r.d=s
s=b3.e
s===$&&A.F()
r.e=s
s=b3.f
s===$&&A.F()
r.f=s
s=b3.r
s===$&&A.F()
r.r=s
r.y=b3.y
r.z=b3.z
r.Q=b3.Q
r.ax=b3.ax
r.si2(b3.ay)
r.si7(b3.ch)
for(s=b3.x,q=s.length,p=a9.glj(),o=t.bQ,n=r.x,m=t.ct,l=t.K,k=0;k<s.length;s.length===q||(0,A.a6)(s),++k){j=s[k]
i=a9.bq(j.a,j)
h=j.b
if(h==null)h=b0
else{g=o.a(b1.h(0,h))
if(g==null){g=new A.M(a9.dL(h.a),a9.f9(h.b),a9.bq(h.c,h))
A.oG(m,l,"T","_remember")
b1.j(0,h,g)
h=g}else h=g}g=j.c
f=j.d
e=j.e
d=j.f
d=d==null?b0:a9.bQ(d)
c=j.r
b=j.y
b=b==null?b0:a9.F(b)
a=j.Q
if(a==null)a=b0
else{a0=A.a5(a)
a1=a0.i("aw<1,aA>")
a=A.ac(new A.aw(a,a0.i("aA(1)").a(p),a1),a1.i("ap.E"))}a0=j.ax
a0=a0==null?b0:new A.hp(a9.F(a0.a),a9.F(j.ax.b))
a1=j.ay
a1=a1==null?b0:new A.hi(a9.F(a1.a),j.ay.b)
a2=j.ch
if(a2==null)a2=b0
else{a2=a9.F(a2.a)
a3=a9.F(j.ch.b)
a4=a9.F(j.ch.c)
a5=a9.F(j.ch.d)
a6=a9.F(j.ch.e)
a7=j.ch
a7=new A.f0(a2,a3,a4,a5,a6,a7.f,a7.r,a7.w)
a2=a7}a3=j.at
a3=a3==null?b0:new A.hs(a3.a,a3.b,a3.c)
a8=new A.am(i,h,g,f,e,d,c,j.w,j.x,b,j.z,a,j.as,a3,a0,a1,a2,j.CW)
a8.dx=j.dx
a8.db=j.db
a8.cy=j.cy
b1.j(0,j,a8)
B.a.n(n,a8)}A.tc(b3,r)
return a9.ag(b3,r,t.d)}}
A.jH.prototype={
l7(){var s,r,q,p,o
for(s=this.b,r=s.length,q=s.$flags|0,p=0,o=1;o<r;++o){if(s[o]!==0)p=o
q&2&&A.c(s)
s[o]=p}return s},
bh(a,b){var s,r,q,p=this,o=p.c
if(a<o)a=o
if(a>=b)return
s=p.b
if(a+1===b){s.$flags&2&&A.c(s)
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a]=1}else B.W.ar(s,a,b,1)
if(a===p.c){r=s.length
for(;;){if(b<r){if(!(b>=0))return A.a(s,b)
q=s[b]!==0}else q=!1
if(!q)break;++b}p.c=b}},
hG(a7,a8,a9,b0,b1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this
if(a6.c>=b1)return
s=new A.kb(a6,a8,a9)
for(r=a7.x,q=r.length,p=a9>0,o=a6.a,n=o<0,m=Math.abs(a8)<4294967296,l=Math.abs(o)<4294967296,k=0;k<r.length;r.length===q||(0,A.a6)(r),++k){j=r[k]
if(a6.c>=b1)return
if(j.db!==0)s.ex(j.a,b0,b1,!0)
if(!j.e)i=!(j.b!=null||j.f!=null||j.r!=null)
else i=!0
if(i)continue
h=s.cK(p?j.c:j.d)
g=s.cK(p?j.d:j.c)
f=Math.max(b0,h)
e=Math.min(b1,g)
if(f>=e)continue
if(f>b0)a6.bh(f,f+1)
if(e<b1)a6.bh(e,e+1)
if(a6.c>=e)continue
i=j.a
if(j.db!==0)s.L(i.e,f,e)
else s.ew(i,f,e)
if(a6.c>=e)continue
d=j.Q
if(d!=null)for(i=d.length,c=0;c<d.length;d.length===i||(0,A.a6)(d),++c){b=d[c]
if(b.b==="n")continue
s.b8(b.a,f,e)
s.L(b.c,f,e)
s.L(b.e,f,e)}a=j.ax
if(a!=null){s.L(a.a,f,e)
s.L(a.b,f,e)}a0=j.ay
if(a0!=null)s.L(a0.a,f,e)
a1=j.ch
if(a1!=null){s.L(a1.a,f,e)
s.L(a1.b,f,e)
s.L(a1.c,f,e)
s.L(a1.d,f,e)
s.L(a1.e,f,e)}a2=j.b
if(a2!=null){s.skz(null)
s.d5(a2,f,e)}a3=j.f
if(a3==null||a6.c>=e)continue
i=j.y
if(i!=null)s.L(i,f,e)
else{i=j.x
a4=!1
if(Math.abs(i)===1){a5=j.w
if(Math.abs(a5)<4294967296)a5=a5===(a5<0?Math.ceil(a5):Math.floor(a5))
else a5=!1
if(a5){if(l)a4=o===(n?Math.ceil(o):Math.floor(o))
else a4=!1
a4=a4&&m}}if(a4)a6.hG(a3,a8+a9*B.c.N(j.w),a9*B.c.N(i),f,e)
else a6.bh(f,e)}}}}
A.kb.prototype={
cK(a){var s,r,q,p=this,o=p.a,n=o.a,m=o.b.length
o=p.c>0
s=p.b
r=B.c.B(o?a+s-n:s-a-n,-1,m)
q=o?Math.max(0,B.c.aA(r)):Math.min(m,B.c.aC(r)+1)
for(;;){if(!(q>0&&p.fR(q-1,a)))break;--q}for(;;){if(!(q<m&&!p.fR(q,a)))break;++q}return q},
fR(a,b){var s=this.b,r=this.a.a
return this.c>0?r+a-s>=b:s-(r+a)<b},
L(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=a==null?null:a.b
if(g==null||h.a.c>=c)return
s=g.a
r=s.a
q=g.e
if(!(q>=0&&q<r.length))return A.a(r,q)
p=h.cK(r[q])
for(r=g.b-1,o=h.a,n=g.w,m=0;m<r;m=l,p=i){l=m+1
k=s.a
j=q+l
if(!(j<k.length))return A.a(k,j)
i=h.cK(k[j])
k=s.c
j=n+m
if(!(j>=0&&j<k.length))return A.a(k,j)
if((k[j]&1)!==0){if(i>=b&&i<c)o.bh(i,i+1)}else o.bh(Math.max(b,Math.min(p,i)),Math.min(c,Math.max(p,i)+1))
if(o.c>=c)return}},
ex(a,b,c,d){var s=this,r=a.z
if((r&16)!==0)return
if(!d)s.L(a.e,b,c)
if((r&1)!==0)return
s.L(a.b,b,c)
s.L(a.f,b,c)
s.L(a.r,b,c)
s.L(a.c,b,c)
s.L(a.d,b,c)
s.L(a.a,b,c)
s.L(a.w,b,c)
s.L(a.x,b,c)},
ew(a,b,c){return this.ex(a,b,c,!1)},
d5(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.a
if(c.c>=a0||a.gP())return
d.ew(a.c,b,a0)
s=a.b
r=t.p
q=t.j
p=q.b(s)
o=t.R
n=t.t
m=t.u
l=0
for(;;){if(!(l<(p?J.a3(s):1)))break
A:{if(c.c>=a0)return
k=p?J.I(o.a(s),l):r.a(s)
if(k instanceof A.M)d.d5(k,b,a0)
else if(k instanceof A.bI){if(k.gP())break A
d.L(k.b,b,a0)
d.L(k.c,b,a0)
d.L(k.d,b,a0)
d.L(k.e,b,a0)
d.ew(k.f,b,a0)
d.d5(k.a,b,a0)}else if(k.gP())break A
else if(k instanceof A.an){d.L(k.b,b,a0)
d.L(k.c,b,a0)
d.L(k.d,b,a0)
j=k.w
if(j!=null){d.L(j.c,b,a0)
d.L(j.d,b,a0)
d.L(j.e,b,a0)
d.L(j.f,b,a0)
d.L(j.r,b,a0)}i=k.x
if(i!=null){d.L(i.b,b,a0)
for(h=i.a,g=h.length,f=0;f<h.length;h.length===g||(0,A.a6)(h),++f)d.L(h[f],b,a0)}e=0
for(;;){h=k.a
if(!(e<(q.b(h)?J.a3(h):1)))break
h=k.a
d.b8(q.b(h)?J.I(m.a(h),e):n.a(h),b,a0);++e}}else c.bh(b,a0)}++l}},
b8(a,b,c){var s,r,q,p,o,n,m=this,l=m.a
if(l.c>=c||a.gau())return
A:{if(a instanceof A.O){m.b8(a.a,b,c)
break A}if(a instanceof A.M){m.ex(a.c,b,c,!0)
l=t.t
s=t.j
r=t.u
q=0
for(;;){p=a.a
if(!(q<(s.b(p)?J.a3(p):1)))break
p=a.a
m.b8(s.b(p)?J.I(r.a(p),q):l.a(p),b,c);++q}break A}if(a instanceof A.ba){for(l=B.a.gK(a.a);l.v();)m.b8(l.gD(),b,c)
break A}if(a instanceof A.bw){o=a.a
l=m.d
if(!(l==null?m.d=new A.b4(t.lH):l).n(0,o))return
m.L(o.b,b,c)
m.L(o.c,b,c)
m.L(o.d,b,c)
for(l=o.a,s=l.length,n=0;n<l.length;l.length===s||(0,A.a6)(l),++n)m.b8(l[n],b,c)
break A}if(a instanceof A.cz){m.L(a.c,b,c)
m.L(a.e,b,c)
m.b8(a.b,b,c)
break A}if(a instanceof A.cc){m.L(a.c,b,c)
m.b8(a.b,b,c)
break A}if(a instanceof A.aq){m.L(a.c,b,c)
break A}if(a instanceof A.aJ){m.L(a.d,b,c)
m.L(a.e,b,c)
m.L(a.f,b,c)
break A}if(a instanceof A.bt){m.L(a.d,b,c)
m.L(a.e,b,c)
m.L(a.f,b,c)
m.L(a.r,b,c)
m.L(a.w,b,c)
m.L(a.x,b,c)
m.L(a.y,b,c)
break A}l.bh(b,c)}},
skz(a){this.d=t.et.a(a)}}
A.cy.prototype={
geh(){var s,r=!1
if(this.w){s=this.f
if(s!=null)if(s.a!=null){r=s.k(0)
if(0>=r.length)return A.a(r,0)
r=r[0]!==0}else r=!0}return r},
l8(a,b,c){var s,r,q,p,o=this.f
if(o==null)o=null
else{o=o.k(a)
if(0>=o.length)return A.a(o,0)
o=o[0]}s=(o==null?0:o)*0.01
if(s===0)return null
if(s<=-1)r=-0.99
else r=s>=1?0.99:s
o=Math.atan2(c,b)
q=this.r
if(q==null)q=null
else{q=q.k(a)
if(0>=q.length)return A.a(q,0)
q=q[0]}p=o+(q==null?0:q)*3.141592653589793/180
return new A.w(Math.cos(p)*r,Math.sin(p)*r)}}
A.cz.prototype={
gP(){return this.b.gP()&&this.c.a!=null&&this.e.a!=null},
fF(a){var s,r,q=this.c.k(a)
if(0>=q.length)return A.a(q,0)
s=Math.abs(q[0])
if(s===0)return 0
if(this.d===1){q=this.e.k(a)
if(0>=q.length)return A.a(q,0)
r=Math.max(1.42,B.c.B(q[0],1,100))}else r=1.42
return s*r+1},
bm(a){var s=this.b.bm(a),r=this.fF(a)
return r===0?s:new A.bm(s.a-r,s.b-r,s.c+r,s.d+r)},
bn(a,b){var s,r
if(!this.b.bn(a,b))return!1
s=this.fF(a)
if(s!==0){r=b[0]
b.$flags&2&&A.c(b)
b[0]=r-s
b[1]=b[1]-s
b[2]=b[2]+s
b[3]=b[3]+s}return!0},
hh(a7,a8,a9,b0,b1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this.b
if(!(a6 instanceof A.aJ))return!1
s=a6.d.k(a7)
r=a6.e.k(a7)
q=s.length
if(0>=q)return A.a(s,0)
p=s[0]
if(1>=q)return A.a(s,1)
o=s[1]
q=r.length
if(0>=q)return A.a(r,0)
n=r[0]*0.5
if(1>=q)return A.a(r,1)
m=r[1]*0.5
if(a6.b){l=n+a8
k=m+a8
if(l<=0||k<=0)return!0
j=l*0.5522847498307936
i=k*0.5522847498307936
b0.aa(!0)
q=o-k
b0.t(p,q)
h=p+j
g=p+l
f=o-i
b0.X(p,q,h,q,g,f,g,o,b1)
e=o+i
d=o+k
b0.X(g,o,g,e,h,d,p,d,b1)
h=p-j
g=p-l
b0.X(p,d,h,d,g,e,g,o,b1)
b0.X(g,o,g,f,h,q,p,q,b1)
b0.a7()
return!0}q=a6.f.k(a7)
if(0>=q.length)return A.a(q,0)
c=B.c.B(q[0],0,Math.min(n,m))
q=this.d
h=!0
if(!(q===1&&c<=0))if(!(q===2&&a8>0))h=c>0&&a8<0&&c+a8>0
if(h){b=n+a8
a=m+a8
if(b<=0||a<=0)return!0
a0=c>0||q===2?B.c.B(c+a8,0,Math.min(b,a)):0
a1=p-b
a2=o-a
a3=p+b
a4=o+a
b0.aa(!0)
if(a0<=0){b0.t(a3,a2)
b0.t(a3,a4)
b0.t(a1,a4)
b0.t(a1,a2)}else{a5=a0*0.5522847498307936
q=a3-a0
b0.t(q,a2)
h=q+a5
g=a2+a0
f=g-a5
b0.X(q,a2,h,a2,a3,f,a3,g,b1)
e=a4-a0
b0.t(a3,e)
d=e+a5
b0.X(a3,e,a3,d,h,a4,q,a4,b1)
q=a1+a0
b0.t(q,a4)
h=q-a5
b0.X(q,a4,h,a4,a1,d,a1,e,b1)
b0.t(a1,g)
b0.X(a1,g,a1,f,h,a2,q,a2,b1)}b0.a7()
return!0}return!1},
jb(a,b){var s,r,q,p=this,o=p.x
if(o!==a)o=p.gP()&&!isNaN(o)
else o=!0
if(o)return p.r
p.x=a
o=p.r
o.p(0)
s=p.c.k(a)
if(0>=s.length)return A.a(s,0)
r=s[0]
if(r===0){A.d9(p.b,a,b,o)
return o}if(p.hh(a,r,null,o,b))return o
s=p.f
s.p(0)
A.d9(p.b,a,Math.min(b,0.08),s)
q=p.e.k(a)
if(0>=q.length)return A.a(q,0)
A.r6(s,r,p.d,B.c.B(q[0],1,100),o)
return o},
ef(a,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.c.k(a)
if(0>=b.length)return A.a(b,0)
s=b[0]
if(s===0){A.d9(c.b,a,a0,a1)
return}if(c.hh(a,s,null,a1,a0))return
r=c.jb(a,a0)
q=r.a
p=r.b
o=r.c
n=r.d
m=r.e
for(b=q.length,l=p.length,k=m.length,j=o.length,i=n.length,h=0;h<r.r;++h){if(!(h<j))return A.a(o,h)
g=o[h]
if(!(h<i))return A.a(n,h)
f=n[h]
if(f-g<2)continue
if(!(h<k))return A.a(m,h)
a1.aa(m[h]!==0)
for(e=g;e<f;++e){if(!(e>=0&&e<b))return A.a(q,e)
d=q[e]
if(!(e<l))return A.a(p,e)
a1.t(d,p[e])}a1.a7()}}}
A.O.prototype={
gP(){return this.a.gP()},
gau(){return this.a.gau()},
aD(a){return this.a.aD(a)},
$iL:1}
A.bw.prototype={
gP(){return this.a.gP()},
gau(){return this.a.gP()},
aD(a){var s=this.a.a,r=this.b
if(!(r<s.length))return A.a(s,r)
return s[r].aD(a)},
$iL:1}
A.ce.prototype={
gP(){var s,r=this,q=r.f
if(q===$){s=r.b.a!=null&&r.c.a!=null&&r.d.a!=null&&B.a.bf(r.a,new A.kj())
r.f!==$&&A.aW()
q=r.f=s}return q}}
A.kj.prototype={
$1(a){return t.t.a(a).gau()},
$S:2}
A.f_.prototype={
gP(){var s,r=this,q=r.e
if(q===$){s=r.b.a!=null&&B.a.bf(r.a,new A.jn())
r.e!==$&&A.aW()
q=r.e=s}return q}}
A.jn.prototype={
$1(a){return t.A.a(a).a!=null},
$S:60}
A.hx.prototype={
kM(a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this.e.h(0,a1),b=c.a,a=c.b,a0=c.c
for(s=t.N,r=this.b,q=this.d,p=t.z,o=a2.e,n=b;n<a;++n){if(!(n>=0&&n<r.length))return A.a(r,n)
m=r[n]
l=m.a
k=l.b
j=o.h(0,l.a)
if(j==null)continue
i=A.ac(q,p)
h=m.b.a
g=h[1]
f=A.a5(g)
e=new A.cW(g,a0,null,f.i("cW<1>"))
e.iB(g,a0,null,f.c)
B.a.an(i,e)
d=A.fS(i,!1,s)
d.$flags=3
i=h[3]
B.a.n(r,new A.w(new A.w(j,k),new A.dH([h[0],d,k,i])))}},
fU(a,b,c,d,e){var s,r
t.bF.a(c)
s=t.f.b(d)?d.h(0,"sid"):null
r=typeof s=="string"?s:null
B.a.n(this.b,new A.w(new A.w(a,b),new A.dH([e,c,b,r])))},
bj(a,b,c,d){return this.fU(a,b,c,d,null)},
bq(a,b){var s=this,r=t.f.b(b)?b:B.b7,q=A.bj(s.d,t.N)
s.bj(a,B.D,q,r.h(0,"p"))
s.bj(a,B.S,q,r.h(0,"r"))
s.bj(a,B.z,q,r.h(0,"s"))
s.bj(a,B.v,q,r.h(0,"o"))},
i9(a,b){var s,r,q,p,o,n,m=this
t.P.a(b)
s=A.ac(m.d,t.z)
if(!J.p(b.h(0,"ty"),1))s.push(typeof b.h(0,"nm")=="string"?A.H(b.h(0,"nm")):"")
r=A.bj(s,t.N)
if(a.w==null){s=a.e
if(s==null)q=a.b.a
else{s=s.b
q=s==null?null:s.a}s=b.h(0,"c")
if(q==null)p=null
else{p=q.length
if(0>=p)return A.a(q,0)
o=A.ci(q[0])
if(1>=p)return A.a(q,1)
n=A.ci(q[1])
if(2>=p)return A.a(q,2)
n=(o<<16|n<<8|A.ci(q[2]))>>>0
p=n}m.fU(a,B.r,r,s,p)}else m.bj(a,B.A,r,J.I(b.h(0,"g"),"k"))
if(!J.p(b.h(0,"ty"),1))m.bj(a,B.v,r,b.h(0,"o"))
if((a.f&1)!==0)m.bj(a,B.H,r,b.h(0,"w"))},
k_(a,b){var s,r,q,p,o,n,m,l,k,j=new A.w(a,b),i=this.c,h=i.h(0,j)
if(h!=null)return h
s=A.i([],t.kk)
for(r=this.b,q=r.length,p=a.a.a,o=a.c,n=a.b,m=0;m<r.length;r.length===q||(0,A.a6)(r),++m){l=r[m]
k=l.b.a
if(k[2]!==b)continue
switch(p){case 0:k=k[3]===B.a.gap(n)
break
case 1:k=A.rf(n,k[1])
break
case 2:k=k[0]==o
break
case 3:k=!0
break
default:k=null}if(k)B.a.n(s,l.a)}if(s.length>4096)return s
if(i.a>=32)i.M(0,new A.ai(i,A.m(i).i("ai<1>")).ga0(0))
i.j(0,j,s)
return s},
hw(a,b){var s,r,q=b==null?null:b.a
if(q==null)q=B.w
s=this.jQ(a.b.b)
r=this.a
r===$&&A.F()
return new A.d0(a,q,s,new A.Z(t.g)).bQ(r)},
jQ(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=null
t.gN.a(a1)
s=A.C(t.j7,t.A)
for(r=a1.length,q=t.r,p=0;p<r;++p){o=a1[p]
n=o.b
for(m=this.k_(o.a,n),l=m.length,k=o.d,j=o.c===B.R,i=n===B.A,h=n.a,g=a0,f=0;f<m.length;m.length===l||(0,A.a6)(m),++f){e=m[f]
if(i){d=q.a(e.a).w
d.toString
c=s.h(0,e)
if(c==null)c=d.c
s.j(0,e,A.rT(c,d.a,k))}else if(j){if(g==null){g=A.oy(o)
d=g}else d=g
s.j(0,e,d)}else{b=e.a
A:{if(b instanceof A.am){d=b.a
break A}if(b instanceof A.M){d=b.c
break A}d=a0
break A}a=s.h(0,e)
if(a==null){switch(h){case 1:d=b instanceof A.an?b.c:d.e
break
case 4:d=d.f==null?d.b:A.k(A.a4("Relative translation needs a combined position track",a0))
break
case 3:d=d.d
break
case 5:d=d.c
break
default:d=A.k(A.a4("Unsupported relative property: "+n.E(0),a0))}a=d}s.j(0,e,A.os(a,new A.k5(k,o)))}}}return s}}
A.k5.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k
for(s=this.a,r=s.length,q=a.$flags|0,p=a.length,o=this.b.c===B.af,n=0;n<r;++n){m=s[n]
l=b+n
if(o){if(!(l>=0&&l<p))return A.a(a,l)
k=a[l]+m}else{if(!(l>=0&&l<p))return A.a(a,l)
k=a[l]*m}q&2&&A.c(a)
if(!(l>=0&&l<p))return A.a(a,l)
a[l]=k
if(!isFinite(a[l]))throw A.b(A.a4("Relative value exceeds float32 range",null))}},
$S:22}
A.kH.prototype={
$1(a){var s,r,q,p,o,n,m=this
if(m.a){s=m.b.d
if(!(a<s.length))return A.a(s,a)
s=A.j(s[a])
s=A.i([B.b.J(s,16)/255,(B.b.J(s,8)&255)/255,(s&255)/255],t.n)}else{s=m.d
r=t.n
q=m.b.d
if(m.c){p=a*2
o=q.length
if(!(p<o))return A.a(q,p)
n=q[p];++p
if(!(p<o))return A.a(q,p)
r=A.i([n*s,q[p]*s],r)
s=r}else{if(!(a<q.length))return A.a(q,a)
s=A.i([q[a]*s],r)}}return s},
$S:94}
A.kB.prototype={
$2(a,b){var s,r,q,p
for(s=this.a,r=this.b,q=0;q<s;++q){p=b+4*q+1
B.e.T(a,p,p+3,r,3*q)}},
$S:22}
A.cc.prototype={
gP(){return this.b.gP()&&this.c.a!=null},
bm(a){return this.b.bm(a)},
bn(a,b){return this.b.bn(a,b)},
ky(b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this
if(b5.f!=null)s=b5.b.gP()&&b5.c.a!=null||b5.w===b6
else s=!1
if(s){s=b5.f
s.toString
return s}b5.w=b6
r=b5.b
s=r instanceof A.aq
if(s){q=r.c.k(b6)
b5.x=r.d
b5.y=r.f}else if(r instanceof A.aJ){p=r.d.k(b6)
o=r.e.k(b6)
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
q.$flags&2&&A.c(q)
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
b5.y=r.c}else q=b5.kd(t.cf.a(r),b6)
n=b5.c.k(b6)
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
g.$flags&2&&A.c(g)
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
f+=6}}return b5.f=f===g.length?g:A.n4(g,0,f)},
kd(a,b){var s,r,q,p,o={},n=a.d.k(b)
if(0>=n.length)return A.a(n,0)
s=B.c.B(n[0],1,1024)
r=a.b?B.c.aA(s)*2:B.c.aC(s)
q=this.d
if(q==null||q.length<(r+1)*6)q=this.d=new Float32Array((r+1)*6)
o.a=0
n=new A.ka(o,q)
a.fl(b,n,n,new A.k8(o,q,n),new A.k9())
o=o.a-=6
n=o+2
p=q.length
if(!(n>=0&&n<p))return A.a(q,n)
n=q[n]
q.$flags&2&&A.c(q)
if(2>=p)return A.a(q,2)
q[2]=n
n=o+3
if(!(n>=0&&n<p))return A.a(q,n)
n=q[n]
if(3>=p)return A.a(q,3)
q[3]=n
return A.n4(q,0,o)},
ef(a,b,c){var s,r,q=this,p=q.b
if(p instanceof A.aJ){s=p.f.k(a)
if(0>=s.length)return A.a(s,0)
s=s[0]>0}else s=!1
if(s){A.d9(p,a,b,c)
return}r=q.ky(a)
p=q.x
A.oM(r,r.length/6|0,p,p,q.y,b,c,!1,1,0,0,1,0,0,!1)}}
A.ka.prototype={
$2(a,b){var s,r,q,p,o,n=this.b,m=this.a,l=m.a
n.$flags&2&&A.c(n)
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
$S:14}
A.k8.prototype={
$8(a,b,c,d,e,f,g,h){var s,r=this.b,q=this.a,p=q.a,o=p-2
r.$flags&2&&A.c(r)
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
$S:15}
A.k9.prototype={
$0(){},
$S:0}
A.b2.prototype={}
A.kS.prototype={
$1(a){var s=this.a,r=this.b+a*this.c
if(!(r>=0&&r<s.length))return A.a(s,r)
return s[r]},
$S:23}
A.kR.prototype={
$1(a){var s=this,r=s.a,q=r.a.c,p=r.w+a
if(!(p>=0&&p<q.length))return A.a(q,p)
if((q[p]&2)!==0){q=s.b
r=s.c+r.e5(a)
if(!(r>=0&&r<q.length))return A.a(q,r)
r=q[r]}else{r=a+1
q=s.e
r=r<s.d?q.$1(r):q.$1(a)}return r},
$S:23}
A.kT.prototype={
$1(a){var s,r,q,p=this.a.$1(a)
if(p>0)return!1
s=this.b
if(s.em(a))return!0
r=this.c.$1(a)
if(p===0&&r===0)return!0
if(r<=0){q=s.a.c
s=s.w+a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=(q[s]&8)!==0}else s=!1
return s},
$S:64}
A.aB.prototype={
dn(a){var s,r,q,p,o,n=this,m=n.ax
if(m!==a)m=(n.z&1)!==0&&!isNaN(m)
else m=!0
if(m)return
n.ax=a
s=n.a.k(a)
r=n.f
q=n.r
m=r==null
p=m||q==null?n.b.k(a):null
if(m){if(0>=p.length)return A.a(p,0)
m=p[0]}else{m=r.k(a)
if(0>=m.length)return A.a(m,0)
m=m[0]}o=s.length
if(0>=o)return A.a(s,0)
n.as=m-s[0]
if(q==null){if(1>=p.length)return A.a(p,1)
m=p[1]}else{m=q.k(a)
if(0>=m.length)return A.a(m,0)
m=m[0]}if(1>=o)return A.a(s,1)
n.at=m-s[1]},
ep(c7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5=this,c6=c5.ax
if(c6!==c7)c6=(c5.z&1)!==0&&!isNaN(c6)
else c6=!0
if(c6){c6=c5.Q
c6.toString
return c6}c5.ax=c7
s=c5.Q
if(s==null)s=c5.Q=new Float64Array(6)
r=c5.a.k(c7)
q=c5.c.k(c7)
c6=r.length
if(0>=c6)return A.a(r,0)
p=r[0]
if(1>=c6)return A.a(r,1)
o=r[1]
c6=q.length
if(0>=c6)return A.a(q,0)
n=q[0]/100
if(1>=c6)return A.a(q,1)
m=q[1]/100
l=c5.f
k=c5.r
c6=l==null
j=c6||k==null?c5.b.k(c7):null
if(c6){if(0>=j.length)return A.a(j,0)
i=j[0]}else{h=l.k(c7)
if(0>=h.length)return A.a(h,0)
i=h[0]}h=k==null
if(h){if(1>=j.length)return A.a(j,1)
g=j[1]}else{f=k.k(c7)
if(0>=f.length)return A.a(f,0)
g=f[0]}f=c5.d.k(c7)
if(0>=f.length)return A.a(f,0)
e=f[0]
if(c5.y){if(c6&&h){f=c5.b
d=f.k(c7-0.5)
c=d.length
if(0>=c)return A.a(d,0)
b=d[0]
if(1>=c)return A.a(d,1)
a=d[1]
a0=f.k(c7+0.5)
f=a0.length
if(0>=f)return A.a(a0,0)
a1=a0[0]
if(1>=f)return A.a(a0,1)
a2=a0[1]}else{f=c7-0.5
if(c6){c=c5.b.k(f)
if(0>=c.length)return A.a(c,0)
b=c[0]}else{c=l.k(f)
if(0>=c.length)return A.a(c,0)
b=c[0]}if(h){f=c5.b.k(f)
if(1>=f.length)return A.a(f,1)
a=f[1]}else{f=k.k(f)
if(0>=f.length)return A.a(f,0)
a=f[0]}f=c7+0.5
if(c6){c=c5.b.k(f)
if(0>=c.length)return A.a(c,0)
a1=c[0]}else{c=l.k(f)
if(0>=c.length)return A.a(c,0)
a1=c[0]}if(h){f=c5.b.k(f)
if(1>=f.length)return A.a(f,1)
a2=f[1]}else{f=k.k(f)
if(0>=f.length)return A.a(f,0)
a2=f[0]}}a3=a1-b
a4=a2-a
if(a3===0&&a4===0)if(c6&&h){c6=c5.b
a5=c6.k(c7)
h=a5.length
if(0>=h)return A.a(a5,0)
a6=a5[0]
if(1>=h)return A.a(a5,1)
a7=a5[1]
a8=c6.k(c7+0.05)
h=a8.length
if(0>=h)return A.a(a8,0)
a3=a8[0]-a6
if(1>=h)return A.a(a8,1)
a4=a8[1]-a7
if(a3===0&&a4===0){a9=c6.k(c7-0.05)
c6=a9.length
if(0>=c6)return A.a(a9,0)
a3=a6-a9[0]
if(1>=c6)return A.a(a9,1)
a4=a7-a9[1]}}else{if(c6){f=c5.b.k(c7)
if(0>=f.length)return A.a(f,0)
a6=f[0]}else{f=l.k(c7)
if(0>=f.length)return A.a(f,0)
a6=f[0]}if(h){f=c5.b.k(c7)
if(1>=f.length)return A.a(f,1)
a7=f[1]}else{f=k.k(c7)
if(0>=f.length)return A.a(f,0)
a7=f[0]}f=c7+0.05
if(c6){c=c5.b.k(f)
if(0>=c.length)return A.a(c,0)
c=c[0]}else{c=l.k(f)
if(0>=c.length)return A.a(c,0)
c=c[0]}a3=c-a6
if(h){f=c5.b.k(f)
if(1>=f.length)return A.a(f,1)
f=f[1]}else{f=k.k(f)
if(0>=f.length)return A.a(f,0)
f=f[0]}a4=f-a7
if(a3===0&&a4===0){f=c7-0.05
if(c6){c6=c5.b.k(f)
if(0>=c6.length)return A.a(c6,0)
c6=c6[0]}else{c6=l.k(f)
if(0>=c6.length)return A.a(c6,0)
c6=c6[0]}a3=a6-c6
if(h){c6=c5.b.k(f)
if(1>=c6.length)return A.a(c6,1)
c6=c6[1]}else{c6=k.k(f)
if(0>=c6.length)return A.a(c6,0)
c6=c6[0]}a4=a7-c6}}b0=a3===0&&a4===0?0:Math.atan2(a4,a3)}else b0=0
b1=e*0.017453292519943295+b0
c6=Math.abs(b1)<1e-7
b2=c6?1:Math.cos(b1)
b3=c6?0:Math.sin(b1)
s.$flags&2&&A.c(s)
c6=s.length
if(0>=c6)return A.a(s,0)
s[0]=b2*n
if(1>=c6)return A.a(s,1)
s[1]=b3*n
if(2>=c6)return A.a(s,2)
s[2]=-b3*m
if(3>=c6)return A.a(s,3)
s[3]=b2*m
b4=c5.w
if(b4==null)b5=0
else{h=b4.k(c7)
if(0>=h.length)return A.a(h,0)
b5=h[0]}if(b5!==0){b6=c5.x
if(b6==null)h=0
else{h=b6.k(c7)
if(0>=h.length)return A.a(h,0)
h=h[0]}b7=(90-h)*3.141592653589793/180
b8=Math.cos(b7)
b9=Math.sin(b7)
c0=Math.tan(b5*3.141592653589793/180)
h=c0*b8
f=h*b9
c1=1+f
c2=-c0*b9*b9
c3=h*b8
c4=1-f
s[0]=(b2*c1-b3*c2)*n
s[1]=(b3*c1+b2*c2)*n
s[2]=(b2*c3-b3*c4)*m
s[3]=(b3*c3+b2*c4)*m}h=s[0]
f=s[2]
if(4>=c6)return A.a(s,4)
s[4]=i-h*p-f*o
f=s[1]
h=s[3]
if(5>=c6)return A.a(s,5)
s[5]=g-f*p-h*o
return s},
lJ(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.z
if((b&8)!==0)return a
if((b&2)!==0){c.dn(a0)
b=c.as
if(Math.abs(b)<0.00001&&Math.abs(c.at)<0.00001)b=a
else{s=c.at
s=new A.bm(a.a+b,a.b+s,a.c+b,a.d+s)
b=s}return b}r=c.ep(a0)
q=r[0]
p=r[1]
o=r[2]
n=r[3]
b=a.a
s=a.c
m=(b+s)*0.5
l=a.b
k=a.d
j=(l+k)*0.5
i=(s-b)*0.5
h=(k-l)*0.5
g=q*m+o*j+r[4]
f=p*m+n*j+r[5]
e=Math.abs(q)*i+Math.abs(o)*h
d=Math.abs(p)*i+Math.abs(n)*h
return new A.bm(g-e,f-d,g+e,f+d)},
ey(a,b,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.z
if((c&8)!==0){a3.$flags&2&&A.c(a3)
a3[0]=a
a3[1]=b
a3[2]=a0
a3[3]=a1
return}if((c&2)!==0){d.dn(a2)
c=d.as
s=Math.abs(c)<0.00001&&Math.abs(d.at)<0.00001
r=a3.$flags|0
if(s){r&2&&A.c(a3)
a3[0]=a
a3[1]=b
a3[2]=a0
a3[3]=a1}else{r&2&&A.c(a3)
a3[0]=a+c
s=d.at
a3[1]=b+s
a3[2]=a0+c
a3[3]=a1+s}return}q=d.ep(a2)
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=(a+a0)*0.5
k=(b+a1)*0.5
j=(a0-a)*0.5
i=(a1-b)*0.5
h=p*l+n*k+q[4]
g=o*l+m*k+q[5]
f=Math.abs(p)*j+Math.abs(n)*i
e=Math.abs(o)*j+Math.abs(m)*i
a3.$flags&2&&A.c(a3)
a3[0]=h-f
a3[1]=g-e
a3[2]=h+f
a3[3]=g+e}}
A.aA.prototype={
gP(){var s,r,q=this,p=q.f
if(p===$){s=!1
if(q.a.c.a!=null)if(q.c.a!=null){r=q.e
r=r==null?null:r.a!=null
r=r!==!1
s=r}p=q.f=s}return p},
gcJ(){if(!this.d){var s=this.b
s=s==="a"||s==="i"||s==="f"}else s=!1
return s}}
A.hs.prototype={
e0(a){var s=this.c
return 255-A.az((255-(B.b.h8(s,a)&255))*(s>>>24))}}
A.hp.prototype={}
A.cS.prototype={
glt(){var s=this.w
if(s!=null)return s
if(this.x)return null
this.x=!0
return null},
ghP(){var s=this.b
if(!(s>0)){s=this.w
s=s==null?null:s.a
if(s==null)s=0}return s},
ghO(){var s=this.c
if(!(s>0)){s=this.w
s=s==null?null:s.b
if(s==null)s=0}return s}}
A.i9.prototype={
$1(a){var s=B.m.ez(A.oU(a,"\\","/"))
while(B.m.cd(s,"./"))s=B.m.ce(s,2)
while(B.m.cd(s,"/"))s=B.m.ce(s,1)
while(B.m.ae(s,"//"))s=A.oU(s,"//","/")
return s.toLowerCase()},
$S:65}
A.cm.prototype={
C(a,b){if(b==null)return!1
return b instanceof A.cm&&b.a===this.a&&b.b===this.b&&b.c===this.c},
ga1(a){return A.cq(this.a,this.b,this.c,B.i,B.i,B.i)},
E(a){return"LottieMarker("+this.a+", start: "+A.G(this.b)+", duration: "+A.G(this.c)+")"}}
A.hi.prototype={
eJ(a){var s,r,q=this.a.k(a)
if(0>=q.length)return A.a(q,0)
s=q[0]
if(s<=0)return B.X
r=A.nK(s)
switch(this.b){case 2:q=new A.w(r,0)
break
case 3:q=new A.w(0,r)
break
default:q=new A.w(r,r)
break}return q}}
A.f0.prototype={
hQ(a){var s,r,q,p,o,n,m,l,k,j=this,i=j.b.k(a)
if(0>=i.length)return A.a(i,0)
s=B.b.B(B.c.R(i[0]*j.f),0,255)
r=j.a.k(a)
i=r.length
if(0>=i)return A.a(r,0)
q=B.b.B(B.c.R(r[0]*255),0,255)
if(1>=i)return A.a(r,1)
p=B.b.B(B.c.R(r[1]*255),0,255)
if(2>=i)return A.a(r,2)
i=B.b.B(B.c.R(r[2]*255),0,255)
o=j.d.k(a)
if(0>=o.length)return A.a(o,0)
n=Math.max(0,o[0])
o=j.c.k(a)
if(0>=o.length)return A.a(o,0)
m=B.c.ac(o[0],360)*0.017453292519943295
if(j.r){l=-Math.cos(m)*n
k=Math.sin(m)*n}else{l=Math.sin(m)*n
k=-Math.cos(m)*n}o=j.e.k(a)
if(0>=o.length)return A.a(o,0)
return new A.bv([l,k,A.nK(o[0]),(s<<24|q<<16|p<<8|i)>>>0])}}
A.am.prototype={
gi0(){return this.b!=null||this.f!=null||this.r!=null},
gaO(){var s,r,q,p,o,n=this,m=n.fx
if(m!==0)return m
s=n.fr
m=s==null
if(m||s.fx!==0){m=m?null:s.fx
return n.eS(m==null?1:m)}r=A.i([n],t.k)
q=s
for(;;){m=q==null
if(!(!m&&q.fx===0))break
B.a.n(r,q)
q=q.fr}p=m?null:q.fx
if(p==null)p=1
for(o=r.length-1;o>=0;--o){if(!(o<r.length))return A.a(r,o)
p=r[o].eS(p)}return p},
eS(a){var s,r,q,p=this,o=null,n=p.a.z
if((n&1)===0)a|=2
if((n&4)===0)a|=4
if((n&8)===0)a|=8
if((a&16)===0){s=!0
if((n&16)!==0){n=p.y
n=n==null?o:n.a!=null
if(n!==!1){n=p.b
n=n==null?o:n.gP()
if(n!==!1){n=p.ax
if(n==null)n=o
else n=n.a.a!=null&&n.b.a!=null
if(n!==!1){n=p.ay
if(n==null)n=o
else{r=n.c
if(r===$){q=n.a.a!=null
n.c=q
r=q}n=r}if(n!==!1){n=p.ch
if(n==null)n=o
else{r=n.x
if(r===$){q=n.a.a!=null&&n.b.a!=null&&n.c.a!=null&&n.d.a!=null&&n.e.a!=null
n.x=q
r=q}n=r}if(n!==!1){n=p.Q
n=n==null?o:B.a.bf(n,new A.jY())
n=n===!1}else n=s}else n=s}else n=s}else n=s}else n=s}else n=s}else n=!1
return p.fx=n?a|16:a},
gP(){var s,r,q=this,p=q.fy
if(p===$){if((q.gaO()&16)===0){s=q.f
s=s==null?null:s.gP()
r=s!==!1}else r=!1
q.fy!==$&&A.aW()
p=q.fy=r}return p},
hE(a){var s,r=this,q=r.y
if(q!=null){q=q.k(a)
if(0>=q.length)return A.a(q,0)
q=q[0]
s=r.f.r
s===$&&A.F()
s=q*s
q=s}else q=(a-r.w)/r.x
return q},
c6(a,b,c,d){var s,r,q,p,o,n=this
if(n.e||!n.gi0())return!0
if(a>=b)return!0
s=n.d
if(!(a>=s)){r=n.c
q=c?b<r:b<=r}else q=!0
if(q)return!0
if(a>=n.c)p=c?b<s:b<=s
else p=!1
if(!p)return!1
if((n.gaO()&16)!==0)return!1
s=n.f
if(s!=null){r=n.y
if(r!=null)return r.a!=null
r=n.x
if(r>0){o=n.w
return s.c6((a-o)/r,(b-o)/r,c,d)}o=n.w
return s.c6((b-o)/r,(a-o)/r,d,c)}return!0},
geg(){var s,r=this,q=r.go
if(q===$){s=r.Q
s=s==null?null:B.a.b6(s,new A.jZ())
r.go!==$&&A.aW()
q=r.go=s===!0}return q},
glb(){var s,r=this,q=r.id
if(q===$){s=r.Q
s=s==null?null:B.a.bf(s,new A.k_())
r.id!==$&&A.aW()
q=r.id=s===!0}return q},
aN(c5,c6,c7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4=this
if(!c4.d4(c5))return!1
if(c4.f==null&&c4.gP()&&!isNaN(c4.ok)||c4.ok===c5){if(!c4.p1)return!1
s=c4.p2
c6.$flags&2&&A.c(c6)
c6[0]=s
c6[1]=c4.p3
c6[2]=c4.p4
c6[3]=c4.R8
return!0}c4.ok=c5
r=c4.b
q=r!=null&&r.aM(c5,c6,c7)
if(q){p=c6[0]
o=c6[1]
n=c6[2]
m=c6[3]}else{p=0
o=0
n=0
m=0}l=c4.f
if(l!=null&&l.aN(c4.hE(c5),c6,c7))if(!q){p=c6[0]
o=c6[1]
n=c6[2]
m=c6[3]
q=!0}else{k=c6[0]
if(k<p)p=k
s=c6[1]
if(s<o)o=s
j=c6[2]
if(j>n)n=j
i=c6[3]
if(i>m)m=i}h=c4.r
if(h!=null){g=h.ghP()
f=h.ghO()
if(g>0&&f>0)if(!q){m=f
n=g
q=!0
p=0
o=0}else{if(0<p)p=0
if(0<o)o=0
if(g>n)n=g
if(f>m)m=f}}if(!q)return c4.p1=!1
e=c4.Q
if(e!=null)s=e.length===1&&B.a.gap(e).gcJ()||B.a.bf(e,new A.k0())
else s=!1
if(s){for(d=!1,c=0,b=0,a=0,a0=0,a1=0;a1<e.length;++a1){a2=e[a1]
if(!a2.d){s=a2.b
s=s==="a"||s==="i"||s==="f"}else s=!1
if(s&&a2.a.ig(c5,c7)){s=a2.e
if(s==null)a3=null
else{s=s.k(c5)
if(0>=s.length)return A.a(s,0)
s=s[0]
a3=s}if(a3==null)a3=0
a4=a3>0?a3:0
a5=c7[0]-a4
a6=c7[1]-a4
a7=c7[2]+a4
a8=c7[3]+a4
if(!d){a0=a8
a=a7
b=a6
c=a5
d=!0}else{if(a5<c)c=a5
if(a6<b)b=a6
if(a7>a)a=a7
if(a8>a0)a0=a8}}}if(d){if(c>p)p=c
if(b>o)o=b
if(a<n)n=a
if(a0<m)m=a0
if(p>=n||o>=m)return c4.p1=!1}}for(a9=c4;a9!=null;a9=a9.fr){a9.a.ey(p,o,n,m,c5,c6)
p=c6[0]
o=c6[1]
n=c6[2]
m=c6[3]}b0=c4.ay
if(b0!=null){b1=b0.eJ(c5)
b2=b1.a
b3=b1.b
if(b2>0){b4=Math.ceil(b2*3)
p-=b4
n+=b4}if(b3>0){b5=Math.ceil(b3*3)
o-=b5
m+=b5}}b6=c4.ch
if(b6!=null){s=b6.hQ(c5).a
b7=s[0]
b8=s[1]
b9=s[2]
if(s[3]>>>24>0){a4=b9>0?Math.ceil(b9*3):1
c0=p+b7-a4
c1=o+b8-a4
c2=n+b7+a4
c3=m+b8+a4
if(b6.w){m=c3
n=c2
o=c1
p=c0}else{if(c0<p)p=c0
if(c1<o)o=c1
if(c2>n)n=c2
if(c3>m)m=c3}}else if(b6.w)return c4.p1=!1}c4.p1=!0
c4.p2=p
c4.p3=o
c4.p4=n
c4.R8=m
c6.$flags&2&&A.c(c6)
if(0>=4)return A.a(c6,0)
c6[0]=p
if(1>=4)return A.a(c6,1)
c6[1]=o
if(2>=4)return A.a(c6,2)
c6[2]=n
if(3>=4)return A.a(c6,3)
c6[3]=m
return!0},
d4(a){var s=this
return!s.e&&s.gi0()&&a>=s.c&&a<s.d},
i5(a,b){var s=this.a.e.k(a)
if(0>=s.length)return A.a(s,0)
return B.b.B(B.c.N(b*A.aK(s[0])/100),0,255)},
cb(a){var s,r=this.Q,q=!1
if(r!=null){s=r.length
if(s===1){if(0>=s)return A.a(r,0)
q=r[0].gcJ()}}if(q){if(0>=r.length)return A.a(r,0)
q=r[0].c.k(a)
if(0>=q.length)return A.a(q,0)
return B.b.B(B.c.R(A.od(q[0])*255/100),0,255)}return 255},
hN(a,b){return B.c.R(this.i5(a,b)*this.cb(a)/255)},
ju(a){var s,r,q,p=this.Q
if(p==null||p.length===0)return!1
s=p.length
if(s===1){if(0>=s)return A.a(p,0)
s=p[0].gcJ()}else s=!1
if(s)return!1
for(r=0;r<p.length;++r){q=p[r]
if(q.b==="n")continue
s=q.c.k(a)
if(0>=s.length)return A.a(s,0)
if(A.aK(s[0])<100)return!0}return!1}}
A.jY.prototype={
$1(a){return t.J.a(a).gP()},
$S:3}
A.jZ.prototype={
$1(a){return t.J.a(a).b!=="n"},
$S:3}
A.k_.prototype={
$1(a){t.J.a(a)
return a.b==="n"||a.gP()},
$S:3}
A.k0.prototype={
$1(a){t.J.a(a)
return a.b==="a"&&!a.d},
$S:3}
A.jT.prototype={}
A.M.prototype={
gaq(){var s=this.a
return t.j.b(s)?J.a3(s):1},
bv(a){var s=this.a
return t.j.b(s)?J.I(t.u.a(s),a):t.t.a(s)},
giv(){var s=this.a
return t.j.b(s)?t.u.a(s):A.i([t.t.a(s)],t.o)},
gcL(){var s=this.b
return t.j.b(s)?J.a3(s):1},
kS(a){var s=this.b
return t.j.b(s)?J.I(t.R.a(s),a):t.p.a(s)},
eD(a){var s,r,q,p,o
t.oI.a(a)
s=this.a
if(t.j.b(s)){t.u.a(s)
for(r=J.z(s),q=0;q<r.gm(s);++q){p=r.h(s,q)
if(p instanceof A.O){o=p.a
while(o instanceof A.O)o=o.a
r.j(s,q,o)
p=o}a.$1(p)}}else{t.t.a(s)
if(s instanceof A.O){o=s.a
while(o instanceof A.O)o=o.a
this.a=o
p=o}else p=s
a.$1(p)}},
bC(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.gaq()
for(s=t.t,r=t.j,q=t.u,p=!1,o=!1,n=!0,m=!0,l=0;l<e;++l){k=f.a
j=r.b(k)?J.I(q.a(k),l):s.a(k)
if(!p)if(j instanceof A.M){if((j.d&1)===0)j.bC()
k=(j.d&2)!==0}else k=!0
else k=!1
if(k)p=!0
if(!o&&A.da(j))o=!0
if(n&&!j.gP())n=!1
if(m&&!j.gau())m=!1}i=n&&(f.c.z&16)!==0
if(i){h=f.gcL()
s=f.b
q=t.p
r=r.b(s)
k=t.R
l=0
for(;;){if(!(l<h)){i=!0
break}if(!(r?J.I(k.a(s),l):q.a(s)).gP()){i=!1
break}++l}}g=p?3:1
if(o)g|=4
if(i)g|=8
if(m&&(f.c.z&1)!==0)g|=16
f.d|=g},
gla(){if((this.d&1)===0)this.bC()
return(this.d&2)!==0},
gP(){if((this.d&1)===0)this.bC()
return(this.d&8)!==0},
gau(){if((this.d&1)===0)this.bC()
return(this.d&16)!==0},
gd8(){var s=this.e
return s==null?this.e=this.fi():s},
fi(){var s,r,q,p,o,n,m,l=this,k=l.gcL()
if(k===0)return B.N
if(k===1){s=l.kS(0)
if(s instanceof A.M&&(s.c.z&40)===40)r=s.gd8()
else{r=l.b
r=t.j.b(r)?t.R.a(r):A.i([t.p.a(r)],t.Q)}return r}q=t.R.a(l.b)
for(r=J.z(q),p=null,o=0;o<k;++o){n=r.h(q,o)
if(n instanceof A.M&&(n.c.z&40)===40){if(p==null)p=r.ad(q,0,o)
m=n.e
J.pn(p,m==null?n.e=n.fi():m)}else if(p!=null)J.lC(p,n)}return p==null?q:p},
geK(){var s,r,q=this,p=q.d
if((p&32)!==0)return q.f
q.d=p|32
s=q.gd8()
p=J.z(s)
if(p.gm(s)!==1)return q.f=null
r=p.gap(s)
A:{if(r instanceof A.an){p=r
break A}if(r instanceof A.M){p=r.geK()
break A}p=null
break A}return q.f=p},
aD(a){var s,r,q,p,o,n,m,l=this,k=l.r
if(k==null)k=l.r=new A.jT()
if(l.gau()&&!isNaN(k.f))return k.d
if(k.f===a)return k.d
k.f=a
s=l.gaq()
for(r=t.t,q=t.j,p=t.u,o=null,n=0;n<s;++n){m=l.a
o=A.mu(o,(q.b(m)?J.I(p.a(m),n):r.a(m)).aD(a))}if(o==null)return k.d=null
return k.d=l.c.lJ(o,a)},
aM(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this.c,a=b.e.k(a0)
if(0>=a.length)return A.a(a,0)
if(A.aK(a[0])<=0)return!1
s=this.gcL()
for(a=t.ct,r=this.b,q=t.p,p=t.j.b(r),o=t.R,n=!1,m=0,l=0,k=0,j=0,i=0;i<s;++i){h=p?J.I(o.a(r),i):q.a(r)
if(h instanceof A.an)g=h.aM(a0,a1,a2)
else g=h instanceof A.bI?h.aM(a0,a1,a2):a.a(h).aM(a0,a1,a2)
if(g)if(!n){m=a1[0]
l=a1[1]
k=a1[2]
j=a1[3]
n=!0}else{f=a1[0]
if(f<m)m=f
e=a1[1]
if(e<l)l=e
d=a1[2]
if(d>k)k=d
c=a1[3]
if(c>j)j=c}}if(!n)return!1
b.ey(m,l,k,j,a0,a1)
return!0},
gi1(){var s,r=this,q=r.w
if(q===$){s=r.j0()
r.w!==$&&A.aW()
r.w=s
q=s}return q},
j0(){var s,r=this.b,q=t.p,p=t.j.b(r),o=t.R,n=0
for(;;){if(!(n<(p?J.a3(r):1)))break
s=p?J.I(o.a(r),n):q.a(r)
if(s instanceof A.bI)return!0
if(s instanceof A.M&&s.gi1())return!0;++n}return!1},
$ib2:1,
$iL:1}
A.bI.prototype={
gP(){var s,r=this,q=r.w
if(q===$){s=r.a.gP()&&r.b.a!=null&&r.c.a!=null&&r.d.a!=null&&r.e.a!=null&&(r.f.z&16)!==0
r.w!==$&&A.aW()
q=r.w=s}return q},
hK(a){var s,r=this.b.k(a)
if(0>=r.length)return A.a(r,0)
s=r[0]
if(!(s>0))return 0
return B.b.B(B.c.aA(s),0,256)},
ih(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this.f,a1=a0.a.k(a3),a2=a1.length
if(0>=a2)return A.a(a1,0)
s=a1[0]
if(1>=a2)return A.a(a1,1)
r=a1[1]
q=a0.c.k(a3)
a2=q.length
if(0>=a2)return A.a(q,0)
p=q[0]/100
if(1>=a2)return A.a(q,1)
o=q[1]/100
if(p===1)n=1
else{if(p<=0)a2=a4!==(a4<0?Math.ceil(a4):Math.floor(a4))
else a2=!1
n=a2?0:Math.pow(p,a4)}if(o===1)m=1
else{if(o<=0)a2=a4!==(a4<0?Math.ceil(a4):Math.floor(a4))
else a2=!1
m=a2?0:Math.pow(o,a4)}l=a0.f
k=a0.r
a2=l==null
j=a2||k==null?a0.b.k(a3):null
if(a2){if(0>=j.length)return A.a(j,0)
i=j[0]}else{a2=l.k(a3)
if(0>=a2.length)return A.a(a2,0)
i=a2[0]}if(k==null){if(1>=j.length)return A.a(j,1)
h=j[1]}else{a2=k.k(a3)
if(0>=a2.length)return A.a(a2,0)
h=a2[0]}a0=a0.d.k(a3)
if(0>=a0.length)return A.a(a0,0)
g=a0[0]*a4*0.017453292519943295
a0=Math.abs(g)<1e-7
f=a0?1:Math.cos(g)
e=a0?0:Math.sin(g)
d=n*f
c=m*e
b=-n*e
a=m*f
a5.$flags&2&&A.c(a5)
a5[0]=d
a5[1]=c
a5[2]=b
a5[3]=a
a5[4]=s+i*a4-d*s-b*r
a5[5]=r+h*a4-c*s-a*r},
hJ(a,b,c,d){var s,r,q=this.d.k(a)
if(0>=q.length)return A.a(q,0)
s=A.aK(q[0])
q=this.e.k(a)
if(0>=q.length)return A.a(q,0)
r=A.aK(q[0])
return B.b.B(B.c.R(b*(d<=1?s:s+(r-s)*c/(d-1))/100),0,255)},
aM(b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=this,b3=b2.hK(b4)
if(b3<=0)return!1
s=b2.y
if(!b2.a.aM(b4,s,b6))return!1
r=s[0]
q=s[1]
p=s[2]
o=s[3]
n=(r+p)*0.5
m=(q+o)*0.5
l=(p-r)*0.5
k=(o-q)*0.5
j=b2.c.k(b4)
if(0>=j.length)return A.a(j,0)
i=j[0]
h=b2.x
for(j=b3-1,g=b2.r===1,f=!1,e=0,d=0,c=0,b=0,a=0;a<b3;++a){if(b2.hJ(b4,255,a,b3)===0)continue
b2.ih(b4,(g?a:j-a)+i,h)
a0=h[0]
a1=h[2]
a2=a0*n+a1*m+h[4]
a3=h[1]
a4=h[3]
a5=a3*n+a4*m+h[5]
a6=Math.abs(a0)*l+Math.abs(a1)*k
a7=Math.abs(a3)*l+Math.abs(a4)*k
a8=a2-a6
a9=a5-a7
b0=a2+a6
b1=a5+a7
if(!f){b=b1
c=b0
d=a9
e=a8
f=!0}else{if(a8<e)e=a8
if(a9<d)d=a9
if(b0>c)c=b0
if(b1>b)b=b1}}if(!f)return!1
b5.$flags&2&&A.c(b5)
if(0>=4)return A.a(b5,0)
b5[0]=e
if(1>=4)return A.a(b5,1)
b5[1]=d
if(2>=4)return A.a(b5,2)
b5[2]=c
if(3>=4)return A.a(b5,3)
b5[3]=b
return!0}}
A.ba.prototype={
gP(){var s,r=this,q=r.d
if(q===$){s=B.a.bf(r.a,new A.k3())
r.d!==$&&A.aW()
r.d=s
q=s}return q},
gau(){var s,r=this,q=r.e
if(q===$){s=B.a.bf(r.a,new A.k2())
r.e!==$&&A.aW()
r.e=s
q=s}return q},
aD(a){var s,r,q,p,o,n,m,l,k,j=this
if(j.gau()&&!isNaN(j.x))return j.w
if(j.x===a)return j.w
j.x=a
s=j.a
r=s.length
if(r===0)return j.w=null
if(r===1){q=j.b
if(q===3||q===4)s=null
else{if(0>=r)return A.a(s,0)
s=s[0].aD(a)}return j.w=s}q=j.b
if(q===3){if(0>=r)return A.a(s,0)
return j.w=s[0].aD(a)}if(q===4){if(0>=r)return A.a(s,0)
p=s[0].aD(a)
if(p==null)return j.w=null
for(o=1;o<s.length;++o){n=s[o].aD(a)
if(n==null)return j.w=null
r=Math.max(p.a,n.a)
q=Math.max(p.b,n.b)
m=Math.min(p.c,n.c)
l=Math.min(p.d,n.d)
p=new A.bm(r,q,m,l)
if(r>=m||q>=l)return j.w=null}return j.w=p}for(k=null,o=0;o<s.length;++o)k=A.mu(k,s[o].aD(a))
return j.w=k},
$iL:1}
A.k3.prototype={
$1(a){return t.t.a(a).gP()},
$S:2}
A.k2.prototype={
$1(a){return t.t.a(a).gau()},
$S:2}
A.jS.prototype={}
A.b3.prototype={
gau(){return this.gP()},
ig(a,b){var s,r,q=this.a
if(q!=null){s=q.c
if(s!=null)r=this.gP()&&!isNaN(q.d)||q.d===a
else r=!1
if(r){r=s.a
b.$flags&2&&A.c(b)
b[0]=r
b[1]=s.b
b[2]=s.c
b[3]=s.d
return!0}}return this.bn(a,b)},
aD(a){var s=this,r=s.a
if(r==null)r=s.a=new A.jS()
if(s.gP()&&!isNaN(r.d))return r.c
if(r.d===a)return r.c
r.d=a
return r.c=s.bm(a)},
$iL:1}
A.j_.prototype={}
A.aq.prototype={
gP(){return this.c.a!=null},
bm(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this.c.k(a),f=g.length
if(f===0)return B.bN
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
if(h>q)q=h}return new A.bm(s,r,p,q)},
bn(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this.c,f=g.k(a),e=g.gip(),d=this.b
if(d==null)d=this.b=new A.j_()
if(d.a===e){g=d.b
b.$flags&2&&A.c(b)
b[0]=g
b[1]=d.c
b[2]=d.d
b[3]=d.e
return!0}g=f.length
if(g===0){b.$flags&2&&A.c(b)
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
if(h>q)q=h}b.$flags&2&&A.c(b)
if(0>=4)return A.a(b,0)
b[0]=s
d.b=s
b.$flags&2&&A.c(b)
if(1>=4)return A.a(b,1)
b[1]=r
d.c=r
b.$flags&2&&A.c(b)
if(2>=4)return A.a(b,2)
b[2]=p
d.d=p
b.$flags&2&&A.c(b)
if(3>=4)return A.a(b,3)
b[3]=q
d.e=q
d.a=e
return!0}}
A.aJ.prototype={
gP(){return this.d.a!=null&&this.e.a!=null&&this.f.a!=null},
bm(a){var s,r,q,p=this.d.k(a),o=this.e.k(a),n=o.length
if(0>=n)return A.a(o,0)
s=Math.abs(o[0]*0.5)
if(1>=n)return A.a(o,1)
r=Math.abs(o[1]*0.5)
n=p.length
if(0>=n)return A.a(p,0)
q=p[0]
if(1>=n)return A.a(p,1)
n=p[1]
return new A.bm(q-s,n-r,q+s,n+r)},
bn(a,b){var s,r,q,p=this.d.k(a),o=this.e.k(a),n=o.length
if(0>=n)return A.a(o,0)
s=Math.abs(o[0]*0.5)
if(1>=n)return A.a(o,1)
r=Math.abs(o[1]*0.5)
n=p.length
if(0>=n)return A.a(p,0)
q=p[0]
b.$flags&2&&A.c(b)
b[0]=q-s
if(1>=n)return A.a(p,1)
b[1]=p[1]-r
b[2]=p[0]+s
b[3]=p[1]+r
return!0}}
A.bt.prototype={
gP(){var s,r=this,q=!1
if(r.d.a!=null)if(r.e.a!=null)if(r.f.a!=null)if(r.r.a!=null)if(r.w.a!=null){s=r.x
s=s==null?null:s.a!=null
if(s!==!1){q=r.y
q=q==null?null:q.a!=null
q=q!==!1}}return q},
bm(a){var s,r,q,p=this,o=p.e.k(a),n=p.r.k(a)
if(0>=n.length)return A.a(n,0)
n=n[0]
s=p.w.k(a)
if(0>=s.length)return A.a(s,0)
r=Math.abs(n)*(1+Math.abs(s[0]*0.01)*0.5)
if(p.b){n=p.x
if(n==null)n=null
else{n=n.k(a)
if(0>=n.length)return A.a(n,0)
n=n[0]}if(n==null)n=0
s=p.y
if(s==null)s=null
else{s=s.k(a)
if(0>=s.length)return A.a(s,0)
s=s[0]}if(s==null)s=0
q=Math.abs(n)*(1+Math.abs(s)*0.01*0.5)
if(q>r)r=q}n=o.length
if(0>=n)return A.a(o,0)
s=o[0]
if(1>=n)return A.a(o,1)
n=o[1]
return new A.bm(s-r,n-r,s+r,n+r)},
bn(a,b){var s,r,q,p=this,o=p.e.k(a),n=p.r.k(a)
if(0>=n.length)return A.a(n,0)
n=n[0]
s=p.w.k(a)
if(0>=s.length)return A.a(s,0)
r=Math.abs(n)*(1+Math.abs(s[0]*0.01)*0.5)
if(p.b){n=p.x
if(n==null)n=null
else{n=n.k(a)
if(0>=n.length)return A.a(n,0)
n=n[0]}if(n==null)n=0
s=p.y
if(s==null)s=null
else{s=s.k(a)
if(0>=s.length)return A.a(s,0)
s=s[0]}if(s==null)s=0
q=Math.abs(n)*(1+Math.abs(s)*0.01*0.5)
if(q>r)r=q}n=o.length
if(0>=n)return A.a(o,0)
s=o[0]
b.$flags&2&&A.c(b)
b[0]=s-r
if(1>=n)return A.a(o,1)
b[1]=o[1]-r
b[2]=o[0]+r
b[3]=o[1]+r
return!0},
fl(d6,d7,d8,d9,e0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4=this,d5=t.gJ
d5.a(d7)
d5.a(d8)
t.n0.a(d9)
t.O.a(e0)
s=d4.e.k(d6)
d5=s.length
if(0>=d5)return A.a(s,0)
r=s[0]
if(1>=d5)return A.a(s,1)
q=s[1]
d5=d4.f.k(d6)
if(0>=d5.length)return A.a(d5,0)
p=d5[0]
d5=d4.r.k(d6)
if(0>=d5.length)return A.a(d5,0)
o=d5[0]
d5=d4.w.k(d6)
if(0>=d5.length)return A.a(d5,0)
n=d5[0]
d5=d4.d.k(d6)
if(0>=d5.length)return A.a(d5,0)
m=d5[0]
if(isFinite(m))l=B.c.B(m,1,1024)
else l=m>0?1024:1
if(d4.b){d5=d4.x
if(d5==null)k=null
else{d5=d5.k(d6)
if(0>=d5.length)return A.a(d5,0)
d5=d5[0]
k=d5}if(k==null)k=0
d5=d4.y
if(d5==null)j=null
else{d5=d5.k(d6)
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
a5=B.c.aA(l)*2
for(d5=Math.abs(c)<=0.0001,a6=a1!==0,a7=a5-2,a8=h*e/2,a9=a5-1,b0=Math.abs(b)<=0.0001,b1=!1,b2=0;b2<a5;++b2,a4=b3,a0=b6,a=b5,a3=b8,a2=b7){b3=b1?o:k
b4=a6&&b2===a7?a8:g
if(a6&&b2===a9)b3=a1
b5=Math.sin(i)
b6=Math.cos(i)
b7=r+b3*b6
b8=q+b3*b5
if(d5&&b0)d8.$2(b7,b8)
else{b9=A.kE(a,a0,a4)
c0=A.kE(b5,b6,b3)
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
b1=!b1}e0.$0()}else{d0=B.c.aC(l)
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
if(d5){d2=A.kE(a,a0,o)
d3=A.kE(b5,b6,o)
d9.$8(a2-d*d2.a,a3-d*d2.b,b7+d*d3.a,b8+d*d3.b,b7,b8,a2,a3)}else d8.$2(b7,b8)
i+=h}e0.$0()}}}
A.an.prototype={
gaq(){var s=this.a
return t.j.b(s)?J.a3(s):1},
bv(a){var s=this.a
return t.j.b(s)?J.I(t.u.a(s),a):t.t.a(s)},
eD(a){var s,r,q,p,o
t.oI.a(a)
s=this.a
if(t.j.b(s)){t.u.a(s)
for(r=J.z(s),q=0;q<r.gm(s);++q){p=r.h(s,q)
if(p instanceof A.O){o=p.a
while(o instanceof A.O)o=o.a
r.j(s,q,o)
p=o}a.$1(p)}}else{t.t.a(s)
if(s instanceof A.O){o=s.a
while(o instanceof A.O)o=o.a
this.a=o
p=o}else p=s
a.$1(p)}},
dt(){var s,r,q,p,o,n,m,l,k,j=this,i=j.gaq()
for(s=t.t,r=t.j,q=t.u,p=!0,o=!1,n=0;n<i;++n){m=j.a
l=r.b(m)?J.I(q.a(m),n):s.a(m)
if(p&&!l.gau())p=!1
if(!o&&A.da(l))o=!0}k=p?192:64
if(o)k|=256
s=!1
if(p)if((j.f&1)===0||j.d.a!=null){s=j.x
s=s==null?null:s.gP()
s=s!==!1}if(s)k|=512
j.f=(j.f|k)>>>0},
ghb(){if((this.f&64)===0)this.dt()
return(this.f&128)!==0},
gej(){if((this.f&64)===0)this.dt()
return(this.f&512)!==0},
gkf(){var s=this,r=s.f
if((r&1024)!==0)return s.z
s.f=(r|1024)>>>0
return s.z=s.jl(0)},
ds(){var s,r=this
r.f=(r.f|2048)>>>0
if(r.x!=null||r.gaq()!==1)return
s=r.bv(0)
while(s instanceof A.O)s=s.a
if((r.f&1)!==0){if(s instanceof A.aq&&!s.gP()&&!s.f)r.Q=s
return}if(s instanceof A.aq){if(s.gP()||!s.f)r.Q=s}else if((s instanceof A.aJ||s instanceof A.bt)&&s.gP())r.Q=s},
geM(){var s,r=this.f
if((r&1)!==0)return null
if((r&2048)===0)this.ds()
s=this.Q
return s!=null&&s.gP()?s:null},
gkT(){var s,r=this.f
if((r&1)!==0)return null
if((r&2048)===0)this.ds()
s=this.Q
return s instanceof A.aq&&!s.gP()?s:null},
gkE(){var s,r=this.f
if((r&1)===0)return null
if((r&2048)===0)this.ds()
s=this.Q
return s instanceof A.aq?s:null},
jl(a){var s,r,q,p,o,n,m=this.gaq()
for(s=t.t,r=t.j,q=t.u,p=null,o=0;o<m;++o){n=this.a
p=A.mu(p,(r.b(n)?J.I(q.a(n),o):s.a(n)).aD(a))}return p},
gP(){var s,r,q,p=this,o=null,n=!1
if(p.ghb())if(p.b.a!=null)if(p.c.a!=null)if(p.d.a!=null){s=p.w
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
n=n==null?o:n.gP()
n=n!==!1}}return n},
aM(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a.c.k(a1)
if(0>=a0.length)return A.a(a0,0)
if(A.aK(a0[0])<=0)return!1
if((a.f&1)!==0){a0=a.d.k(a1)
if(0>=a0.length)return A.a(a0,0)
s=a0[0]
if(s<=0)return!1
r=(a.f>>>4&3)===1?Math.max(1.42,a.r):1.42
q=s*0.5*r+1}else q=0
if(a.ghb()){p=a.gkf()
if(p==null)return!1
a0=p.a
a2.$flags&2&&A.c(a2)
a2[0]=a0-q
a2[1]=p.b-q
a2[2]=p.c+q
a2[3]=p.d+q
return!0}o=a.gaq()
if(o===1){if(!A.cH(a.bv(0),a1,a2,a3))return!1
if(q!==0){a0=a2[0]
a2.$flags&2&&A.c(a2)
a2[0]=a0-q
a2[1]=a2[1]-q
a2[2]=a2[2]+q
a2[3]=a2[3]+q}return!0}for(a0=t.t,n=t.j,m=t.u,l=!1,k=0,j=0,i=0,h=0,g=0;g<o;++g){f=a.a
if(!A.cH(n.b(f)?J.I(m.a(f),g):a0.a(f),a1,a2,a3))continue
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
a2.$flags&2&&A.c(a2)
if(0>=4)return A.a(a2,0)
a2[0]=k-q
if(1>=4)return A.a(a2,1)
a2[1]=j-q
if(2>=4)return A.a(a2,2)
a2[2]=i+q
if(3>=4)return A.a(a2,3)
a2[3]=h+q
return!0},
$ib2:1}
A.hC.prototype={}
A.hB.prototype={}
A.kg.prototype={
aw(a){this.cx.y+=a
if((this.w+=a)>2e5)throw A.b(B.d)},
q(){var s,r,q=this,p=q.a,o=q.b,n=q.f
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r!==32&&r!==9&&r!==10&&r!==13)break;++n}q.f=n},
H(a){var s,r=this,q=r.f
if(q<r.b){s=r.a
if(!(q>=0&&q<s.length))return A.a(s,q)
s=s[q]!==a}else s=!0
if(s)throw A.b(B.d)
r.f=q+1},
cC(){var s,r,q,p=this,o=p.a,n=p.b,m=p.f
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]!==34}else s=!0
if(s)throw A.b(B.d);++m
for(s=o.length;m<n;){r=m+1
if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
if(q===34){p.f=r
return}if(q===92){if(r>=n)throw A.b(B.d)
m=r+1}else{if(q<32)throw A.b(B.d)
m=r}}throw A.b(B.d)},
a6(){var s,r=this.a,q=this.f
if(q<this.b){if(!(q>=0&&q<r.length))return A.a(r,q)
s=r[q]!==34}else s=!0
if(s)throw A.b(B.d)
return q+1},
a5(a){var s,r,q,p=this.a,o=this.b
for(s=p.length,r=a;r<o;){if(!(r>=0&&r<s))return A.a(p,r)
q=p[r]
if(q===34){this.f=r+1
return r}if(q===92||q<32)throw A.b(B.d);++r}throw A.b(B.d)},
b3(a,b,c,d,e){var s,r,q,p=!1
if(b-a===3){s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]===c){q=a+1
if(!(q<r))return A.a(s,q)
if(s[q]===d){p=a+2
if(!(p<r))return A.a(s,p)
p=s[p]===e}}}return p},
al(a,b,c){var s,r,q,p,o=c.length
if(b-a!==o)return!1
s=this.a
for(r=s.length,q=0;q<o;++q){p=a+q
if(!(p>=0&&p<r))return A.a(s,p)
if(s[p]!==c.charCodeAt(q))return!1}return!0},
jS(){var s=this.a6()
return A.bp(this.a,s,this.a5(s))},
bF(){var s,r,q,p=this,o=p.f,n=o+4,m=p.b,l=!1
if(n<=m){s=p.a
r=s.length
if(!(o>=0&&o<r))return A.a(s,o)
if(s[o]===116){q=o+1
if(!(q<r))return A.a(s,q)
if(s[q]===114){q=o+2
if(!(q<r))return A.a(s,q)
if(s[q]===117){l=o+3
if(!(l<r))return A.a(s,l)
l=s[l]===101}}}}if(l){p.f=n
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
if(o){p.f=l
return!1}throw A.b(B.d)},
az(){var s,r,q,p=this,o=p.f,n=o+4,m=!1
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
if(o){p.f=n
return!0}return!1},
W(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.a,g=i.b,f=i.f
if(f>=g)throw A.b(B.d)
s=h.length
if(!(f>=0&&f<s))return A.a(h,f)
r=h[f]===45
if(r){q=f+1
if(q>=g)throw A.b(B.d)}else q=f
if(!(q<s))return A.a(h,q)
p=h[q]
if(p<48||p>57)throw A.b(B.d)
o=0
n=0
if(p===48){++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m>=48&&m<=57}else m=!1
if(m)throw A.b(B.d)}else while(q<g){if(!(q<s))return A.a(h,q)
l=h[q]-48
if(l<0||l>9)break
if(n<16)o=o*10+l;++n;++q}if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]===46}else m=!1
k=0
if(m){++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m<48||m>57}else m=!0
if(m)throw A.b(B.d)
while(q<g){if(!(q<s))return A.a(h,q)
l=h[q]-48
if(l<0||l>9)break
if(n<16){o=o*10+l;++k}++n;++q}}if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m===101||m===69}else m=!1
if(m){++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m===43||m===45}else m=!1
if(m)++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m<48||m>57}else m=!0
if(m)throw A.b(B.d)
for(;;){if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m>=48&&m<=57}else m=!1
if(!m)break;++q}return i.fL(f,q)}if(n>16||o>9007199254740991)return i.fL(f,q)
i.f=q
if(k===0)j=o
else{if(!(k<17))return A.a(B.ad,k)
j=o/B.ad[k]}return r?-j:j},
fL(a,b){var s=A.it(A.bp(this.a,a,b))
if(s==null||!isFinite(s))throw A.b(B.d)
this.f=b
return s},
fW(){var s=this.W()
if(Math.abs(s)>34028234663852886e22)throw A.b(B.d)
return s},
am(){var s,r,q,p,o,n,m,l=this,k=l.a,j=l.f,i=l.b
if(j>=i)throw A.b(B.d)
s=k.length
if(!(j>=0&&j<s))return A.a(k,j)
r=k[j]===45
if(r){++j
q=j>=i}else q=!1
if(q)throw A.b(B.d)
if(!(j<s))return A.a(k,j)
p=k[j]-48
if(p<0||p>9)throw A.b(B.d);++j
for(q=p!==0,o=p;n=j<i,n;){if(!(j<s))return A.a(k,j)
m=k[j]-48
if(m<0||m>9)break
if(!q||o>900719925474099)throw A.b(B.d)
o=o*10+m;++j}if(o<=9007199254740991)if(n){if(!(j<s))return A.a(k,j)
i=k[j]
i=i===46||(i|32)===101}else i=!1
else i=!0
if(i)throw A.b(B.d)
l.f=j
return r?-o:o},
h9(){var s,r,q,p=this,o=p.a,n=p.b,m=p.f
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]===45}else s=!1
if(s)++m
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]
s=s<48||s>57}else s=!0
if(s)throw A.b(B.d)
r=m+1
s=o.length
if(!(m>=0&&m<s))return A.a(o,m)
if(o[m]===48){if(r<n){if(!(r>=0&&r<s))return A.a(o,r)
q=o[r]
q=q>=48&&q<=57}else q=!1
if(q)throw A.b(B.d)
m=r}else{m=r
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q>=48&&q<=57}else q=!1
if(!q)break;++m}}if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]===46}else q=!1
if(q){++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q<48||q>57}else q=!0
if(q)throw A.b(B.d)
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q>=48&&q<=57}else q=!1
if(!q)break;++m}}if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q===101||q===69}else q=!1
if(q){++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q===43||q===45}else q=!1
if(q)++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q<48||q>57}else q=!0
if(q)throw A.b(B.d)
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q>=48&&q<=57}else q=!1
if(!q)break;++m}}p.f=m},
I(){var s,r,q,p,o,n,m,l=this,k=l.a,j=l.b,i=l.f
if(i>=j)throw A.b(B.d)
s=k.length
if(!(i>=0&&i<s))return A.a(k,i)
r=k[i]
if((r|32)!==123){if(r===34){l.cC()
return}while(++i,i<j){if(!(i<s))return A.a(k,i)
q=k[i]
if(q<=32||q===44||(q|32)===125)break}l.f=i
return}p=l.gfv()
if(p!=null){o=A.rh(p,i)
if(o!==0){l.f=i+o
return}}for(n=1;++i,i<j;){if(!(i>=0&&i<s))return A.a(k,i)
q=k[i]
if(q<91&&q!==34)continue
if(q===34)for(;;){++i
if(i<j){if(!(i<s))return A.a(k,i)
r=k[i]!==34}else r=!1
if(!r)break
if(!(i<s))return A.a(k,i)
if(k[i]===92)++i}else{r=q|32
if(r===123){if(p!=null){r=B.b.J(i,5)
if(!(r<p.length))return A.a(p,r)
m=p[r]
o=(m&31)===(i&31)?m>>>5:0
if(o!==0){i+=o-1
continue}}++n}else{if(r===125){--n
r=n===0}else r=!1
if(r){l.f=i+1
return}}}}throw A.b(B.d)},
gfv(){var s,r,q=this.db
if(q===$){s=this.b
if(s<4096||s>2097152)r=null
else r=new Uint16Array(s+31>>>5)
q=this.db=r}return q},
h_(a){var s,r,q=this.f-a
if(q<32||q>=2048)return
s=this.gfv()
if(s==null)return
r=B.b.J(a,5)
if(!(r<s.length))return A.a(s,r)
if(s[r]>>>5<q){s.$flags&2&&A.c(s)
s[r]=(q<<5|a&31)>>>0}},
b5(){var s,r,q,p,o,n,m,l=this,k=l.f,j=l.b
if(k>=j)throw A.b(B.d)
s=l.a
r=s.length
if(!(k>=0&&k<r))return A.a(s,k)
q=s[k]
if(q===34){p=k+3
o=!1
if(p<j){j=k+1
if(!(j<r))return A.a(s,j)
if(s[j]===116){k+=2
if(!(k<r))return A.a(s,k)
if(s[k]===109){if(!(p<r))return A.a(s,p)
k=s[p]===34}else k=o}else k=o}else k=o
if(k)l.cy=!0
l.cC()
return}if(q>=48&&q<=57||q===45){l.h9()
return}if(q===116||q===102){l.bF()
return}if(q===110){if(!l.az())throw A.b(B.d)
return}if(q===91){if(++l.r>256)throw A.b(B.d)
l.f=k+1
l.q()
p=l.f
if(p<j){if(!(p>=0&&p<r))return A.a(s,p)
o=s[p]===93}else o=!1
if(o){l.f=p+1;--l.r
return}for(;;){p=l.f
if(p>=j)throw A.b(B.d)
if(!(p>=0&&p<r))return A.a(s,p)
n=s[p]
if(n>=48&&n<=57||n===45)l.h9()
else l.b5()
l.q()
p=l.f
if(p>=j)throw A.b(B.d)
if(!(p>=0&&p<r))return A.a(s,p)
m=s[p]
if(m===44){l.f=p+1
l.q()
continue}if(m===93){l.f=p+1
l.h_(k);--l.r
return}throw A.b(B.d)}}if(q===123){if(++l.r>256)throw A.b(B.d);++l.f
l.q()
p=l.f
if(p<j){if(!(p>=0&&p<r))return A.a(s,p)
o=s[p]===125}else o=!1
if(o){l.f=p+1;--l.r
return}for(;;){l.cC()
l.q()
l.H(58)
l.q()
l.b5()
l.q()
p=l.f
if(p>=j)throw A.b(B.d)
if(!(p>=0&&p<r))return A.a(s,p)
m=s[p]
if(m===44){l.f=p+1
l.q()
continue}if(m===125){l.f=p+1
l.h_(k);--l.r
return}throw A.b(B.d)}}throw A.b(B.d)},
fe(){var s,r,q=this,p=q.f
if(p>=q.b)throw A.b(B.d)
s=q.a
if(!(p>=0&&p<s.length))return A.a(s,p)
r=s[p]
if(r===110){if(!q.az())throw A.b(B.d)
return}if(r===91){q.f=p+1
q.q()
q.H(93)
return}if(r===123){q.f=p+1
q.q()
q.H(125)
return}if(r===34){q.f=p+1
q.H(34)
return}throw A.b(B.d)},
ff(){var s,r,q=this
if(q.f>=q.b)throw A.b(B.d)
if(q.az())return
s=q.a
r=q.f
if(!(r>=0&&r<s.length))return A.a(s,r)
if(s[r]===102){q.bF()
return}if(q.W()!==0)throw A.b(B.d)},
kI(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=null,a1=a.b,a2=!1
if(a1>=3){s=a.a
r=s.length
if(0>=r)return A.a(s,0)
if(s[0]===239){if(1>=r)return A.a(s,1)
if(s[1]===187){if(2>=r)return A.a(s,2)
a2=s[2]===191}}}if(a2)a.f=3
a.q()
a.H(123)
a.q()
a2=a.f
if(a2<a1){s=a.a
if(!(a2>=0&&a2<s.length))return A.a(s,a2)
a2=s[a2]!==125}else a2=!1
q=a0
p=a0
o=a0
n=a0
m=a0
l=-1
k=-1
j=-1
i=-1
if(a2)for(a2=a.a,s=a2.length;;){h=a.a6()
g=a.a5(h)
a.q()
a.H(58)
a.q()
r=g-h
f=r===1
if(f){if(!(h>=0&&h<s))return A.a(a2,h)
e=a2[h]===119}else e=!1
if(e)q=a.W()
else{if(f){if(!(h>=0&&h<s))return A.a(a2,h)
e=a2[h]===104}else e=!1
if(e)p=a.W()
else{r=r===2
e=!1
if(r){if(!(h>=0&&h<s))return A.a(a2,h)
if(a2[h]===105){e=h+1
if(!(e<s))return A.a(a2,e)
e=a2[e]===112}}if(e)o=a.W()
else{e=!1
if(r){if(!(h>=0&&h<s))return A.a(a2,h)
if(a2[h]===111){e=h+1
if(!(e<s))return A.a(a2,e)
e=a2[e]===112}}if(e)n=a.W()
else{e=!1
if(r){if(!(h>=0&&h<s))return A.a(a2,h)
if(a2[h]===102){e=h+1
if(!(e<s))return A.a(a2,e)
e=a2[e]===114}}if(e)m=a.W()
else if(a.b3(h,g,100,100,100))a.ff()
else if(a.al(h,g,"layers")){j=a.f
a.b5()}else if(a.al(h,g,"assets")){l=a.f
a.b5()}else if(a.al(h,g,"comps")){k=a.f
a.b5()}else if(a.al(h,g,"fonts")||a.al(h,g,"chars")||a.al(h,g,"slots")||a.al(h,g,"props"))a.fe()
else if(a.al(h,g,"markers")){i=a.f
a.b5()}else{if(f){if(!(h>=0&&h<s))return A.a(a2,h)
f=a2[h]===118}else f=!1
if(!f){f=!1
if(r){if(!(h>=0&&h<s))return A.a(a2,h)
if(a2[h]===110){r=h+1
if(!(r<s))return A.a(a2,r)
r=a2[r]===109}else r=f}else r=f
r=r||a.b3(h,g,116,103,115)||a.al(h,g,"meta")||a.al(h,g,"metadata")||a.al(h,g,"fitz")}else r=!0
if(r)a.b5()
else throw A.b(B.d)}}}}}a.q()
r=a.f
if(r>=a1)throw A.b(B.d)
if(!(r>=0&&r<s))return A.a(a2,r)
d=a2[r]
if(d===44){a.f=r+1
a.q()
continue}if(d===125){a.f=r+1
break}throw A.b(B.d)}else a.H(125)
a.q()
if(a.f!==a1)throw A.b(B.d)
if(q==null||p==null||o==null||n==null||m==null)throw A.b(B.d)
if(j<0)throw A.b(B.d)
c=n-o
if(q<=0||p<=0||m<0.001||m>1e4||c<=0||c>36e3)throw A.b(B.d)
if(l>=0)a.ft(l)
if(k>=0)a.ft(k)
b=A.eY(a.c,B.w)
a.f1(b,q,p,o,n,m,j)
a1=a.e
if(a1.a!==0)b.si2(A.bj(new A.bi(a1,A.m(a1).i("bi<2>")),t.b))
if(i>=0)b.si7(a.jI(i))
return b},
jI(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
e.f=a
e.q()
s=e.f
r=e.b
if(s<r){q=e.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]!==91}else q=!0
if(q)return B.y
e.f=s+1
e.q()
s=e.f
if(s<r){q=e.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===93}else q=!1
if(q){e.f=s+1
return B.y}p=A.i([],t.B)
for(s=e.a,q=s.length;;){e.q()
o=e.f
if(o<r){if(!(o>=0&&o<q))return A.a(s,o)
n=s[o]===123}else n=!1
if(n){e.f=o+1
e.q()
o=e.f
if(o<r){if(!(o>=0&&o<q))return A.a(s,o)
o=s[o]!==125}else o=!1
m=null
l=null
k=0
if(o)for(;;){j=e.a6()
i=e.a5(j)
e.q()
e.H(58)
e.q()
o=i-j===2
n=!1
if(o){if(!(j>=0&&j<q))return A.a(s,j)
if(s[j]===99){n=j+1
if(!(n<q))return A.a(s,n)
n=s[n]===109}}h=!1
if(n){n=e.f
if(n<r){if(!(n>=0&&n<q))return A.a(s,n)
n=s[n]===34}else n=h}else n=h
if(n){g=e.a6()
m=A.bp(s,g,e.a5(g))}else{n=!1
if(o){if(!(j>=0&&j<q))return A.a(s,j)
if(s[j]===116){n=j+1
if(!(n<q))return A.a(s,n)
n=s[n]===109}}if(n)l=e.W()
else{n=!1
if(o){if(!(j>=0&&j<q))return A.a(s,j)
if(s[j]===100){o=j+1
if(!(o<q))return A.a(s,o)
o=s[o]===114}else o=n}else o=n
if(o){f=e.W()
if(isFinite(f)&&f>=0)k=f}else e.b5()}}e.q()
o=e.f
n=o<r
if(n){if(!(o>=0&&o<q))return A.a(s,o)
h=s[o]===44}else h=!1
if(h){e.f=o+1
e.q()
continue}if(n){if(!(o>=0&&o<q))return A.a(s,o)
n=s[o]===125}else n=!1
if(n){e.f=o+1
break}throw A.b(B.d)}else e.H(125)
if(m!=null&&l!=null&&isFinite(l))B.a.n(p,new A.cm(m,l,k))}else e.b5()
e.q()
o=e.f
n=o<r
if(n){if(!(o>=0&&o<q))return A.a(s,o)
h=s[o]===44}else h=!1
if(h){e.f=o+1
continue}if(n){if(!(o>=0&&o<q))return A.a(s,o)
s=s[o]===93}else s=!1
if(s){e.f=o+1
break}throw A.b(B.d)}return p.length===0?B.y:A.bj(p,t.bb)},
ft(a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this
a4.f=a5
a4.H(91)
a4.q()
s=a4.f
r=a4.b
if(s<r){q=a4.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===93}else q=!1
if(q){a4.f=s+1
return}for(s=a4.ay,q=a4.a,p=q.length;;){a4.H(123)
a4.q()
o=a4.f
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
f=0
e=0
d=""
c=-1
if(o)for(;;){b=a4.a6()
a=a4.a5(b)
a4.q()
a4.H(58)
a4.q()
o=a-b
a0=o===2
a1=!1
if(a0){if(!(b>=0&&b<p))return A.a(q,b)
if(q[b]===105){a1=b+1
if(!(a1<p))return A.a(q,a1)
a1=q[a1]===100}}if(a1){a2=a4.a6()
n=A.bp(q,a2,a4.a5(a2))}else if(a4.al(b,a,"layers")){m=a4.f
a4.I()}else{a1=!1
if(a0){if(!(b>=0&&b<p))return A.a(q,b)
if(q[b]===105){a1=b+1
if(!(a1<p))return A.a(q,a1)
a1=q[a1]===112}}if(a1){l=a4.W()
i=!0}else{a1=!1
if(a0){if(!(b>=0&&b<p))return A.a(q,b)
if(q[b]===111){a1=b+1
if(!(a1<p))return A.a(q,a1)
a1=q[a1]===112}}if(a1){k=a4.W()
h=!0}else{a1=!1
if(a0){if(!(b>=0&&b<p))return A.a(q,b)
if(q[b]===102){a0=b+1
if(!(a0<p))return A.a(q,a0)
a0=q[a0]===114}else a0=a1}else a0=a1
if(a0){j=a4.W()
g=!0}else{o=o===1
if(o){if(!(b>=0&&b<p))return A.a(q,b)
a0=q[b]===119}else a0=!1
if(a0)f=a4.W()
else{if(o){if(!(b>=0&&b<p))return A.a(q,b)
a0=q[b]===104}else a0=!1
if(a0)e=a4.W()
else{if(o){if(!(b>=0&&b<p))return A.a(q,b)
a0=q[b]===117}else a0=!1
if(a0){a2=a4.a6()
d=A.bp(q,a2,a4.a5(a2))}else{if(o){if(!(b>=0&&b<p))return A.a(q,b)
o=q[b]===112}else o=!1
if(o){c=a4.f
a4.cC()}else a4.I()}}}}}}}a4.q()
o=a4.f
if(!(o>=0&&o<p))return A.a(q,o)
a3=q[o]
if(a3===44){a4.f=o+1
a4.q()
continue}if(a3===125){a4.f=o+1
break}throw A.b(B.d)}else a4.H(125)
if(n==null)throw A.b(B.d)
s.j(0,n,new A.hB(m,l,k,j,i,h,g,f,e,d,c))
a4.q()
o=a4.f
if(!(o>=0&&o<p))return A.a(q,o)
a3=q[o]
if(a3===44){a4.f=o+1
a4.q()
continue}if(a3===93){a4.f=o+1
return}throw A.b(B.d)}},
f1(a,b,c,d,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.cx
f.cx=a
a.c=b
a.d=c
a.e=d
a.f=a0
a.r=a1
s=t.S
r=t.C
q=A.C(s,r)
p=A.C(r,s)
f.f=a2
f.H(91)
f.q()
s=f.f
if(s<f.b){r=f.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==93}else s=!1
if(s)for(s=f.a,r=s.length,o=0;;){f.aw(1)
f.iP(f.f,o,q,p);++o
f.q()
n=f.f
if(!(n>=0&&n<r))return A.a(s,n)
m=s[n]
if(m===44){f.f=n+1
f.q()
continue}if(m===93){f.f=n+1
break}throw A.b(B.d)}else f.H(93)
l=a.x
for(k=0;s=l.length,k<s;++k){j=l[k]
if(j.z!==0){if(k===0)throw A.b(B.d)
r=k-1
if(!(r>=0))return A.a(l,r)
i=l[r]
if(i.z!==0)throw A.b(B.d)
j.cx=i
i.cy=!0
f.aw(4)}}if(p.a!==0){for(s=new A.aZ(p,p.$ti.i("aZ<1,2>")).gK(0);s.v();){h=s.d
g=q.h(0,h.b)
if(g==null)throw A.b(B.d)
h.a.fr=g
if(++g.db===2)a.ax=!0}if(a.fs())throw A.b(B.d)}a.fT()
a.fg()
f.cx=e},
iP(c7,c8,c9,d0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5=this,c6=null
t.fC.a(c9)
t.ac.a(d0)
c5.f=c7
c5.H(123)
c5.q()
s=c5.cx
r=s.e
r===$&&A.F()
s=s.f
s===$&&A.F()
q=c5.f
if(q<c5.b){p=c5.a
if(!(q>=0&&q<p.length))return A.a(p,q)
q=p[q]!==125}else q=!1
o=c6
n=c6
m=c6
l=0
k=0
j=!1
i=0
h=1
g=c6
f=c6
e=c6
d=-1
c=-1
b=-1
if(q)for(q=c5.a,p=q.length,a=s,a0=r;;){a1=c5.a6()
a2=c5.a5(a1)
c5.q()
c5.H(58)
c5.q()
s=a2-a1
r=s===2
a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===121}}if(a3)o=c5.am()
else if(c5.b3(a1,a2,105,110,100))n=c5.am()
else if(c5.al(a1,a2,"parent"))m=c5.am()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===107){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===115}}if(a3){d=c5.f
c5.I()}else if(c5.al(a1,a2,"shapes")){c=c5.f
c5.I()}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===105){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===112}}if(a3)a0=c5.W()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===111){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===112}}if(a3)a=c5.W()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===116}}if(a3)i=c5.W()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===114}}if(a3)h=c5.W()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===98){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===109}}if(a3){l=c5.am()
if(l<0||l>16)throw A.b(B.d)}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===116}}if(a3){k=c5.am()
if(k<0||k>4)throw A.b(B.d)}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===104){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===100}}if(a3)j=c5.bF()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===109}}if(a3){if(!c5.az()){b=c5.f
c5.I()}}else{s=s===1
if(s){if(!(a1>=0&&a1<p))return A.a(q,a1)
a3=q[a1]===119}else a3=!1
if(a3)g=c5.W()
else{if(s){if(!(a1>=0&&a1<p))return A.a(q,a1)
s=q[a1]===104}else s=!1
if(s)f=c5.W()
else if(c5.al(a1,a2,"refId")){a4=c5.a6()
e=A.bp(q,a4,c5.a5(a4))}else{if(!c5.b3(a1,a2,100,100,100)){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===97){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===111}}}else s=!0
if(s)c5.ff()
else if(c5.al(a1,a2,"hasMask")){s=c5.f
if(!(s>=0&&s<p))return A.a(q,s)
if(q[s]===116)throw A.b(B.d)
c5.I()}else{s=!0
if(!c5.al(a1,a2,"masksProperties")){a3=!1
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
s=q[s]===112}else s=!1}else s=!1}}if(s)c5.fe()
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
s=q[s]===110}}if(!s)if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===99){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===116}else s=!1}else s=!1
else s=a3}else s=a3}else s=a3}else s=a3
if(s)c5.I()
else if(c5.b3(a1,a2,104,105,120))c5.am()
else throw A.b(B.d)}}}}}}}}}}}}}}c5.q()
s=c5.f
if(!(s>=0&&s<p))return A.a(q,s)
a5=q[s]
if(a5===44){c5.f=s+1
c5.q()
continue}if(a5===125){c5.f=s+1
break}throw A.b(B.d)}else{c5.H(125)
a=s
a0=r}a6=c5.f
if(h<=0)throw A.b(B.d)
s=o===0
if(!s&&o!==2&&o!==3&&o!==4)throw A.b(B.d)
a7=d>=0?c5.f4(d):$.by()
a8=c6
a9=c6
if(o===4){if(c<0)throw A.b(B.d)
b0=c5.f3(c,0)}else{if(o===2){if(e==null)throw A.b(B.d)
s=c5.e
a9=s.h(0,e)
if(a9==null){b1=c5.ay.h(0,e)
if(b1==null||b1.z<0)throw A.b(B.d)
r=b1.z
b2=A.q7(c5.a,r)
if(b2==null){c5.f=r
b3=c5.jS()
if(b3.length===0)throw A.b(B.d)
b2=A.ne(c5.d,b1.y,b3)}if(b2==null)throw A.b(B.d)
r=b1.w
b4=A.nd(b1.x,r,b2,e)
if(b4==null)throw A.b(B.d)
s.j(0,e,b4)
a9=b4}}else if(s){if(e==null)throw A.b(B.d)
b1=c5.ay.h(0,e)
if(b1==null||b1.a<0)throw A.b(B.d)
s=c5.CW
if(s.ae(0,e))throw A.b(B.d)
if(g==null){r=c5.cx.c
r===$&&A.F()
b5=r}else b5=g
if(f==null){r=c5.cx.d
r===$&&A.F()
b6=r}else b6=f
b7=b1.e?b1.b:0
if(b1.f)b8=b1.c
else{r=c5.cx
q=r.f
q===$&&A.F()
r=r.e
r===$&&A.F()
b8=b7+(q-r)}if(b8>b7)b9=b8
else{r=c5.cx
q=r.f
q===$&&A.F()
r=r.e
r===$&&A.F()
b9=b7+(q-r)}if(b1.r)c0=b1.d
else{r=c5.cx.r
r===$&&A.F()
c0=r}if(c0<0.001||c0>1e4)throw A.b(B.d)
c1=new A.dI([e,b5,b6,b7,b9])
r=c5.ch
c2=r.h(0,c1)
if(c2==null){s.n(0,e)
c2=A.eY(c5.c,B.w)
q=c5.cx.r
q===$&&A.F()
c5.f1(c2,b5,b6,b7,b9,q,b1.a)
s.M(0,e)
r.j(0,c1,c2)
r=c5.cx
r.y=r.y+c2.y
a8=c2}else{c5.aw(c2.y)
a8=new A.d0(c6,c6,c6,new A.Z(t.g)).bQ(c2)}s=c5.cx
s.z=B.M.d6(s.z,a8.z)}b0=c6}c3=A.r2(a7,b0,a0,a,j,l,c6,a8,c6,c6,a9,c6,c6,k,i,h,b>=0?c5.Z(b,1):c6,!1)
B.a.n(c5.cx.x,c3)
c4=n==null?c8:n
if(c9.ab(c4))throw A.b(B.d)
c9.j(0,c4,c3)
if(m!=null)d0.j(0,c3,m)
c5.f=a6},
f4(b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=this,b1=null
b0.f=b2
b0.H(123)
b0.q()
s=b0.f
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
if(s)for(s=b0.a,r=s.length;;){j=b0.a6()
i=b0.a5(j)
b0.q()
b0.H(58)
b0.q()
h=i-j
g=h===1
if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===97}else f=!1
if(f){q=b0.f
b0.I()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===112}else f=!1
if(f){p=b0.f
b0.I()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===115}else f=!1
if(f){o=b0.f
b0.I()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===114}else f=!1
if(f){n=b0.f
b0.I()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
g=s[j]===111}else g=!1
if(g){m=b0.f
b0.I()}else{h=h===2
g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===115){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===107}}if(g){l=b0.f
b0.I()}else{g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===115){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===97}}if(g){k=b0.f
b0.I()}else{g=!1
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
h=h||b0.b3(j,i,99,105,120)}else h=f}else h=f}else h=f}else h=f}else h=f
if(h)b0.I()
else throw A.b(B.d)}}}}}}}b0.q()
h=b0.f
if(!(h>=0&&h<r))return A.a(s,h)
e=s[h]
if(e===44){b0.f=h+1
b0.q()
continue}if(e===125){b0.f=h+1
break}throw A.b(B.d)}else b0.H(125)
d=l<0?$.W():b0.Z(l,1)
c=k<0?$.W():b0.Z(k,1)
b=$.bd()
a=b1
a0=b1
if(p>=0){a1=b0.kv(p)
if(a1!=null){a=a1.a
a0=a1.b
a2=b}else a2=b0.by(p,2,!0)}else a2=b
a3=q<0?b:b0.by(q,2,!0)
a4=o<0?$.cL():b0.iW(o,2,100)
a5=n<0?$.W():b0.Z(n,1)
a6=m<0?$.aX():b0.Z(m,1)
s=$.W()
a7=d===s?b1:d
a8=c===s?b1:c
if(a3===b&&a2===b&&a4===$.cL()&&a5===s&&a6===$.aX()&&a==null&&a0==null&&a7==null&&a8==null)return $.by()
a9=A.hE(a3,a2,a4,a5,a6,a,a0,a7,a8,!1)
return b0.cx.fu(a9)},
kv(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null
g.f=a
s=g.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]!==123)return f
g.f=a+1
g.q()
q=g.f
if(q<g.b){if(!(q>=0&&q<r))return A.a(s,q)
q=s[q]!==125}else q=!1
p=!1
o=-1
n=-1
if(q)for(;;){m=g.a6()
l=g.a5(m)
g.q()
g.H(58)
g.q()
q=l-m
k=q===1
if(k){if(!(m>=0&&m<r))return A.a(s,m)
j=s[m]===115}else j=!1
if(j){q=g.f
if(!(q>=0&&q<r))return A.a(s,q)
if(s[q]===116)p=g.bF()
else return f}else{if(k){if(!(m>=0&&m<r))return A.a(s,m)
j=s[m]===120}else j=!1
if(j){o=g.f
g.I()}else{if(k){if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]===121}else k=!1
if(k){n=g.f
g.I()}else{k=!1
if(q===2){if(!(m>=0&&m<r))return A.a(s,m)
if(s[m]===105){q=m+1
if(!(q<r))return A.a(s,q)
q=s[q]===120}else q=k}else q=k
if(q)g.I()
else return f}}}g.q()
q=g.f
if(!(q>=0&&q<r))return A.a(s,q)
i=s[q]
if(i===44){g.f=q+1
g.q()
continue}if(i===125){g.f=q+1
break}throw A.b(B.d)}if(!p)return f
h=o<0?$.W():g.Z(o,1)
return new A.w(h,n<0?$.W():g.Z(n,1))},
f3(a,b){var s,r,q,p,o,n,m,l,k=this
if(b>64)throw A.b(B.d)
k.f=a
k.H(91)
k.q()
s=k.dx
if(b===s.length){B.a.n(s,A.i([],t.o))
B.a.n(k.dy,A.i([],t.Q))}if(!(b<s.length))return A.a(s,b)
r=s[b]
s=k.dy
if(!(b<s.length))return A.a(s,b)
q=s[b]
s=k.f
if(s<k.b){p=k.a
if(!(s>=0&&s<p.length))return A.a(p,s)
s=p[s]!==93}else s=!1
o=null
if(s)for(s=k.a,p=s.length;;){k.aw(1)
o=k.iR(k.f,b,r,q)
k.q()
n=k.f
if(!(n>=0&&n<p))return A.a(s,n)
m=s[n]
if(m===44){k.f=n+1
k.q()
continue}if(m===93){k.f=n+1
break}throw A.b(B.d)}else k.H(93)
s=o==null?$.by():o
l=new A.M(A.hr(r),A.jU(q),s)
B.a.p(r)
B.a.p(q)
if(b===0&&k.cy)A.nM(l)
return l},
eY(a,b){var s,r,q,p,o
t.lI.a(b)
if(a instanceof A.O){B.a.n(b,a)
this.aw(1)}else if(a instanceof A.M){s=t.t
r=t.j
q=t.u
p=0
for(;;){o=a.a
if(!(p<(r.b(o)?J.a3(o):1)))break
o=a.a
this.eY(r.b(o)?J.I(q.a(o),p):s.a(o),b);++p}}},
iR(f9,g0,g1,g2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7=this,f8=null
t.u.a(g1)
t.R.a(g2)
f7.f=f9
f7.H(123)
f7.q()
s=f7.f
r=f7.b
if(s<r){q=f7.a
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
if(s)for(s=f7.a,q=s.length;;){b4=f7.a6()
b5=f7.a5(b4)
f7.q()
f7.H(58)
f7.q()
b6=b5-b4
b7=b6===2
b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===116){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===121}}if(b8){p=f7.a6()
o=f7.a5(p)}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===104){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===100}}if(b8)n=f7.bF()
else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===98){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===109}}if(b8){b9=f7.am()
if(b9<0||b9>16)throw A.b(B.d)}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===107){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===115}}if(b8){d=f7.f
f7.I()}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===116}}if(b8){c=f7.f
f7.I()}else{b6=b6===1
if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===99}else b8=!1
if(b8){b=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===111}else b8=!1
if(b8){a=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===119}else b8=!1
if(b8){a0=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===112}else b8=!1
if(b8){a1=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===115}else b8=!1
if(b8){a2=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===114}else b8=!1
if(b8){b6=f7.f
if(!(b6>=0&&b6<q))return A.a(s,b6)
if(s[b6]===123){f7.I()
a3=b6}else l=f7.am()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===101}else b8=!1
if(b8){a4=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===103}else b8=!1
if(b8){a5=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===104}else b8=!1
if(b8){a6=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===97}else b8=!1
if(b8){a7=f7.f
f7.I()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===100}else b8=!1
if(b8){b6=f7.f
if(!(b6>=0&&b6<q))return A.a(s,b6)
if(s[b6]===91){f7.I()
a8=b6}else m=f7.am()}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===108){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===99}}if(b8)k=f7.am()
else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===108){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===106}}if(b8)j=f7.am()
else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===108}}if(b8)i=f7.W()
else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===116}else b8=!1
if(b8)h=f7.am()
else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b6=s[b4]===109}else b6=!1
if(b6)g=f7.am()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===109}}if(b6)f=f7.am()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===121}}if(b6)e=f7.am()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===112){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===116}}if(b6){a9=f7.f
f7.I()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===111){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===114}}if(b6){b0=f7.f
f7.I()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===111){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===115}}if(b6){b1=f7.f
f7.I()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===114}}if(b6){b2=f7.f
f7.I()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===115}}if(b6){b3=f7.f
f7.I()}else{b6=!1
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
b6=s[b6]===112}}if(!b6)if(!f7.b3(b4,b5,99,105,120))if(!f7.b3(b4,b5,105,110,100)){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===108}}b6=b6||f7.b3(b4,b5,115,107,0)}else b6=b8
else b6=b8
else b6=b8}else b6=b8}else b6=b8}else b6=b8
if(b6)f7.I()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===107}}if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===97}}}else b6=!0
if(b6)f7.I()
else throw A.b(B.d)}}}}}}}}}}}}}}}}}}}}}}}}}}}}}f7.q()
b6=f7.f
if(!(b6>=0&&b6<q))return A.a(s,b6)
c0=s[b6]
if(c0===44){f7.f=b6+1
f7.q()
continue}if(c0===125){f7.f=b6+1
break}throw A.b(B.d)}else f7.H(125)
c1=f7.f
if(p<0||o-p!==2)throw A.b(B.d)
s=f7.a
q=s.length
if(!(p>=0&&p<q))return A.a(s,p)
c2=s[p]
b6=p+1
if(!(b6<q))return A.a(s,b6)
c3=s[b6]
b6=c2===116
if(b6&&c3===114){f7.q()
b6=f7.f
if(b6<r){if(!(b6>=0&&b6<q))return A.a(s,b6)
s=s[b6]!==93}else s=!0
if(s)throw A.b(B.d)
c4=f7.f4(f9)
f7.f=c1
return c4}s=c2===103
if(s&&c3===114){if(c<0)throw A.b(B.d)
c5=f7.f3(c,g0+1)
if(!n){B.a.n(g1,c5)
B.a.n(g2,c5)}f7.f=c1
return f8}r=c2===115
if(r&&c3===104){if(d<0)throw A.b(B.d)
f7.fr=null
c6=f7.iV(d,0,!0)
s=f7.fr
c7=s!==!1
c8=f7.fx
f7.fx=null
c9=f7.cx.eX(c6,c7,c8)
f7.aw(B.b.S(c6.gbO(),6))
d0=new A.aq(c6,c7,c9,m===3)
if(!n)B.a.n(g1,f7.cy?new A.O(d0):d0)
f7.f=c1
return f8}if(!(c2===102&&c3===108))q=r&&c3===116
else q=!0
if(q){if(r)f7.cx.z=!0
if(k<1||k>3||j<1||j>3)throw A.b(B.d)
d1=b<0?$.lB():f7.iT(b,3,!0)
d2=a<0?$.aX():f7.Z(a,1)
d3=a0<0?$.dg():f7.Z(a0,1)
d4=r&&a8>=0?f7.f2(a8):f8
if(!n){f7.aw(g1.length+2)
B.a.n(g2,A.nW(g1,d1,d2,d3,r,l===2,k,j,i,f8,d4,f8))}else f7.aw(2)
f7.f=c1
return f8}if(s)s=c3===102||c3===115
else s=!1
if(s){d5=c3===115
if(d5)f7.cx.z=!0
if(k<1||k>3||j<1||j>3)throw A.b(B.d)
if(a5<0)throw A.b(B.d)
d6=f7.iO(h,a5,a2,a4,a6,a7)
d2=a<0?$.aX():f7.Z(a,1)
d3=a0<0?$.dg():f7.Z(a0,1)
d4=d5&&a8>=0?f7.f2(a8):f8
if(!n){f7.aw(g1.length+2)
B.a.n(g2,A.nW(g1,$.lB(),d2,d3,d5,l===2,k,j,i,f8,d4,d6))}else f7.aw(2)
f7.f=c1
return f8}if(!(c2===114&&c3===99))s=c2===101&&c3===108
else s=!0
if(s){d7=c2===101
d8=a1<0?$.bd():f7.by(a1,2,!0)
d9=a2<0?$.bd():f7.Z(a2,2)
e0=d7||a3<0?$.W():f7.Z(a3,1)
if(!n){f7.aw(8)
s=new A.aJ(d7,m===3,d8,d9,e0)
B.a.n(g1,f7.cy?new A.O(s):s)}f7.f=c1
return f8}if(r&&c3===114){e1=e!==2
if(a9<0){s=f7.cx
r=s.fr
e2=(r==null?s.fr=A.kd():r).ek(5)}else e2=f7.Z(a9,1)
d8=a1<0?$.bd():f7.by(a1,2,!0)
e3=a3<0?$.W():f7.Z(a3,1)
e4=b0<0?$.W():f7.Z(b0,1)
e5=b1<0?$.W():f7.Z(b1,1)
e6=e1&&b2>=0?f7.Z(b2,1):f8
e7=e1&&b3>=0?f7.Z(b3,1):f8
if(!n){f7.aw(12)
s=new A.bt(e1,m===3,e2,d8,e3,e4,e5,e6,e7)
B.a.n(g1,f7.cy?new A.O(s):s)}f7.f=c1
return f8}if(b6&&c3===109){if(g!==1&&g!==2)throw A.b(B.d)
e8=a2<0?$.W():f7.Z(a2,1)
e9=a4<0?$.aX():f7.Z(a4,1)
f0=a<0?$.W():f7.Z(a,1)
if(!n&&g1.length!==0){f1=A.i([],t.lQ)
for(s=g1.length,f2=0;f2<g1.length;g1.length===s||(0,A.a6)(g1),++f2)f7.eY(g1[f2],f1)
if(f1.length!==0){s=A.i([],t.o)
for(r=f1.length,f2=0;q=f1.length,f2<q;f1.length===r||(0,A.a6)(f1),++f2)s.push(f1[f2].a)
f3=A.nZ(s,e8,e9,f0,g===2)
for(f4=0;f4<q;++f4)f1[f4].a=new A.bw(f3,f4)}}f7.aw(1)
f7.f=c1
return f8}if(c2===109&&c3===109){if(f<1||f>5)throw A.b(B.d)
if(!n&&g1.length!==0){f7.aw(g1.length+1)
f5=A.i([],t.o)
for(f4=0;f4<g1.length;++f4){f6=g1[f4]
if(f6 instanceof A.M){if((f6.d&1)===0)f6.bC()
s=(f6.d&2)!==0}else s=!0
if(s)B.a.n(f5,f6)}B.a.p(g1)
s=f5.length
if(s===1){if(f!==3){if(0>=s)return A.a(f5,0)
B.a.n(g1,f5[0])}}else if(s>1){s=A.nQ(f5,f)
B.a.n(g1,f7.cy?new A.O(s):s)}}else f7.aw(1)
f7.f=c1
return f8}throw A.b(B.d)},
f2(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this
c.f=a
c.H(91)
c.q()
s=c.f
r=c.b
if(s<r){q=c.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===93}else q=!1
if(q){c.f=s+1
return null}p=A.i([],t.e)
for(s=c.a,q=s.length,o=null;;){c.H(123)
c.q()
n=c.f
if(n<r){if(!(n>=0&&n<q))return A.a(s,n)
n=s[n]!==125}else n=!1
m=-1
l=-1
if(n)for(;;){k=c.a6()
j=c.a5(k)
c.q()
c.H(58)
c.q()
n=j-k
i=n===1
if(i){if(!(k>=0&&k<q))return A.a(s,k)
h=s[k]===110}else h=!1
if(h){g=c.a6()
if(c.a5(g)-g!==1)throw A.b(B.d)
if(!(g>=0&&g<q))return A.a(s,g)
m=s[g]}else{if(i){if(!(k>=0&&k<q))return A.a(s,k)
i=s[k]===118}else i=!1
if(i){l=c.f
c.I()}else{i=!1
if(n===2){if(!(k>=0&&k<q))return A.a(s,k)
if(s[k]===110){n=k+1
if(!(n<q))return A.a(s,n)
n=s[n]===109}else n=i}else n=i
if(n)c.I()
else throw A.b(B.d)}}c.q()
n=c.f
if(!(n>=0&&n<q))return A.a(s,n)
f=s[n]
if(f===44){c.f=n+1
c.q()
continue}if(f===125){c.f=n+1
break}throw A.b(B.d)}else c.H(125)
e=c.f
d=l<0?$.W():c.Z(l,1)
c.f=e
if(m===111){if(o!=null)throw A.b(B.d)
o=d}else if(m===((p.length&1)===0?100:103))B.a.n(p,d)
else throw A.b(B.d)
c.q()
n=c.f
if(!(n>=0&&n<q))return A.a(s,n)
f=s[n]
if(f===44){c.f=n+1
c.q()
continue}if(f===93){c.f=n+1
break}throw A.b(B.d)}s=p.length
if(s===0)return null
if((s&1)===1)B.a.n(p,B.a.ga8(p))
return A.m9(p,o==null?$.W():o)},
iO(a,b,c,d,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
if(a!==1&&a!==2)throw A.b(B.d)
e.f=b
e.H(123)
e.q()
s=e.f
if(s<e.b){r=e.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=null
p=-1
if(s)for(s=e.a,r=s.length;;){o=e.a6()
n=e.a5(o)
e.q()
e.H(58)
e.q()
m=n-o===1
if(m){if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]===112}else l=!1
if(l)q=e.am()
else{if(m){if(!(o>=0&&o<r))return A.a(s,o)
m=s[o]===107}else m=!1
if(m){p=e.f
e.I()}else throw A.b(B.d)}e.q()
m=e.f
if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]
if(k===44){e.f=m+1
e.q()
continue}if(k===125){e.f=m+1
break}throw A.b(B.d)}else e.H(125)
if(q==null||q<=0||p<0)throw A.b(B.d)
j=e.iU(p,-1,q)
i=c<0?$.bd():e.by(c,2,!0)
h=d<0?$.bd():e.by(d,2,!0)
g=a0<0?null:e.Z(a0,1)
f=a1<0?null:e.Z(a1,1)
return A.mb(q,j,i,h,a===2,g,f)},
jU(a,b,c,d){var s,r,q,p,o,n=this,m=n.fr
if(m==null)m=n.fr=d
s=n.fx
if(s==null){if(d===m)return
r=c*2
s=n.fx=new Uint8Array(r)
for(q=0;q<a;++q){p=q*2
o=m?1:2
if(!(p<r))return A.a(s,p)
s[p]=o}if(b){p=a*2
o=m?1:2
if(!(p>=0&&p<r))return A.a(s,p)
s[p]=o}}r=b?1:0
r=a*2+r
p=d?1:2
s.$flags&2&&A.c(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=p},
bz(a,b,c,d,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
e.f=a
e.H(123)
e.q()
s=e.f
if(s<e.b){r=e.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=null
p=-1
o=0
n=0
if(s)for(s=e.a,r=s.length;;){m=e.a6()
l=e.a5(m)
e.q()
e.H(58)
e.q()
k=l-m
j=k===1
if(j){if(!(m>=0&&m<r))return A.a(s,m)
i=s[m]===97}else i=!1
if(i){q=e.am()
if(q!==0&&q!==1)throw A.b(B.d)}else{if(j){if(!(m>=0&&m<r))return A.a(s,m)
i=s[m]===107}else i=!1
if(i){if(p>=0)throw A.b(B.d)
p=e.f
if(!(p>=0&&p<r))return A.a(s,p)
if(s[p]===91){e.f=p+1
e.q()
k=e.f
if(!(k>=0&&k<r))return A.a(s,k)
if(s[k]===123)k=q===1||e.jC(k)
else k=!1
if(k){h=e.j3(p)
o=h.a
n=h.b}else{e.f=p
e.I()}}else e.I()}else{if(j){if(!(m>=0&&m<r))return A.a(s,m)
i=s[m]===120}else i=!1
if(i){k=e.f
if(!(k>=0&&k<r))return A.a(s,k)
if(s[k]===34){g=e.a6()
if(e.a5(g)!==g)throw A.b(B.d)}else if(!e.az())throw A.b(B.d)}else{i=!1
if(k===2){if(!(m>=0&&m<r))return A.a(s,m)
if(s[m]===105){k=m+1
if(!(k<r))return A.a(s,k)
k=s[k]===120}else k=i}else k=i
if(!k)if(j){if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]===108}else k=!1
else k=!0
if(k)e.I()
else throw A.b(B.d)}}}e.q()
k=e.f
if(!(k>=0&&k<r))return A.a(s,k)
f=s[k]
if(f===44){e.f=k+1
e.q()
continue}if(f===125){e.f=k+1
break}throw A.b(B.d)}else e.H(125)
if(p<0)throw A.b(B.d)
if(o===0){if(q===1)throw A.b(B.d)
return e.iS(p,b,c,d,a0,a2)}return e.iN(p,o,n,b,c,d,a0,a1,a2)},
Z(a,b){return this.bz(a,b,!1,0,!1,!1,0)},
iV(a,b,c){return this.bz(a,b,!1,0,c,!1,0)},
iT(a,b,c){return this.bz(a,b,c,0,!1,!1,0)},
by(a,b,c){return this.bz(a,b,!1,0,!1,c,0)},
iU(a,b,c){return this.bz(a,b,!1,c,!1,!1,0)},
iW(a,b,c){return this.bz(a,b,!1,0,!1,!1,c)},
jC(a){var s,r,q,p,o,n,m=this,l=m.f
m.f=a+1
m.q()
s=m.f
r=m.b
if(s<r){q=m.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]===125}else s=!1
if(s){m.f=l
return!1}for(s=m.a,q=s.length;m.f<r;){p=m.a6()
o=m.a5(p)
m.q()
m.H(58)
m.q()
if(o-p===1){if(!(p>=0&&p<q))return A.a(s,p)
n=s[p]===116}else n=!1
if(n){s=m.az()
m.f=l
return!s}m.I()
m.q()
n=m.f
if(n>=r)break
if(!(n>=0&&n<q))return A.a(s,n)
if(s[n]===44){m.f=n+1
m.q()
continue}break}m.f=l
return!1},
iS(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k=this,j=null
k.f=a
if(e){s=k.cm(a,j,0,-1,-1,!1,0)
r=new Float32Array(s)
B.e.A(r,0,s,k.x)
return new A.E(r,j,c?2:0)}if(d>0){s=k.cn(a,d,j,0)
r=new Float32Array(s)
B.e.A(r,0,s,k.x)
return new A.E(r,j,c?2:0)}q=k.cx
p=q.fr
if(p==null)p=q.fr=A.kd()
q=k.a
if(!(a>=0&&a<q.length))return A.a(q,a)
if(q[a]===91){o=k.bW()
if(o<b)throw A.b(B.d)
if(b===1){q=k.x
if(0>=q.length)return A.a(q,0)
return p.bK(q[0],c)}if(b===2){if(o>2&&k.y!==f)throw A.b(B.d)
q=k.x
n=q.length
if(0>=n)return A.a(q,0)
m=q[0]
if(1>=n)return A.a(q,1)
return p.d0(m,q[1],c)}q=k.x
n=q.length
if(0>=n)return A.a(q,0)
m=q[0]
if(1>=n)return A.a(q,1)
l=q[1]
if(2>=n)return A.a(q,2)
return p.d1(m,l,q[2],c)}else{if(b!==1)throw A.b(B.d)
return p.bK(k.fW(),c)}},
bW(){var s,r,q,p,o,n,m,l,k=this
k.H(91)
k.q()
s=k.f
if(s<k.b){r=k.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]===93}else r=!1
if(r){k.f=s+1
return 0}for(s=k.a,r=s.length,q=0;;){p=k.W()
if(Math.abs(p)>34028234663852886e22)throw A.b(B.d)
o=k.x
n=o.length
if(q>=n){m=new Float32Array(n*2)
B.e.A(m,0,q,o)
k.x=m
o=m}if(q===2)k.y=p
o.$flags&2&&A.c(o)
if(!(q<o.length))return A.a(o,q)
o[q]=p;++q
k.q()
o=k.f
if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]
if(l===44){k.f=o+1
k.q()
continue}if(l===93){k.f=o+1
return q}throw A.b(B.d)}},
cm(a,b,c,d,e,f,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
g.f=a
s=g.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]===91
if(q){g.f=a+1
g.q()}g.H(123)
g.q()
p=g.f
if(p<g.b){if(!(p>=0&&p<r))return A.a(s,p)
p=s[p]!==125}else p=!1
o=null
n=0
if(p)for(m=d;;){l=g.a6()
k=g.a5(l)
g.q()
g.H(58)
g.q()
p=k-l===1
if(p){if(!(l>=0&&l<r))return A.a(s,l)
j=s[l]===99}else j=!1
if(j)o=g.bF()
else if(p){if(!(l>=0&&l<r))return A.a(s,l)
switch(s[l]){case 118:p=0
break
case 105:p=2
break
case 111:p=4
break
default:p=A.k(B.d)}j=B.b.dJ(1,p)
if((n&j)>>>0!==0)throw A.b(B.d)
n=(n|j)>>>0
i=g.jR(b,c,p,m)
if(m>=0&&i*6!==m)throw A.b(B.d)
m=i*6}else throw A.b(B.d)
g.q()
p=g.f
if(!(p>=0&&p<r))return A.a(s,p)
h=s[p]
if(h===44){g.f=p+1
g.q()
continue}if(h===125){g.f=p+1
break}throw A.b(B.d)}else{g.H(125)
m=d}if(q){g.q()
g.H(93)}if(o==null||n!==21)throw A.b(B.d)
g.jU(e,f,a0,o)
return m},
jR(a,b,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this
c.H(91)
c.q()
s=c.f
if(s<c.b){r=c.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]===93}else r=!1
if(r){c.f=s+1
return 0}s=a==null
q=s?c.x:a
p=a1>=0?B.b.S(a1,6):-1
for(r=c.a,o=r.length,n=p>=0,m=0;;){c.H(91)
c.q()
l=c.W()
if(Math.abs(l)>34028234663852886e22)A.k(B.d)
c.q()
c.H(44)
c.q()
k=c.W()
if(Math.abs(k)>34028234663852886e22)A.k(B.d)
c.q()
c.H(93)
if(n&&m>=p)throw A.b(B.d)
j=b+m*6
if(s&&j+6>q.length){i=q.length
h=i*2
for(g=j+6;h<g;)h*=2
f=new Float32Array(h)
B.e.A(f,0,i,q)
c.x=f
q=f}e=j+a0
q.$flags&2&&A.c(q)
i=q.length
if(!(e>=0&&e<i))return A.a(q,e)
q[e]=l
g=e+1
if(!(g<i))return A.a(q,g)
q[g]=k;++m
c.q()
g=c.f
if(!(g>=0&&g<o))return A.a(r,g)
d=r[g]
if(d===44){c.f=g+1
c.q()
continue}if(d===93){c.f=g+1
return m}throw A.b(B.d)}},
cn(a,b,c,d){var s,r,q=this
q.f=a
s=q.bW()
r=b*4
if(s<r||(s-r&1)===1)throw A.b(B.d)
A.or(q.x,0,b)
if(c!=null){r=d+s
if(r>c.length)throw A.b(B.d)
B.e.A(c,d,r,q.x)}return s},
dh(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k=this
k.f=a
s=e==null?k.x:e
r=k.a
if(!(a>=0&&a<r.length))return A.a(r,a)
if(r[a]===91){q=k.bW()
if(q<b)throw A.b(B.d)
if(b===2&&q>2&&k.y!==c)throw A.b(B.d)
for(r=k.x,p=r.length,o=s.$flags|0,n=0;n<b;++n){m=f+n
if(!(n<p))return A.a(r,n)
l=r[n]
o&2&&A.c(s)
if(!(m>=0&&m<s.length))return A.a(s,m)
s[m]=l}return b}else{if(b!==1)throw A.b(B.d)
r=k.fW()
s.$flags&2&&A.c(s)
if(!(f>=0&&f<s.length))return A.a(s,f)
s[f]=r
return 1}},
fV(a,b){var s,r,q,p,o,n,m,l=this
l.f=a
s=l.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]===91){l.f=a+1
l.q()
q=l.f
if(q<l.b){if(!(q>=0&&q<r))return A.a(s,q)
q=s[q]===93}else q=!1
if(q)throw A.b(B.d)
for(p=0;;p=n){o=l.W()
if(p>=8)throw A.b(B.d)
n=p+1
b.$flags&2&&A.c(b)
if(!(p<8))return A.a(b,p)
b[p]=o
l.q()
q=l.f
if(!(q>=0&&q<r))return A.a(s,q)
m=s[q]
if(m===44){l.f=q+1
l.q()
continue}if(m===93){l.f=q+1
return n}throw A.b(B.d)}}else{s=l.W()
b.$flags&2&&A.c(b)
b[0]=s
return 1}},
fd(a){var s,r=this.cx,q=r.k1,p=a*4
if(q==null||q.length<p){s=Math.max(64,p)
q=r.k1=new Float32Array(s)}else B.e.ar(q,0,p,0)
return q},
j3(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
g.f=a
g.H(91)
g.q()
s=g.f
r=g.b
if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]===93}else s=!1
if(s)throw A.b(B.d)
for(s=g.a,q=s.length,p=0,o=0;;){++p
g.H(123)
g.q()
n=g.f
if(n<r){if(!(n>=0&&n<q))return A.a(s,n)
n=s[n]!==125}else n=!1
m=!1
l=!1
if(n)for(;;){k=g.a6()
j=g.a5(k)
g.q()
g.H(58)
g.q()
n=j-k===1
if(n){if(!(k>=0&&k<q))return A.a(s,k)
i=s[k]===101}else i=!1
if(i){if(!g.az()){g.I()
m=!0}}else{if(n){if(!(k>=0&&k<q))return A.a(s,k)
n=s[k]===104}else n=!1
if(n){if(!g.az())l=g.W()===1}else g.I()}g.q()
n=g.f
if(!(n>=0&&n<q))return A.a(s,n)
h=s[n]
if(h===44){g.f=n+1
g.q()
continue}if(h===125){g.f=n+1
break}throw A.b(B.d)}else g.H(125)
if(m)++o
g.q()
n=g.f++
if(!(n>=0&&n<q))return A.a(s,n)
h=s[n]
if(h===93){if(m&&!l)throw A.b(B.d)
break}if(h!==44)throw A.b(B.d)
g.q()}return new A.w(p,o)},
iN(i0,i1,i2,i3,i4,i5,i6,i7,i8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5=this,h6=null,h7=i0+1,h8=h5.cx,h9=h8.fy
if(h9==null||h9.length<i1){s=Math.max(16,i1)
h9=h8.fy=new Float64Array(s)}r=h8.go
q=i1*3
if(r==null||r.length<q){s=Math.max(48,q)
r=h8.go=new Int32Array(s)}p=A.bH()
o=A.bH()
n=A.bH()
m=A.bH()
for(h8=2*i1,s=r.$flags|0,l=i1-1,k=i5>0,j=h9.$flags|0,i=h5.b,h=h5.a,g=h.length,f=h9.length,e=i3===2,d=!e,c=i1+i2,b=h5.c.d,a=i1===1,a0=h5.at,a1=h5.as,a2=h5.Q,a3=h5.z,a4=t.S,a5=t.K,a6=i1,a7=h6,a8=!1,a9=0,b0=!1,b1=!0,b2=0,b3=0,b4=0;b4<i1;++b4){h5.f=h7
h5.q()
h5.H(123)
h5.q()
b5=h5.f
if(b5<i){if(!(b5>=0&&b5<g))return A.a(h,b5)
b5=h[b5]!==125}else b5=!1
b6=0/0
b7=-1
b8=-1
b9=-1
c0=-1
c1=-1
c2=-1
c3=!1
if(b5)for(;;){c4=h5.a6()
c5=h5.a5(c4)
h5.q()
h5.H(58)
h5.q()
b5=c5-c4
c6=b5===1
if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===116}else c7=!1
if(c7)b6=h5.W()
else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===115}else c7=!1
if(c7){if(!h5.az()){b7=h5.f
h5.I()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===101}else c7=!1
if(c7){if(!h5.az()){b8=h5.f
h5.I()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===104}else c7=!1
if(c7){if(!h5.az())c3=h5.W()===1}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===111}else c7=!1
if(c7){if(!h5.az()){b9=h5.f
h5.I()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===105}else c7=!1
if(c7){if(!h5.az()){c0=h5.f
h5.I()}}else{b5=b5===2
c7=!1
if(b5){if(!(c4>=0&&c4<g))return A.a(h,c4)
if(h[c4]===116){c7=c4+1
if(!(c7<g))return A.a(h,c7)
c7=h[c7]===111}}if(c7){if(!h5.az()){c1=h5.f
h5.I()}}else{c7=!1
if(b5){if(!(c4>=0&&c4<g))return A.a(h,c4)
if(h[c4]===116){b5=c4+1
if(!(b5<g))return A.a(h,b5)
b5=h[b5]===105}else b5=c7}else b5=c7
if(b5){if(!h5.az()){c2=h5.f
h5.I()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
b5=h[c4]===110}else b5=!1
if(b5)h5.I()
else throw A.b(B.d)}}}}}}}}h5.q()
b5=h5.f
if(!(b5>=0&&b5<g))return A.a(h,b5)
c8=h[b5]
if(c8===44){h5.f=b5+1
h5.q()
continue}if(c8===125){h5.f=b5+1
break}throw A.b(B.d)}if(isNaN(b6))throw A.b(B.d)
h5.q()
h7=h5.f+1
b5=b4===0
if(!b5){c6=b4-1
if(!(c6>=0&&c6<f))return A.a(h9,c6)
c6=b6<=h9[c6]}else c6=!1
if(c6)throw A.b(B.d)
j&2&&A.c(h9)
if(!(b4<f))return A.a(h9,b4)
h9[b4]=b6
if(c1<0!==c2<0)throw A.b(B.d)
c6=c1>=0
if(c6){h5.f=c1
c9=h5.bW()
if(c9<2)throw A.b(B.d)
if(d)for(c7=h5.x,d0=c7.length,d1=0;d1<c9;++d1){if(!(d1<d0))return A.a(c7,d1)
if(c7[d1]!==0)throw A.b(B.d)}c7=h5.x
d0=c7.length
if(0>=d0)return A.a(c7,0)
d2=c7[0]
if(1>=d0)return A.a(c7,1)
d3=c7[1]
if(d2!==0||d3!==0){if(a7==null){a7=h5.fd(i1)
d4=a7}else d4=a7
c7=b4*4
d4.$flags&2&&A.c(d4)
d0=d4.length
if(!(c7<d0))return A.a(d4,c7)
d4[c7]=d2;++c7
if(!(c7<d0))return A.a(d4,c7)
d4[c7]=d3
a8=!0}}if(c2>=0){h5.f=c2
c9=h5.bW()
if(c9<2)throw A.b(B.d)
if(d)for(c7=h5.x,d0=c7.length,d1=0;d1<c9;++d1){if(!(d1<d0))return A.a(c7,d1)
if(c7[d1]!==0)throw A.b(B.d)}c7=h5.x
d0=c7.length
if(0>=d0)return A.a(c7,0)
d2=c7[0]
if(1>=d0)return A.a(c7,1)
d3=c7[1]
if(d2!==0||d3!==0){if(a7==null){a7=h5.fd(i1)
d4=a7}else d4=a7
c7=b4*4
d0=c7+2
d4.$flags&2&&A.c(d4)
d5=d4.length
if(!(d0<d5))return A.a(d4,d0)
d4[d0]=d2
c7+=3
if(!(c7<d5))return A.a(d4,c7)
d4[c7]=d3
a8=!0}}if(b5){if(b7<0)throw A.b(B.d)
if(i6){b5=h5.cm(b7,h6,0,-1,0,!1,i1)
o.b=b5}else if(k){b5=h5.cn(b7,i5,h6,0)
o.b=b5}else{b5=h5.dh(b7,i3,i8,i4,h6,0)
o.b=b5}if(a){d6=new Float32Array(b5)
B.e.A(d6,0,b5,h5.x)
return new A.E(d6,h6,i4?2:0)}if(b)c7=b5>=32
else c7=!1
if(c7)b5=(b5+3&4294967292)>>>0
n.b=b5
b5=c*b5
m.b=b5
c7=h5.cx
b5=c7.h4(b5)
p.b=b5
c7=o.b
if(c7===o)A.k(A.x(""))
B.e.A(b5,0,c7,h5.x)
b5=n.b
if(b5===n)A.k(A.x(""))
c7=o.b
if(c7===o)A.k(A.x(""))
if(typeof b5!=="number")return b5.ao()
if(typeof c7!=="number")return A.R(c7)
if(b5>c7){d0=p.b
if(d0===p)A.k(A.x(""))
J.dY(d0,c7,b5,0)}}else{b5=n.b
if(b5===n)A.k(A.x(""))
if(typeof b5!=="number")return A.R(b5)
d7=b4*b5
if(b7<0){b5=p.b
if(b5===p)A.k(A.x(""))
c7=o.b
if(c7===o)A.k(A.x(""))
if(typeof c7!=="number")return A.R(c7)
J.lF(b5,d7,d7+c7,b5,a9)}else if(i6){b5=p.b
if(b5===p)A.k(A.x(""))
c7=o.b
if(c7===o)A.k(A.x(""))
h5.cm(b7,b5,d7,c7,b4,!1,i1)}else if(k){b5=p.b
if(b5===p)A.k(A.x(""))
d8=h5.cn(b7,i5,b5,d7)
b5=o.b
if(b5===o)A.k(A.x(""))
if(d8!==b5)throw A.b(B.d)}else{b5=p.b
if(b5===p)A.k(A.x(""))
h5.dh(b7,i3,i8,i4,b5,d7)}b5=n.b
if(b5===n)A.k(A.x(""))
c7=o.b
if(c7===o)A.k(A.x(""))
if(typeof b5!=="number")return b5.ao()
if(typeof c7!=="number")return A.R(c7)
if(b5>c7){d0=p.b
if(d0===p)A.k(A.x(""))
J.dY(d0,d7+c7,d7+b5,0)}}d9=(c3?1:0)|8
if(c6)d9|=4
b5=n.b
if(b5===n)A.k(A.x(""))
if(typeof b5!=="number")return A.R(b5)
a9=b4*b5
if(b8>=0){e0=a6+1
d7=a6*b5
if(i6){b5=p.b
if(b5===p)A.k(A.x(""))
c6=o.b
if(c6===o)A.k(A.x(""))
h5.cm(b8,b5,d7,c6,b4,!0,i1)}else if(k){b5=p.b
if(b5===p)A.k(A.x(""))
d8=h5.cn(b8,i5,b5,d7)
b5=o.b
if(b5===o)A.k(A.x(""))
if(d8!==b5)throw A.b(B.d)}else{b5=p.b
if(b5===p)A.k(A.x(""))
h5.dh(b8,i3,i8,i4,b5,d7)}b5=n.b
if(b5===n)A.k(A.x(""))
c6=o.b
if(c6===o)A.k(A.x(""))
if(typeof b5!=="number")return b5.ao()
if(typeof c6!=="number")return A.R(c6)
if(b5>c6){c7=p.b
if(c7===p)A.k(A.x(""))
J.dY(c7,d7+c6,d7+b5,0)}B.f.j(r,i1+b4,d7)
d9=(d9|2)>>>0
a9=d7
a6=e0}else{c6=Math.min(b4+1,l)
B.f.j(r,i1+b4,c6*b5)}b5=h8+b4
s&2&&A.c(r)
c6=r.length
if(!(b5<c6))return A.a(r,b5)
r[b5]=0
if(!c3&&b9>=0&&c0>=0){e1=h5.fI(b9,a3,a2)
e2=h5.fy
e3=h5.fI(c0,a1,a0)
e4=h5.fy
e5=Math.max(Math.max(e1,e2),Math.max(e3,e4))
c7=!1
if(e5!==1){d0=o.b
if(d0===o)A.k(A.x(""))
if(e5!==d0)c7=!(e&&e5===3)}if(c7)throw A.b(B.d)
c7=e1===1
d0=!0
if(!(!c7&&e1!==e5))if(!(e2!==1&&e2!==e5))if(!(e3!==1&&e3!==e5))d0=e4!==1&&e4!==e5
if(d0)throw A.b(B.d)
if(i7){d0=o.b
if(d0===o)A.k(A.x(""))}else{d0=o.b
if(d0===o)A.k(A.x(""))
d0=Math.min(A.kW(d0),1)}c9=Math.min(A.kW(d0),e5)
d0=h5.ax
d5=c9*4
if(d0.length<d5){d0=Math.max(8,d5)
d0=new Float64Array(d0)
h5.ax=d0}for(d5=e4===1,e6=e3===1,e7=e2===1,e8=0;e8<c9;++e8){d0=c7?0:e8
if(!(d0<8))return A.a(a3,d0)
e9=B.c.B(a3[d0],0,1)
d0=e7?0:e8
if(!(d0<8))return A.a(a2,d0)
f0=a2[d0]
d0=e6?0:e8
if(!(d0<8))return A.a(a1,d0)
f1=B.c.B(a1[d0],0,1)
d0=d5?0:e8
if(!(d0<8))return A.a(a0,d0)
f2=a0[d0]
f3=e8*4
d0=h5.ax
d0.$flags&2&&A.c(d0)
f4=d0.length
if(!(f3<f4))return A.a(d0,f3)
d0[f3]=e9
f5=f3+1
if(!(f5<f4))return A.a(d0,f5)
d0[f5]=f0
f5=f3+2
if(!(f5<f4))return A.a(d0,f5)
d0[f5]=f1
f5=f3+3
if(!(f5<f4))return A.a(d0,f5)
d0[f5]=f2
if(e9!==f0||f1!==f2)d9=(d9&4294967287)>>>0}if((d9&8)===0){if(c9>1){c7=d0.length
e8=1
for(;;){if(!(e8<c9)){f6=!0
break}f3=e8*4
if(!(f3<c7))return A.a(d0,f3)
d5=d0[f3]
if(0>=c7)return A.a(d0,0)
e6=!0
if(d5===d0[0]){d5=f3+1
if(!(d5<c7))return A.a(d0,d5)
d5=d0[d5]
if(1>=c7)return A.a(d0,1)
if(d5===d0[1]){d5=f3+2
if(!(d5<c7))return A.a(d0,d5)
d5=d0[d5]
if(2>=c7)return A.a(d0,2)
if(d5===d0[2]){d5=f3+3
if(!(d5<c7))return A.a(d0,d5)
d5=d0[d5]
if(3>=c7)return A.a(d0,3)
d5=d5!==d0[3]}else d5=e6}else d5=e6}else d5=e6
if(d5){f6=!1
break}++e8}if(f6)c9=1}for(c7=h5.ax,d0=c7.length,e8=0;e8<c9;++e8){d5=e8*4
e6=d5+1
if(!(e6<d0))return A.a(c7,e6)
f0=c7[e6]
d5+=3
if(!(d5<d0))return A.a(c7,d5)
f2=c7[d5]
if(!isFinite(f0)||Math.abs(f0)>1e15||!isFinite(f2)||Math.abs(f2)>1e15)b1=!1}c7=h5.cx
f7=c7.dx
if(f7==null){d0=new Float64Array(64)
f7=c7.dx=new A.hm(new A.e3(d0),A.C(a4,a5),new DataView(new ArrayBuffer(8)))}c7=h5.ax
if(c9===1){d0=c7.length
if(0>=d0)return A.a(c7,0)
d5=c7[0]
if(1>=d0)return A.a(c7,1)
e6=c7[1]
if(2>=d0)return A.a(c7,2)
e7=c7[2]
if(3>=d0)return A.a(c7,3)
f8=f7.i3(d5,e6,e7,c7[3])}else f8=f7.hs(c7,c9*4)
r[b5]=f8
d9=(d9|c9<<4)>>>0
if(c9>b2)b2=c9
if(f8>b3)b3=f8
b0=!0}}if(!(b4<c6))return A.a(r,b4)
r[b4]=d9}if(!a8){f9=h5.fx==null
for(k=r.length,g0=!1,b4=0;b4<i1;++b4){if(!(b4<k))return A.a(r,b4)
j=r[b4]
s&2&&A.c(r)
r[b4]=(j&4294967291)>>>0
if(b4<l&&(r[b4]&1)===0){g1=!1
if(f9){j=n.b
if(j===n)A.k(A.x(""))
if(typeof j!=="number")return A.R(j)
g2=b4*j
j=i1+b4
if(!(j<k))return A.a(r,j)
g3=r[j]
g4=0
for(;;){j=o.b
if(j===o)A.k(A.x(""))
if(typeof j!=="number")return A.R(j)
if(!(g4<j)){g1=!0
break}j=p.b
if(j===p)A.k(A.x(""))
j=J.I(j,g2+g4)
i=p.b
if(i===p)A.k(A.x(""))
if(j!==J.I(i,g3+g4))break;++g4}}if(g1)r[b4]=(r[b4]|1)>>>0
else g0=!0}}if(!g0){for(b4=0;b4<i1;++b4){if(!(b4<k))return A.a(r,b4)
l=r[b4]
s&2&&A.c(r)
r[b4]=l&15
l=h8+b4
if(!(l<k))return A.a(r,l)
r[l]=0}b0=!1
b1=!0
b2=0
b3=0}a7=h6}g5=i2===0&&b2<16&&B.b.J(b3,2)<8388608
if(g5){for(l=r.length,b4=0;b4<i1;++b4){if(!(b4<l))return A.a(r,b4)
k=r[b4]
j=h8+b4
if(!(j<l))return A.a(r,j)
j=B.b.J(r[j],2)
s&2&&A.c(r)
r[b4]=(k&255|j<<8)>>>0}g6=i1}else g6=q
g7=b0?h5.cx.dx.a:$.hO()
h8=h5.cx
g8=h8.dy
if(g8==null)g8=h8.dy=A.nO(g7)
g9=g8.hu(h9,i1)
h8=m.a3()
if(typeof h8!=="number")return h8.b7()
h0=h8>=512
if(h0)h1=0
else{h8=p.a3()
s=m.a3()
if(b){l=o.a3()
if(typeof l!=="number")return l.b7()
l=l>=32}else l=!1
h1=g8.hv(h8,s,l)}h2=g8.hr(r,g6)
h3=a7!=null?g8.ht(a7,i1*4):-1
h4=A.lR(p.a3(),0,m.a3())
h8=h0?g8.i8(p.a3()):g8.a
s=o.a3()
s=A.i7(h8,g5,i1,b1,h2,b,n.a3(),h3,g9,m.a3(),h1,h4,s)
h8=b?1:0
return new A.E(h6,s,h8|(i4?2:0))},
fI(a,b,c){var s,r,q,p,o,n,m,l,k,j=this
j.f=a
j.H(123)
j.q()
s=j.f
if(s<j.b){r=j.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=-1
p=-1
if(s)for(s=j.a,r=s.length;;){o=j.a6()
n=j.a5(o)
j.q()
j.H(58)
j.q()
m=n-o===1
if(m){if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]===120}else l=!1
if(l)q=j.fV(j.f,b)
else{if(m){if(!(o>=0&&o<r))return A.a(s,o)
m=s[o]===121}else m=!1
if(m)p=j.fV(j.f,c)
else throw A.b(B.d)}j.q()
m=j.f
if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]
if(k===44){j.f=m+1
j.q()
continue}if(k===125){j.f=m+1
break}throw A.b(B.d)}if(q<=0||p<=0)throw A.b(B.d)
j.fy=p
return q}}
A.aI.prototype={
gm(a){return this.c}}
A.ct.prototype={}
A.bl.prototype={}
A.cr.prototype={}
A.cs.prototype={}
A.k1.prototype={
fz(a){var s=this.at,r=a===0?0:a
s.$flags&2&&A.c(s,13)
s.setFloat64(0,r,!0)
return(s.getUint32(0,!0)*2654435761^s.getUint32(4,!0))>>>0},
jv(a,b){var s,r,q,p,o,n
if(typeof a=="number"&&typeof b=="number"){s=(this.fz(a)*16777619^this.fz(b))>>>0
r=this.as
q=r.h(0,s)
if(q instanceof A.bl){if(J.p(q.a,a)&&J.p(q.b,b))return q
p=new A.bl(a,b)
r.j(0,s,A.i([q,p],t.b3))
return p}else if(t.c_.b(q)){for(o=0;o<q.length;++o){n=q[o]
if(J.p(n.a,a)&&J.p(n.b,b))return n}p=new A.bl(a,b)
B.a.n(q,p)
return p}p=new A.bl(a,b)
r.j(0,s,p)
return p}return new A.bl(a,b)},
G(){var s,r,q=this,p=q.a,o=q.b,n=q.d
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r!==32&&r!==9&&r!==10&&r!==13)break;++n}q.d=n},
aZ(a){var s,r,q=this,p=null,o=q.d
if(o>=q.b)throw A.b(A.u("Unexpected end of JSON at "+o,p,p))
s=q.a
if(!(o>=0&&o<s.length))return A.a(s,o)
r=s[o]
if(r===123)return q.jK(a)
if(r===91)return q.jE(a)
if(r===34){if(q.c&&a==="nm"){q.dK()
return""}if(a==="ty"||a==="mode")return q.fP(!0,!0)
return q.b4(!1)}if(r===116){q.fQ()
return!0}if(r===102){q.fK()
return!1}if(r===110)return q.fM()
if(r>=48&&r<=57||r===45)return q.fN()
throw A.b(A.u("Unexpected byte "+r+" at "+o,p,p))},
ba(){var s,r,q,p,o,n=this,m=null,l="JSON nesting depth exceeds 256 at ",k=n.d,j=n.b
if(k>=j)throw A.b(A.u("Unexpected end of JSON at "+k,m,m))
s=n.a
r=s.length
if(!(k>=0&&k<r))return A.a(s,k)
q=s[k]
if(q===34){n.dK()
return}if(q>=48&&q<=57||q===45){n.fN()
return}if(q===116){n.fQ()
return}if(q===102){n.fK()
return}if(q===110){n.fM()
return}if(q===91){if(++n.e>256)throw A.b(A.u(l+k,m,m))
n.d=k+1
n.G()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]===93}else p=!1
if(p){n.d=k+1;--n.e
return}for(;;){n.ba()
n.G()
k=n.d
if(k>=j)throw A.b(A.u("Unterminated array at "+k,m,m))
if(!(k>=0&&k<r))return A.a(s,k)
o=s[k]
if(o===44){n.d=k+1
n.G()
continue}if(o===93){n.d=k+1;--n.e
return}throw A.b(A.u('Expected "," or "]" at '+k,m,m))}}if(q===123){if(++n.e>256)throw A.b(A.u(l+n.d,m,m));++n.d
n.G()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]===125}else p=!1
if(p){n.d=k+1;--n.e
return}for(;;){k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]!==34}else p=!0
if(p)throw A.b(A.u("Expected object key at "+k,m,m))
n.dK()
n.G()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]!==58}else p=!0
if(p)throw A.b(A.u('Expected ":" at '+k,m,m))
n.d=k+1
n.G()
n.ba()
n.G()
k=n.d
if(k>=j)throw A.b(A.u("Unterminated object at "+k,m,m))
if(!(k>=0&&k<r))return A.a(s,k)
o=s[k]
if(o===44){n.d=k+1
n.G()
continue}if(o===125){n.d=k+1;--n.e
return}throw A.b(A.u('Expected "," or "}" at '+k,m,m))}}throw A.b(A.u("Unexpected byte "+q+" at "+n.d,m,m))},
bB(a){var s,r,q,p,o,n,m,l,k=this,j=null
t.P.a(a)
for(s=k.c,r=k.b,q=k.a,p=q.length;;){o=k.d
if(o>=r)throw A.b(A.u("Unterminated object at "+o,j,j))
if(!(o>=0&&o<p))return A.a(q,o)
n=q[o]
if(n===125){k.d=o+1;--k.e
return a}if(n!==44)throw A.b(A.u('Expected "," or "}" at '+o,j,j))
k.d=o+1
k.G()
o=k.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
m=q[o]!==34}else m=!0
if(m)throw A.b(A.u("Expected object key at "+o,j,j))
l=k.b4(!0)
k.G()
o=k.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
m=q[o]!==58}else m=!0
if(m)throw A.b(A.u('Expected ":" at '+o,j,j))
k.d=o+1
k.G()
if(s)o=l==="nm"||l==="ix"||l==="np"||l==="cix"
else o=!1
if(o)k.ba()
else a.j(0,l,k.aZ(l))
k.G()}},
jG(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null
for(s=f.a,r=s.length,q=f.b,p=e,o=p,n=!1,m=!1;;){l=f.d
if(l<q){if(!(l>=0&&l<r))return A.a(s,l)
k=s[l]!==34}else k=!0
if(k)throw A.b(A.u("Expected object key at "+l,e,e))
j=f.b4(!0)
f.G()
l=f.d
if(l<q){if(!(l>=0&&l<r))return A.a(s,l)
k=s[l]!==58}else k=!0
if(k)throw A.b(A.u('Expected ":" at '+l,e,e))
f.d=l+1
f.G()
l=j==="x"
i=f.aZ(l||j==="y"?"_easeXY":j)
f.G()
if(l){o=i
n=!0}else{if(j!=="y"){h=A.C(t.N,t.z)
if(n)h.j(0,"x",o)
if(m)h.j(0,"y",p)
h.j(0,j,i)
return f.bB(h)}p=i
m=!0}l=f.d
if(l>=q)throw A.b(A.u("Unterminated object at "+l,e,e))
if(!(l>=0&&l<r))return A.a(s,l)
g=s[l]
if(g===44){f.d=l+1
f.G()
continue}if(g===125){f.d=l+1;--f.e
return f.jv(o,p)}throw A.b(A.u('Expected "," or "}" at '+l,e,e))}},
fH(b9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this,b6=null,b7="Unterminated object at ",b8='Expected "," or "}" at '
for(s=b5.a,r=s.length,q=b5.b,p=b9,o=b6,n=o,m=n,l=m,k=l,j=k,i=j,h=0,g=0,f=0,e=-1,d=-1,c=-1,b=!1,a=!1,a0=!1,a1=!1;;){if(p!=null){a2=p
p=b6}else{a3=b5.d
if(a3<q){if(!(a3>=0&&a3<r))return A.a(s,a3)
a4=s[a3]!==34}else a4=!0
if(a4)throw A.b(A.u("Expected object key at "+a3,b6,b6))
a2=b5.b4(!0)}b5.G()
a3=b5.d
if(a3<q){if(!(a3>=0&&a3<r))return A.a(s,a3)
a4=s[a3]!==58}else a4=!0
if(a4)throw A.b(A.u('Expected ":" at '+a3,b6,b6))
b5.d=a3+1
b5.G()
a3=a2==="v"
a4=!1
if(a3||a2==="i"||a2==="o"){a5=b5.d
if(a5<q){if(!(a5>=0&&a5<r))return A.a(s,a5)
a4=s[a5]===91}}a6=!0
a7=!0
a8=!0
if(a4){a9=b5.d
if(++b5.e>256)throw A.b(A.u("JSON nesting depth exceeds 256 at "+a9,b6,b6))
b5.d=a9+1
b5.G()
a4=b5.d
if(a4<q){if(!(a4>=0&&a4<r))return A.a(s,a4)
a4=s[a4]===91}else a4=!1
if(a4)if(b5.hi()){--b5.e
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
o=a4}b5.G()
a3=b5.d
if(a3>=q)throw A.b(A.u(b7+a3,b6,b6))
if(!(a3>=0&&a3<r))return A.a(s,a3)
b2=s[a3]
if(b2===44){b5.d=a3+1
b5.G()
continue}if(b2===125){b5.d=a3+1;--b5.e
s=m!=null
if(s&&n!=null&&o!=null&&e===d&&e===c)return new A.cr(i,b6,b6,b6,m,h,n,g,o,f,e)
if(j==null)s=s?new A.aI(m,h,e):b6
else s=j
if(k==null)r=n!=null?new A.aI(n,g,d):b6
else r=k
if(l==null)q=o!=null?new A.aI(o,f,c):b6
else q=l
return new A.cr(i,s,r,q,b6,0,b6,0,b6,0,-1)}throw A.b(A.u(b8+a3,b6,b6))}--b5.e
b5.d=a9}b3=b5.aZ(a2)
b5.G()
if(a2==="c"){i=b3
b=!0}else if(a3){a=a6
j=b3}else if(a2==="i"){a0=a7
k=b3}else{if(a2!=="o"){b4=A.C(t.N,t.z)
if(b)b4.j(0,"c",i)
if(a){if(j==null)s=m!=null?new A.aI(m,h,e):b6
else s=j
b4.j(0,"v",s)}if(a0){if(k==null)s=n!=null?new A.aI(n,g,d):b6
else s=k
b4.j(0,"i",s)}if(a1){if(l==null)s=o!=null?new A.aI(o,f,c):b6
else s=l
b4.j(0,"o",s)}b4.j(0,a2,b3)
return b5.bB(b4)}a1=a8
l=b3}a3=b5.d
if(a3>=q)throw A.b(A.u(b7+a3,b6,b6))
if(!(a3>=0&&a3<r))return A.a(s,a3)
b2=s[a3]
if(b2===44){b5.d=a3+1
b5.G()
continue}if(b2===125){b5.d=a3+1;--b5.e
s=m!=null
if(s&&n!=null&&o!=null&&e===d&&e===c)return new A.cr(i,b6,b6,b6,m,h,n,g,o,f,e)
if(j==null)s=s?new A.aI(m,h,e):b6
else s=j
if(k==null)r=n!=null?new A.aI(n,g,d):b6
else r=k
if(l==null)q=o!=null?new A.aI(o,f,c):b6
else q=l
return new A.cr(i,s,r,q,b6,0,b6,0,b6,0,-1)}throw A.b(A.u(b8+a3,b6,b6))}},
jF(){return this.fH(null)},
jH(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=null
for(s=a6.a,r=s.length,q=a6.b,p=a7,o=p,n=o,m=n,l=m,k=l,j=k,i=j,h=!1,g=!1,f=!1,e=!1,d=!1,c=!1,b=!1,a=!1;;){a0=a6.d
if(a0<q){if(!(a0>=0&&a0<r))return A.a(s,a0)
a1=s[a0]!==34}else a1=!0
if(a1)throw A.b(A.u("Expected object key at "+a0,a7,a7))
a2=a6.b4(!0)
a6.G()
a0=a6.d
if(a0<q){if(!(a0>=0&&a0<r))return A.a(s,a0)
a1=s[a0]!==58}else a1=!0
if(a1)throw A.b(A.u('Expected ":" at '+a0,a7,a7))
a6.d=a0+1
a6.G()
if(a2==="n")a6.ba()
else{a0=a2==="i"
a3=a6.aZ(a0||a2==="o"?"_ease":a2)
if(a2==="t"){i=a3
h=!0}else if(a2==="s"){j=a3
g=!0}else if(a2==="e"){k=a3
f=!0}else if(a2==="h"){l=a3
e=!0}else if(a0){m=a3
d=!0}else if(a2==="o"){n=a3
c=!0}else if(a2==="ti"){o=a3
b=!0}else{if(a2!=="to"){a4=A.C(t.N,t.z)
if(h)a4.j(0,"t",i)
if(g)a4.j(0,"s",j)
if(f)a4.j(0,"e",k)
if(e)a4.j(0,"h",l)
if(d)a4.j(0,"i",m)
if(c)a4.j(0,"o",n)
if(b)a4.j(0,"ti",o)
if(a)a4.j(0,"to",p)
a4.j(0,a2,a3)
a6.G()
return a6.bB(a4)}p=a3
a=!0}}a6.G()
a0=a6.d
if(a0>=q)throw A.b(A.u("Unterminated object at "+a0,a7,a7))
if(!(a0>=0&&a0<r))return A.a(s,a0)
a5=s[a0]
if(a5===44){a6.d=a0+1
a6.G()
continue}if(a5===125){a6.d=a0+1;--a6.e
return new A.cs(i,j,k,l,m,n,o,p)}throw A.b(A.u('Expected "," or "}" at '+a0,a7,a7))}},
fO(a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=null
for(s=b.b,r=b.a,q=r.length,p=a0,o=a,n=o,m=n,l=m,k=!1,j=!1,i=!1,h=!1;;){b.G()
g=b.d
if(g<s){if(!(g>=0&&g<q))return A.a(r,g)
f=r[g]!==58}else f=!0
if(f)throw A.b(A.u('Expected ":" at '+g,a,a))
b.d=g+1
b.G()
if(p==="ix")b.ba()
else{e=b.aZ(p)
if(p==="a"){l=e
k=!0}else if(p==="k"){m=e
j=!0}else if(p==="x"){n=e
i=!0}else{if(p!=="l"){d=A.C(t.N,t.z)
if(k)d.j(0,"a",l)
if(j)d.j(0,"k",m)
if(i)d.j(0,"x",n)
if(h)d.j(0,"l",o)
if(b.c)s=p==="nm"||p==="np"||p==="cix"
else s=!1
if(!s)d.j(0,p,e)
b.G()
return b.bB(d)}o=e
h=!0}}b.G()
g=b.d
if(g>=s)throw A.b(A.u("Unterminated object at "+g,a,a))
if(!(g>=0&&g<q))return A.a(r,g)
c=r[g]
if(c===44){b.d=g+1
b.G()
g=b.d
if(g<s){if(!(g>=0&&g<q))return A.a(r,g)
f=r[g]!==34}else f=!0
if(f)throw A.b(A.u("Expected object key at "+g,a,a))
p=b.b4(!0)
continue}if(c===125){b.d=g+1;--b.e
if(j)return new A.ct(l,m,n)
d=A.C(t.N,t.z)
if(k)d.j(0,"a",l)
if(i)d.j(0,"x",n)
if(h)d.j(0,"l",o)
return d}throw A.b(A.u('Expected "," or "}" at '+g,a,a))}},
jK(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e="Expected object key at ",d='Expected ":" at '
if(++g.e>256)throw A.b(A.u("JSON nesting depth exceeds 256 at "+g.d,f,f));++g.d
g.G()
s=g.d
r=g.b
if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===125}else q=!1
if(q){g.d=s+1;--g.e
return A.C(t.N,t.z)}q=g.c
if(q&&a!=="slots"){if(a==="_kf")return g.jH()
if(a==="_bez")return g.jF()
if(a==="_ease")return g.jG()
if(a==="k"){if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]!==34}else q=!0
if(q)throw A.b(A.u(e+s,f,f))
p=g.b4(!0)
if(p==="a"||p==="k"||p==="ix"||p==="l")return g.fO(p)
if(p==="c"||p==="v"||p==="i"||p==="o")return g.fH(p)
g.G()
s=g.d
if(s<r){r=g.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]!==58}else r=!0
if(r)throw A.b(A.u(d+s,f,f))
g.d=s+1
g.G()
o=A.C(t.N,t.z)
if(p==="nm"||p==="np"||p==="cix")g.ba()
else o.j(0,p,g.aZ(p))
g.G()
return g.bB(o)}if(a!=null){if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]!==34}else q=!0
if(q)throw A.b(A.u(e+s,f,f))
p=g.b4(!0)
if(p==="a"||p==="k"||p==="ix"||p==="l")return g.fO(p)
g.G()
s=g.d
if(s<r){r=g.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]!==58}else r=!0
if(r)throw A.b(A.u(d+s,f,f))
g.d=s+1
g.G()
o=A.C(t.N,t.z)
if(p==="nm"||p==="np"||p==="cix")g.ba()
else o.j(0,p,g.aZ(p))
g.G()
return g.bB(o)}}o=A.C(t.N,t.z)
for(s=g.a,n=s.length,m=a==="slots",l=!m;;){k=g.d
if(k<r){if(!(k>=0&&k<n))return A.a(s,k)
j=s[k]!==34}else j=!0
if(j)throw A.b(A.u(e+k,f,f))
i=g.b4(!0)
g.G()
k=g.d
if(k<r){if(!(k>=0&&k<n))return A.a(s,k)
j=s[k]!==58}else j=!0
if(j)throw A.b(A.u(d+k,f,f))
g.d=k+1
g.G()
k=!1
if(q)if(l)k=i==="nm"||i==="ix"||i==="np"||i==="cix"
if(k)g.ba()
else o.j(0,i,g.aZ(m?f:i))
g.G()
k=g.d
if(k>=r)throw A.b(A.u("Unterminated object at "+k,f,f))
if(!(k>=0&&k<n))return A.a(s,k)
h=s[k]
if(h===44){g.d=k+1
g.G()
continue}if(h===125){g.d=k+1;--g.e
return o}throw A.b(A.u('Expected "," or "}" at '+k,f,f))}},
jE(a){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=null
if(++h.e>256)throw A.b(A.u("JSON nesting depth exceeds 256 at "+h.d,g,g))
s=++h.d
h.G()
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
if(r){n=h.kx()
if(n!=null){--h.e
return n}h.d=s
h.G()}r=h.d
if(r<q){p=h.a
if(!(r>=0&&r<p.length))return A.a(p,r)
m=p[r]}else m=0
if(m>=48&&m<=57||m===45){r=a==="k"||a==="s"||a==="e"||a==="to"||a==="ti"
l=h.kw(r,a==="_easeXY")
if(l!=null){--h.e
return l}h.d=s
h.G()}if(a==="k")k="_kf"
else k=a==="s"||a==="e"?"_bez":g
j=[]
for(s=h.a,r=s.length;;){j.push(h.aZ(k))
h.G()
p=h.d
if(p>=q)throw A.b(A.u("Unterminated array at "+p,g,g))
if(!(p>=0&&p<r))return A.a(s,p)
i=s[p]
if(i===44){h.d=p+1
h.G()
continue}if(i===93){h.d=p+1;--h.e
return j}throw A.b(A.u('Expected "," or "]" at '+p,g,g))}},
hi(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.f,d=f.a,c=f.b
for(s=d.length,r=0;;){q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==91}else p=!0
if(p)return!1
f.d=q+1
f.G()
o=f.dP()
if(o==null||Math.abs(o)>34028234663852886e22)return!1
f.G()
q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==44}else p=!0
if(p)return!1
f.d=q+1
f.G()
n=f.dP()
if(n==null||Math.abs(n)>34028234663852886e22)return!1
f.G()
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
e=l}e.$flags&2&&A.c(e)
q=e.length
if(!(m<q))return A.a(e,m)
e[m]=o
p=m+1
if(!(p<q))return A.a(e,p)
e[p]=n;++r
f.G()
q=f.d
if(q>=c)return!1
if(!(q>=0&&q<s))return A.a(d,q)
k=d[q]
if(k===44){f.d=q+1
f.G()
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
kx(){var s,r=this
if(!r.hi())return null
s=r.y
s.toString
return new A.aI(s,r.z,r.Q)},
kw(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.r,f=h.a,e=h.b
for(s=f.length,r=0;;r=n){q=h.dP()
if(q==null)return null
p=g.length
if(r>=p){o=new Float64Array(p*2)
B.h.A(o,0,r,g)
h.r=o
g=o}n=r+1
g.$flags&2&&A.c(g)
p=g.length
if(!(r<p))return A.a(g,r)
g[r]=q
h.G()
m=h.d
if(m>=e)return null
if(!(m>=0&&m<s))return A.a(f,m)
l=f[m]
if(l===44){h.d=m+1
h.G()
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
B.h.A(i,0,n,g)
return i}return null}},
dP(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=g.a,d=g.b,c=g.d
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
h=A.it(A.bp(e,c,i))
if(h==null||!isFinite(h))return f
g.d=i
return h}if(k){h=A.it(A.bp(e,c,q))
if(h==null||!isFinite(h))return f
g.d=q
return h}g.d=q
if(j===0)h=o
else{if(!(j<16))return A.a(B.G,j)
h=o/B.G[j]}return r?-h:h},
fN(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c="Invalid number at ",b=null,a="Non-finite JSON number at ",a0=d.a,a1=d.b,a2=d.d,a3=a0.length
if(!(a2>=0&&a2<a3))return A.a(a0,a2)
s=a0[a2]===45
if(s){r=a2+1
if(r>=a1)throw A.b(A.u(c+a2,b,b))}else r=a2
if(!(r<a3))return A.a(a0,r)
q=a0[r]
if(q<48||q>57)throw A.b(A.u(c+a2,b,b))
p=0
o=0
if(q===48){++r
if(r<a1){if(!(r<a3))return A.a(a0,r)
n=a0[r]
n=n>=48&&n<=57}else n=!1
if(n)throw A.b(A.u("Leading zero in number at "+a2,b,b))}else while(r<a1){if(!(r<a3))return A.a(a0,r)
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
if(o<15){p=p*10+m;++j}else l=!0;++o;++i}if(i===r)throw A.b(A.u("Invalid fraction at "+a2,b,b))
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
if(!n)break;++i}if(i===r)throw A.b(A.u("Invalid exponent at "+a2,b,b))
r=i
k=!0
l=!0}d.d=r
if(!k&&!l){if(s&&p===0)return-0.0
return s?-p:p}if(l){h=A.bp(a0,a2,r)
if(k){g=A.oI(h)
if(!isFinite(g))throw A.b(A.u(a+a2,b,b))
return g}f=A.lZ(h,b)
if(f!=null)return f
e=A.oI(h)
if(!isFinite(e))throw A.b(A.u(a+a2,b,b))
return e}if(j===0)g=p
else{if(!(j<16))return A.a(B.G,j)
g=p/B.G[j]}return s?-g:g},
dK(){var s,r,q,p=this,o=null,n=p.a,m=p.b,l=++p.d
for(s=n.length,r=l;r<m;){if(!(r>=0&&r<s))return A.a(n,r)
q=n[r]
if(q===34){p.d=r+1
return}if(q===92){p.fJ(l-1)
return}if(q<32)throw A.b(A.u(u.f+r,o,o));++r}throw A.b(A.u("Unterminated string at "+l,o,o))},
fP(a,b){var s,r,q,p,o,n,m,l=this,k=null,j=l.a,i=l.b,h=++l.d
for(s=j.length,r=h,q=0;r<i;){if(!(r>=0&&r<s))return A.a(j,r)
p=j[r]
if(p===34){l.d=r+1
o=r-h
if(o===0)return""
n=(q&128)===0
if(a&&n){m=b?A.r4(j,h,o):A.r3(j,h,o)
if(m!=null)return m}if(n)return A.bp(j,h,r)
s=t.L.a(A.eO(j,h,r))
return new A.hG(!1).f6(s,0,k,!0)}if(p===92)return l.fJ(h-1)
if(p<32)throw A.b(A.u(u.f+r,k,k))
q|=p;++r}throw A.b(A.u("Unterminated string at "+h,k,k))},
b4(a){return this.fP(a,!1)},
fJ(a){var s,r,q=null,p=this.a,o=this.b,n=a+1
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r===92){n+=2
continue}if(r===34){s=n+1
this.d=s
s=t.L.a(A.eO(p,a,s))
return A.H(B.C.c0(new A.hG(!1).f6(s,0,q,!0),q))}++n}throw A.b(A.u("Unterminated escaped string at "+a,q,q))},
fQ(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===114){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===117){m=o+3
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===101}}}if(m){p.d=n
return!0}throw A.b(A.u("Invalid token at "+o,null,null))},
fK(){var s,r,q,p=this,o=p.d,n=o+5,m=!1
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
return!1}throw A.b(A.u("Invalid token at "+o,null,null))},
fM(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===117){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===108){m=o+3
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===108}}}if(m){p.d=n
return null}throw A.b(A.u("Invalid token at "+o,null,null))}}
A.hd.prototype={}
A.e8.prototype={
b2(){return"FastLottieCompliance."+this.b}}
A.ea.prototype={
E(a){return this.b+" at "+this.a}}
A.ck.prototype={
C(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.ck&&A.l1(b)===A.l1(r)&&b.b.C(0,r.b)&&b.c===r.c&&b.d===r.d&&b.e===r.e
else s=!0
return s},
ga1(a){var s=this
return A.cq(A.l1(s),null,s.b,s.c,s.d,s.e)}}
A.as.prototype={
b2(){return"LottieProperty."+this.b}}
A.cn.prototype={
b2(){return"LottieOperation."+this.b}}
A.bX.prototype={
b2(){return"LottieSelector."+this.b}}
A.bY.prototype={
C(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.bY&&r.a===b.a&&r.c==b.c&&A.hH(r.b,b.b)
else s=!0
return s},
ga1(a){return A.cq(this.a,this.c,A.ey(this.b),B.i,B.i,B.i)}}
A.bZ.prototype={
iA(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=null
if(this.a.c!=null&&this.b!==B.r)throw A.b(A.a4("Original color selectors only replace solid colors",j))
s=this.b
A:{if(B.D===s||B.z===s){r=2
break A}if(B.A===s){r=J.a3(c)
break A}r=1
break A}q=J.z(c)
p=!0
if(!q.gU(c))if(e.length===J.a3(f)){p=q.gm(c)
o=e.length
r=p!==r*(o===0?1:o)}else r=p
else r=p
if(r)throw A.b(A.a4("Invalid property sample count",j))
for(r=e.length,n=0;n<r;++n){p=e[n]
if(isFinite(p))p=n>0&&p<=e[n-1]
else p=!0
if(p)throw A.b(A.a4("Keyframes must increase",j))}for(r=q.gK(c),q=s!==B.r,p=s===B.v,o=s===B.H,m=s===B.A;r.v();){l=r.gD()
if(!isFinite(l)||Math.abs(l)>34e35)throw A.b(A.dh(l,"sample",j))
if(p)k=l<0||l>1
else k=!1
if(!k)k=o&&l<0
else k=!0
if(k)throw A.b(A.m0(l,s.b))
if(!q||m){A.j(l)
if(l<0||l>16777215)A.k(A.aa(l,0,16777215,"rgb",j))}}},
C(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.bZ&&r.a.C(0,b.a)&&r.b===b.b&&r.c===b.c&&A.hH(r.d,b.d)&&A.hH(r.e,b.e)&&A.hH(r.f,b.f)
else s=!0
return s},
ga1(a){var s=this
return A.cq(s.a,s.b,s.c,A.ey(s.d),A.ey(s.e),A.ey(s.f))}}
A.e9.prototype={
gbo(){var s=this.b
return s.length!==0&&B.a.b6(s,new A.i0())},
C(a,b){var s
if(b==null)return!1
if(this!==b)s=b instanceof A.e9&&A.hH(this.b,b.b)
else s=!0
return s},
ga1(a){var s=this.b,r=this.a
return s.length===0?B.aP.ga1(r):A.cq(r,A.ey(s),B.i,B.i,B.i,B.i)}}
A.i0.prototype={
$1(a){t.g6.a(a)
return a.a.a!==B.B||a.b!==B.r},
$S:67}
A.i_.prototype={
$1(a){return A.dM(a)},
$S:68}
A.e3.prototype={}
A.cR.prototype={}
A.i6.prototype={
kc(a){var s,r,q,p,o,n,m,l,k,j=this,i=null,h=j.z
if(h==null)return i
if(!(a<h.length))return A.a(h,a)
s=h[a]
if(s!=null)return s.b.length===0?i:s
r=j.x
q=!0
if(r>=0)if(a<j.b-1)if(!j.em(a)){q=j.a.c
p=j.w+a
if(!(p>=0&&p<q.length))return A.a(q,p)
p=(q[p]&4)===0
q=p}if(q){B.a.j(h,a,$.mI())
return i}q=j.a
o=q.d
p=j.f
n=j.e5(a)
m=r+a*4
r=o.length
if(!(m>=0&&m<r))return A.a(o,m)
l=!0
if(o[m]===0){k=m+1
if(!(k<r))return A.a(o,k)
if(o[k]===0){k=m+2
if(!(k<r))return A.a(o,k)
if(o[k]===0){l=m+3
if(!(l<r))return A.a(o,l)
l=o[l]!==0
r=l}else r=l}else r=l}else r=l
if(r){r=q.b
q=new Float32Array(8)
q=new A.fl(q,new Float32Array(129))
q.iD(r,p+a*j.d,p+n,o,m)
B.a.j(h,a,q)
return q}B.a.j(h,a,$.mI())
return i},
gd3(){var s=this.a.a,r=this.e+this.b-1
if(!(r>=0&&r<s.length))return A.a(s,r)
return s[r]},
em(a){var s=this.a.c,r=this.w+a
if(!(r>=0&&r<s.length))return A.a(s,r)
return(s[r]&1)!==0},
e5(a){var s,r,q,p=this
if((p.y&1)!==0){s=a+1
r=p.b
r=s<r?s:r-1
return r*p.d}r=p.a.c
q=p.w+p.b+a
if(!(q>=0&&q<r.length))return A.a(r,q)
return r[q]},
e4(a,b){var s,r
if(b<=0)return 0
if(b>=1)return 1
s=this.a.e
if(s.b===a&&s.c===b)return s.d
r=A.pV(s.a,a,b)
s.b=a
s.c=b
return s.d=r}}
A.E.prototype={
gbO(){var s=this.a
s=s==null?null:s.length
return s==null?this.b.c:s},
gip(){var s,r,q,p,o=this,n=o.b
if(n==null)return 0
s=o.r
r=n.a
q=r.a
p=n.e
if(!(p>=0&&p<q.length))return A.a(q,p)
if(s<q[p])return-1/0
if(s>=n.gd3())return 1/0
if(n.em(o.f)){s=o.f
r=r.a
s=p+s
if(!(s<r.length))return A.a(r,s)
s=r[s]}else s=o.r
return s},
k(a){var s=this,r=s.a
if(r!=null)return r
if(a===s.r){r=s.d
r.toString
return r}return s.je(a)},
je(c1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9=this,c0=b9.r
b9.r=c1
s=b9.b
r=s.a
q=r.a
p=s.e
o=s.b
n=r.b
m=s.f
l=s.d
k=s.c
j=b9.d
if(j==null)j=b9.d=new Float32Array(k)
i=q.length
if(!(p>=0&&p<i))return A.a(q,p)
h=q[p]
if(c1<h){if(c0<h)return j
B.e.T(j,0,k,n,m)
return j}h=p+o-1
if(!(h>=0&&h<i))return A.a(q,h)
h=q[h]
if(c1>=h){if(c0>=h)return j
B.e.T(j,0,k,n,m+(o-1)*l)
return j}g=b9.f
h=p+g
f=h+1
if(!(f<i))return A.a(q,f)
if(c1>=q[f]){++g
h=p+g+1
if(!(h<i))return A.a(q,h)
g=b9.f=c1>=q[h]?A.nG(q,p,c1,g+1,o-1):g}else{if(!(h<i))return A.a(q,h)
if(c1<q[h]){g=A.nG(q,p,c1,0,g)
b9.f=g}}e=m+g*l
h=r.c
f=s.w
d=f+g
if(!(d>=0&&d<h.length))return A.a(h,d)
c=h[d]
if((c&1)!==0){r=p+g
if(!(r<i))return A.a(q,r)
if(c0>=q[r]){++r
if(!(r<i))return A.a(q,r)
r=c0<q[r]}else r=!1
if(r)return j
B.e.T(j,0,k,n,e)
return j}b=m+s.e5(g)
h=p+g
if(!(h<i))return A.a(q,h)
a=q[h];++h
if(!(h<i))return A.a(q,h)
a0=q[h]-a
a1=a0<=0?0:(c1-a)/a0
if(a1<=0){B.e.T(j,0,k,n,e)
return j}if(!(a1<1)){B.e.T(j,0,k,n,b)
return j}i=s.y
h=(i&1)!==0
r=r.c
a2=r.length
if(h){if(!(d<a2))return A.a(r,d)
a3=r[d]>>>8<<2>>>0}else{f=f+2*o+g
if(!(f>=0&&f<a2))return A.a(r,f)
a3=r[f]}if(h){if(!(d<a2))return A.a(r,d)
a4=B.b.J(r[d],4)&15}else{if(!(d<a2))return A.a(r,d)
a4=B.b.J(r[d],4)}r=(c&8)===0
a5=!r
a6=s.kc(g)
if(r)h=a6==null&&a4>1
else h=!0
a7=h?a1:s.e4(a3,a1)
if(a6!=null)a6.bP(A.nH(a7),j)
else if((b9.c&2)!==0){a8=A.nH(a7)
a9=$.lA()
b0=$.mM()
for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=B.b.B(B.c.R(n[h]*255),0,255)
if(!(h>=0&&h<256))return A.a(a9,h)
b2=a9[h]
h=b+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=B.b.B(B.c.R(n[h]*255),0,255)
if(!(h>=0&&h<256))return A.a(a9,h)
b3=b2+(a9[h]-b2)*a8
if(b3<=0){i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=0}else if(b3>=1){i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=1}else if(b3<=0.0031308){i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b3*12.92}else{b4=b3*4096
b5=B.c.aC(b4)
if(b5>=4096){i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=1}else{if(!(b5>=0))return A.a(b0,b5)
b6=b0[b5]
h=b0[b5+1]
i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b6+(h-b6)*(b4-b5)}}}}else if((i&2)!==0)if(a4<=1||a5){if(r){if(a7===0){B.e.T(j,0,k,n,e)
return j}if(a7===1){B.e.T(j,0,k,n,b)
return j}}r=!1
if(e>=0)if(b>=0){r=n.length
r=e+k<=r&&b+k<=r}if(r)A.qQ(n,j,e,b,k,a7)
else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
b7=n[h]
h=b+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b7+(h-b7)*a7}}else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){b8=s.e4(a3+4*B.b.ac(b1,a4),a1)
h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
b7=n[h]
h=b+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b7+(h-b7)*b8}else if(a4<=1||a5){r=!1
if(e>=0)if(b>=0){r=n.length
r=e+k<=r&&b+k<=r}if(r)A.qP(n,j,e,b,k,a7)
else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
f=b+b1
if(!(f>=0&&f<r))return A.a(n,f)
f=A.dw(h,n[f],a7)
i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=f}}else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){b8=s.e4(a3+4*B.b.ac(b1,a4),a1)
h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
f=b+b1
if(!(f>=0&&f<r))return A.a(n,f)
f=A.dw(h,n[f],b8)
i&2&&A.c(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=f}return j}}
A.fl.prototype={
iD(a,b,c,d,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.a,e=a.length
if(!(b>=0&&b<e))return A.a(a,b)
s=a[b]
f.$flags&2&&A.c(f)
r=f.length
if(0>=r)return A.a(f,0)
f[0]=s
s=b+1
if(!(s<e))return A.a(a,s)
q=a[s]
if(1>=r)return A.a(f,1)
f[1]=q
q=a[b]
p=d.length
if(!(a0>=0&&a0<p))return A.a(d,a0)
q=A.eN(q+d[a0])
if(2>=r)return A.a(f,2)
f[2]=q
s=a[s]
q=a0+1
if(!(q<p))return A.a(d,q)
q=A.eN(s+d[q])
if(3>=r)return A.a(f,3)
f[3]=q
if(!(c>=0&&c<e))return A.a(a,c)
q=a[c]
s=a0+2
if(!(s<p))return A.a(d,s)
s=A.eN(q+d[s])
if(4>=r)return A.a(f,4)
f[4]=s
s=c+1
if(!(s<e))return A.a(a,s)
e=a[s]
q=a0+3
if(!(q<p))return A.a(d,q)
q=A.eN(e+d[q])
if(5>=r)return A.a(f,5)
f[5]=q
q=a[c]
if(6>=r)return A.a(f,6)
f[6]=q
s=a[s]
if(7>=r)return A.a(f,7)
f[7]=s
o=f[0]
n=f[1]
for(f=g.b,e=f.length,s=e-1,m=1;m<e;++m,n=k,o=l){a0=m/s
l=g.ck(a0,0)
k=g.ck(a0,1)
j=l-o
i=k-n
h=Math.sqrt(j*j+i*i)
r=f[m-1]
r=A.eN(r+(isFinite(h)?h:0))
f.$flags&2&&A.c(f)
f[m]=r}},
ck(a,b){var s,r,q,p,o,n=1-a,m=this.a,l=m.length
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
return A.eN(n*n*n*s+r*n*a*q+r*a*a*p+a*a*a*m[o])},
bP(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(a<=0){s=h.a
r=s.length
if(0>=r)return A.a(s,0)
q=s[0]
b.$flags&2&&A.c(b)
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
b.$flags&2&&A.c(b)
p=b.length
if(0>=p)return A.a(b,0)
b[0]=q
if(7>=r)return A.a(s,7)
s=s[7]
if(1>=p)return A.a(b,1)
b[1]=s
return}s=h.b
o=B.e.ga8(s)*a
r=s.length
n=r-1
for(m=n,l=0;l+1<m;){k=B.b.J(l+m,1)
if(!(k<r))return A.a(s,k)
if(s[k]<=o)l=k
else m=k}if(!(m>=0&&m<r))return A.a(s,m)
q=s[m]
if(!(l>=0&&l<r))return A.a(s,l)
s=s[l]
j=q-s
i=(l+(j===0?0:(o-s)/j))/n
s=h.ck(i,0)
b.$flags&2&&A.c(b)
r=b.length
if(0>=r)return A.a(b,0)
b[0]=s
s=h.ck(i,1)
b.$flags&2&&A.c(b)
if(1>=r)return A.a(b,1)
b[1]=s}}
A.eU.prototype={
gi4(){var s=this.a,r=J.z(s)
return A.j(A.S(r.h(s,0)))===1||A.j(A.S(r.h(s,0)))===7||A.j(A.S(r.h(s,0)))===8||A.j(A.S(r.h(s,0)))===9},
hL(a){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=this.a,f=J.z(g),e=A.j(A.S(f.h(g,0)))
A:{if(9===e){s=A.H(f.h(g,1))
r=a==null?t.Z.a(f.h(g,2)):a
q=A.j(A.S(f.h(g,6)))
p=f.h(g,7)==null?h:A.H(f.h(g,7))
o=A.aC(f.h(g,3))
n=f.gm(g)>8&&A.aC(f.h(g,8))
m=f.h(g,5)==null?B.L:A.pO(t.j.a(B.C.c0(A.H(f.h(g,5)),h)))
s=new A.fj([1,r,s,new A.ck(m,n,o,A.aC(f.h(g,4))?B.t:B.a5),q,p])
g=s
break A}if(0===e){s=f.h(g,1)==null?h:A.H(f.h(g,1))
r=A.j(A.S(f.h(g,2)))
r=new A.fh([0,A.aC(f.h(g,3)),s,0,r])
g=r
break A}if(1===e||7===e||8===e){s=A.H(f.h(g,1))
r=a==null?t.Z.a(f.h(g,2)):a
q=A.aC(f.h(g,3))
if(A.j(A.S(f.h(g,0)))===8&&f.gm(g)>5){p=A.i([],t.E)
for(o=t.N,n=t.f.a(B.C.c0(A.H(f.h(g,5)),h)).e_(0,o,t.S).gbe(),n=n.gK(n),m=t.g2;n.v();){l=n.gD()
k=l.a
if(k.length===0)A.k(A.a4("Empty slot ID",h))
j=A.fS([k],!1,o)
j.$flags=3
l=l.b
if(l<0||l>16777215)A.k(A.aa(l,0,16777215,"rgb",h))
p.push(A.ng(new A.bY(B.B,j,h),B.r,A.i([l],m),B.R,B.a9,B.aa))}p=A.n3(p)}else p=B.L
if(A.j(A.S(f.h(g,0)))!==7)g=A.j(A.S(f.h(g,0)))===8&&A.aC(f.h(g,4))
else g=!0
f=new A.ff([1,r,s,new A.ck(p,!1,q,g?B.t:B.a5)])
g=f
break A}if(2===e){s=A.j(A.S(f.h(g,1)))
r=A.H(f.h(g,2))
q=A.H(f.h(g,3))
p=A.S(f.h(g,4))
o=A.j(A.S(f.h(g,5)))
n=A.j(A.S(f.h(g,6)))
m=A.j(A.S(f.h(g,7)))
l=A.j(A.S(f.h(g,8)))
n=new A.f9([2,q,r,p,o,m,A.aC(f.h(g,9)),s,l,n])
g=n
break A}if(5===e){s=A.j(A.S(f.h(g,1)))
r=A.H(f.h(g,2))
q=A.H(f.h(g,3))
p=A.j(A.S(f.h(g,4)))
o=A.j(A.S(f.h(g,5)))
n=A.S(f.h(g,6))
m=A.S(f.h(g,7))
l=A.j(A.S(f.h(g,8)))
k=A.j(A.S(f.h(g,9)))
i=A.j(A.S(f.h(g,10)))
l=new A.fa([5,q,r,m,k,A.aC(f.h(g,11)),s,n,o,p,i,l])
g=l
break A}if(4===e){g=B.bB
break A}g=A.k(B.aL)}return g},
kP(){return this.hL(null)}}
A.li.prototype={
$3(a,b,c){var s=$.ag,r=$.dS
return new A.aQ(this.a.gc1()-a,s-b.a-c,r-b.b)},
$S:69}
A.lh.prototype={
$1(a){var s,r=this.b
if(r.gu().length<a){s=Math.max(65536,r.gu().length)
while(s<a)s*=2
this.a.f=0
r.aV(s,0)}},
$S:24}
A.lk.prototype={
$1(a){return A.eO(this.a.gu(),0,a)},
$S:71}
A.lg.prototype={
$1(a){return new Uint32Array(a)},
$S:16}
A.lj.prototype={
$2(a,b){return A.eO(a,0,b)},
$S:72}
A.ll.prototype={
$1(a){var s,r=this,q=r.b,p=q.gu().length>262144||r.a.c.length>262144
if(!p){r.a.f=0
return}if(a<=65536){s=r.a
if(++s.f>=16){s.f=0
if(q.gu().length>262144)q.aV(65536,0)
if(s.c.length>262144)s.c=new Uint32Array(65536)}}else r.a.f=0},
$S:24}
A.lm.prototype={
$0(){var s=this.a
if(++s.e===16){this.b.eA(!0)
if(s.c.length>65536)s.c=new Uint32Array(0)}},
$S:0}
A.lp.prototype={
$4$poster(a,b,c,d){if(this.a.d===0||!this.b.ab(a))return
return},
$S:9}
A.lx.prototype={
$4$poster(a,b,c,d){var s,r,q,p,o,n=this.a,m=n.M(0,a)
if(m==null)return
n.j(0,a,m)
n=this.b
s=n.h(0,a)
r=(s==null?0:s)+1
n.j(0,a,r)
n=this.c
q=n.h(0,a)
if(q==null){q=A.C(t.N,t.oQ)
n.j(0,a,q)}p=d?1:c
o=q.h(0,b)
q.j(0,b,new A.fc(r,o==null?p:Math.max(o.b,p)))
if(q.gm(q)>1)q.aW(0,new A.ly(b,r))},
$S:9}
A.ly.prototype={
$2(a,b){A.H(a)
t.oQ.a(b)
return a!==this.a&&this.b-b.a>32},
$S:74}
A.lo.prototype={
$4$poster(a,b,c,d){var s,r,q,p,o,n,m=this,l=m.a
if(!l.ab(a))return
s=m.b
r=s.h(0,a)
if(r!=null&&r.gai(r))for(q=r.gbe(),q=q.gK(q),p=m.c;q.v();){o=q.gD()
if(!p.i_(o.a,o.b.b))return}else{q=d?1:c
if(!m.c.i_(b,q))return}s.M(0,a)
m.d.M(0,a)
n=l.M(0,a)
if(n==null)return
m.e.er(n)},
$S:9}
A.ln.prototype={
$2(a,b){var s,r,q,p,o,n,m,l=this,k=l.a,j=k.M(0,a)
if(j!=null)l.b.er(j)
s=l.c
s.M(0,a)
r=l.d
r.M(0,a)
l.e.M(0,a)
for(q=l.b,p=A.m(k).i("ai<1>");k.a>=24;){o=new A.ai(k,p).gK(0)
if(!o.v())A.k(A.ah())
n=o.gD()
m=k.M(0,n)
m.toString
s.M(0,n)
r.M(0,n)
q.er(m)}k.j(0,a,b)},
$S:75}
A.lw.prototype={
$2(a,b){var s=this.a.h(0,b),r=s==null?new A.fd(3,b,a):new A.cC(1,s,a)
this.b.ak(r)},
$S:76}
A.lv.prototype={
$11$contentKey$entryKey$frameIndex$frameStep$height$poster$reqId$startFrame$surfaceHandle$totalFrames$width(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this
try{s=A.mC(a8,b5,a9)
r=b6*b0
q=b4===0
if(!q)if(a5.a.d!==0){a=a5.e
a.gu()
p=0
o=p!==0?a.gu().length:0
n=0
if(n!==0){a5.c.$0()
a5.f.$4$poster(a6,a7,b5,b1)
a=n>0?1:0
a5.d.ak(new A.cD([6,a,a8,n>0,0,b2,0]))
return}}a=a5.r
if(a.a!=null){a5.w.$1(r)
a0=a5.e
if(a.eB(a0.gu(),a7,s,b0,b1,b5,b6)){m=q?0:-1
if(a5.a.d!==0)a0.gu()
a5.c.$0()
a=q||m>0?1:0
a5.d.ak(new A.cD([6,a,a8,m>0,0,b2,0]))
return}}l=a5.x.h(0,a6)
if(l==null){a5.y.$2(b2,a6)
return}a=!b1
a1=!1
if(a)if(b5>1){a0=l.e
a0=(a0.gP()||a0.k4!=null)&&s>=0&&s<b5
a1=a0}k=a1
j=k?l.e.dZ(s,b5):s
if(j!==s&&a5.a.d!==0)if(!q){a0=a5.e
a0.gu()
i=0
h=i!==0?a0.gu().length:0
g=0
if(g!==0){a5.c.$0()
a=g>0?1:0
a5.d.ak(new A.cD([6,a,a8,g>0,0,b2,0]))
return}}a0=a5.a
a0.e=0
a5.z.$4$poster(a6,a7,b5,b1)
a5.w.$1(r)
if(!a||a9<=0||b5<=1)a2=b3
else{a=l.e.e
a===$&&A.F()
a2=a+j}f=a2
a=a5.Q
e=a.gc1()
a3=a5.e
A.mo(l.gbT(),f,a3,b6,b0,a5.as,null)
d=a.gc1()-e
c=q?0:-1
if(a0.d!==0){a3.gu()
if(j!==s)a3.gu()
a5.f.$4$poster(a6,a7,b5,b1)}a5.at.$1(r)
a5.d.ak(new A.cD([6,0,a8,c>0,d,b2,1]))}catch(a4){b=A.aG(a4)
a5.d.ak(new A.cC(1,J.bA(b),b2))}},
$S:77}
A.lq.prototype={
$13$cancelSlot$cancelToken$contentKey$entryKey$frameStep$height$poster$reqId$startFrame$stripCount$stripStart$totalFrames$width(o3,o4,o5,o6,o7,o8,o9,p0,p1,p2,p3,p4,p5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1=this,o2=null
try{m0={}
m1=o3>=0
if(m1&&0!==o4){o1.a.ak(new A.dF(5,p0,o1.b.at))
return}s=A.b7(p2,o2,!1,t.bT)
r=!0
for(q=0,m2=o1.b;q<p2;++q){p=A.mC(p3+q,p4,o7)
o=m2.ls(o6,p)
if(o==null){r=!1
break}B.a.j(s,q,o)}if(r){n=new Uint8Array(p2)
m=A.i([],t.p9)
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
if(c.a.c!==f.a.c)if(!(c.a.c.a===B.n&&f.a.c.a===B.n))m3=(f.a.d!==0||f.a.e!==0)&&c.a.d===f.a.d&&c.a.e===f.a.e&&c.lr(f)
if(m3){e=d
break}}if(e>=0){m3=n
m4=g
m5=e
m3.$flags&2&&A.c(m3)
if(!(m4<m3.length))return A.a(m3,m4)
m3[m4]=m5}else{b=m.length
B.a.n(m,f)
m3=n
m4=g
m3.$flags&2&&A.c(m3)
if(!(m4<m3.length))return A.a(m3,m4)
m3[m4]=b
if(f.a.c.a!==B.n){l=!0
if(f.a.c.d<k)k=f.a.c.d
if(f.a.c.e<j)j=f.a.c.e
if(f.a.c.f>i)i=f.a.c.f
if(f.a.c.r>h)h=f.a.c.r}}}if(!l){o1.a.ak(new A.cB([4,p2,0,0,0,0,-1,o6,0,0,0,0,new Uint8Array(0),0,p0,null,p2,0,p3,0,0,0,0,m2.at]))
return}a=null
a0=null
a1=null
a2=null
a3=A.oC(p5,o8,k,j,i,h)
a=a3.a[2]
a0=a3.a[3]
a1=a3.a[1]
a2=a3.a[0]
a4=m.length
a5=a4>1?1:0
m3=a2
if(typeof m3!=="number")return A.R(m3)
a6=a4*m3+(a4-1)*a5
m3=a1
if(typeof m3!=="number")return m3.b1()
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
if(typeof m3!=="number")return m3.il()
m5=a1
if(typeof m5!=="number")return A.R(m5)
b4=m4*(m3+a5)*m5
m6=!0
if(b3.a.c.a!==B.n){m3=b3.a.c
m3=m3.a===B.n?0:m3.f-m3.d+1
m4=a1
if(typeof m4!=="number")return A.R(m4)
if(m3>=m4){m3=b3.a.c
m3=m3.a===B.n?0:m3.r-m3.e+1
m4=a2
if(typeof m4!=="number")return A.R(m4)
m4=m3<m4
m6=m4}}b5=m6
m3=a1
if(b3.a.c.a===B.n)m4=0
else{m4=a
if(typeof m4!=="number")return A.R(m4)
m4=b3.a.c.d-m4}if(b3.a.c.a===B.n)m5=0
else{m5=a0
if(typeof m5!=="number")return A.R(m5)
m5=b3.a.c.e-m5}b6=m2.kO(b3,b1,b4,m3,m4,m5,!0)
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
break}c4=A.hU(b9,c0,c2,c3)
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
if(typeof k9!=="number")return k9.bg()
l0=a0
if(typeof l0!=="number")return l0.bg()
l4=a1
if(typeof l4!=="number")return l4.bg()
l5=a2
if(typeof l5!=="number")return l5.bg()
c9=A.hU(c5,c6,(k9&65535|(l0&65535)<<16)>>>0,(l4&65535|(l5&65535)<<16)>>>0)
d0=null
d1=null
d0=c9.a
d1=c9.b
b9=d0
c0=d1
d2=A.mX(b9,c0,a4)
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
o1.a.ak(new A.cB([4,p2,c6,d0,d1,d3,-1,o6,d4,k9,0,0,b7,0,p0,l0,p2,a6,p3,a1,a8,a4,0,c5]))
o1.e.$1(a7)
o1.f.$4$poster(o5,o6,p4,o9)
return}}d5=p2>1?1:0
d6=p2*o8+(p2-1)*d5
d7=p5*d6
d8=p5*o8
o1.r.$1(d7)
c5=o1.w
d9=new A.lu(c5)
e0=0
m0.a=0
m0.b=-1
e1=0
e2=0
e3=0
e4=new Uint8Array(p2)
c6=t.S
e5=A.b7(p2,0,!1,c6)
e6=A.b7(p2,0,!1,c6)
e7=A.b7(p2,0,!1,c6)
e8=A.b7(p2,!1,!1,t.y)
e9=A.b7(p2,0,!1,c6)
f0=A.b7(p2,0,!1,c6)
f1=A.b7(p2,0,!1,c6)
f2=A.b7(p2,0,!1,c6)
m0.c=0
m0.d=-1
m0.e=!1
m0.f=p5
m0.r=o8
m0.w=m0.x=-1
f3=new A.ls(m0,e8,e6,e7,e9,f0,f1,f2,e5,d9,d8)
f4=new A.lr(m0,f3,e5,e6,e7,e8,e9,f0,f1,f2)
f5=null
f6=null
f7=null
o1.x.$4$poster(o5,o6,p4,o9);++m2.ay
try{for(f8=0,d0=o1.Q,d1=o1.as,d3=o1.at,d4=o1.ax,m3=!o9,m4=o1.y,m5=0!==o4,m7=p4>1,m8=t.a;f8<p2;++f8){if(m1&&m5){o1.a.ak(new A.dF(5,p0,m2.at))
o1.e.$1(d7)
return}f9=A.mC(p3+f8,p4,o7)
m9=f6
g0=m9==null?o2:m9.h(0,f9)
if(g0!=null){m9=e4
n0=f8
m9.$flags&2&&A.c(m9)
if(!(n0<m9.length))return A.a(m9,n0)
m9[n0]=g0;++m0.a
continue}g1=m0.c*(o8+d5)
g2=g1*p5
g3=m2.eC(g2,d9.$0(),o6,f9,o8,o9,p4,p5)
if(g3){++m0.a
m9=m2.ch
n0=m2.CW
n1=m2.cy
n2=m2.db
n3=m2.dx
g4=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(m9,n0,g2,n1,m2.dy,m2.fr,n2,n3)
n3=e4
n2=f8
n3.$flags&2&&A.c(n3)
if(!(n2<n3.length))return A.a(n3,n2)
n3[n2]=g4
n2=f6
if(n2==null){n4=A.C(c6,c6)
f6=n4
m9=n4}else m9=n2
m9.j(0,f9,g4)
continue}if(f5==null)f5=m4.M(0,o5)
if(f5==null){o1.z.$2(p0,o5)
return}m4.j(0,o5,f5)
n5=!1
if(m3)if(m7){m9=f5.e.e
m9===$&&A.F()
m9=p1===m9&&f9>=0&&f9<p4
n5=m9}g5=n5
g6=g5?f5.e.dZ(f9,p4):f9
if(g6!==f9){g7=new A.lt(m0,m2,o6,p5,o8,p4,o9,g6,f9,d9,d0)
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
g7.$2(g9,new A.cb([m9,n3,n0[n7],n1,n2]))
n2=e4
n1=f8
n2.$flags&2&&A.c(n2)
if(!(n1<n2.length))return A.a(n2,n1)
n2[n1]=g8
n1=f6
if(n1==null){n4=A.C(c6,c6)
f6=n4
m9=n4}else m9=n1
m9.j(0,f9,g8)
continue}if(m2.eC(g2,d9.$0(),o6,g6,o8,o9,p4,p5)){h0=m2.ch
h1=m2.CW
m9=m2.cy
n0=m2.db
n1=m2.dx
h2=new A.cb([m9,m2.dy,m2.fr,n0,n1])
g7.$2(g2,h2)
n1=h2.a[0]
n0=h2.a[3]
m9=h2.a[4]
h3=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(h0,h1,g2,n1,h2.a[1],h2.a[2],n0,m9)
m9=e4
n0=f8
m9.$flags&2&&A.c(m9)
if(!(n0<m9.length))return A.a(m9,n0)
m9[n0]=h3
n0=f6
if(n0==null){n4=A.C(c6,c6)
f6=n4
m9=n4}else m9=n0
m9.j(0,f9,h3)
m9=f7
if(m9==null){n8=A.C(c6,c6)
f7=n8
m9=n8}m9.j(0,g6,h3)
continue}}h4=p1+g6
h5=c5.iu(0,g2,d8)
h6=d1.gc1()
h7=new A.dD($.ag,$.dS)
h8=0
A.mo(f5.gbT(),h4,h5,p5,o8,d3,o2)
h9=d4.$3(h6,h7,h8)
e1+=h9.a
e2+=h9.b
e3+=h9.c;++e0
m9=h5
if(m9.e)m9=$.hP()
else{n0=m9.c
if(n0!=null){n1=m8.a(A.J($.t.memory).buffer)
n9=m9.b
m9=new Uint32Array(n1,n0,n9)}else{m9=m9.d
m9.toString}}i0=A.oL(m9,p5,o8,0)
i1=m2.da(i0,o6,g6,o8,o9,d0,g2,d9.$0(),p4,p5)
if(i1.a[2]>m0.b)m0.b=i1.a[2]
if(g6!==f9){i2=m2.cG(o6,g6,o8,o9,f9,p4,p5)
if(i2.a[1]>m0.b)m0.b=i2.a[1]}m9=i1.a[3]
n0=i1.a[4]
n1=i0.a[0]
n2=i0.a[3]
n3=i0.a[4]
i3=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(m9,n0,g2,n1,i0.a[1],i0.a[2],n2,n3)
n3=e4
n2=f8
n3.$flags&2&&A.c(n3)
if(!(n2<n3.length))return A.a(n3,n2)
n3[n2]=i3
n2=f6
if(n2==null){n4=A.C(c6,c6)
f6=n4
m9=n4}else m9=n2
m9.j(0,f9,i3)
if(g5){m9=f7
if(m9==null){n8=A.C(c6,c6)
f7=n8
m9=n8}m9.j(0,g6,i3)}}}finally{m2.kV()}if(!m0.e){c5=new Uint8Array(0)
c6=e0
d0=m0.a
d1=m0.b
m2=m2.at
d3=e1
d4=e2
o1.a.ak(new A.cB([4,d0,0,0,0,0,d1,o6,0,0,e3,d4,c5,d3,p0,null,p2,0,p3,0,0,0,c6,m2]))
o1.e.$1(d7)
o1.f.$4$poster(o5,o6,p4,o9)
return}i4=null
i5=null
i6=null
i7=null
i8=A.oC(p5,o8,m0.f,m0.r,m0.x,m0.w)
i4=i8.a[2]
i5=i8.a[3]
i6=i8.a[1]
i7=i8.a[0]
c5=m0.c
i9=c5>1?1:0
c6=i7
if(typeof c6!=="number")return A.R(c6)
j0=c5*c6+(c5-1)*i9
c6=i6
if(typeof c6!=="number")return c6.b1()
j1=c6*j0
j2=j1<<2>>>0
c5=c5===p2
j3=c5?o2:e4
j4=i4===0&&i5===0&&i6===p5&&i7===o8&&c5
j5=d9.$0()
j6=null
if(j4){if(i9>0)for(j7=1;j7<m0.c;++j7){j8=(j7*(o8+i9)-1)*p5
A.h2(j5,j8,p5)}j6=new Uint8Array(A.aR(o1.ay.$1(j1)))}else{j9=o1.c.$1(j1)
for(k0=0;k0<m0.c;++k0){c5=k0
c6=i7
if(typeof c6!=="number")return c6.il()
d0=i6
if(typeof d0!=="number")return A.R(d0)
k1=c5*(c6+i9)*d0
d0=e5
c6=k0
if(!(c6<d0.length))return A.a(d0,c6)
A.my(j5,d0[c6],p5,j9,k1,i6,i4,i5,i6,i7)}j6=o1.d.$2(j9,j1)}k2=m2.w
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
break}k8=A.hU(k3,k4,k6,k7)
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
if(typeof d0!=="number")return d0.bg()
d1=i5
if(typeof d1!=="number")return d1.bg()
d3=i6
if(typeof d3!=="number")return d3.bg()
d4=i7
if(typeof d4!=="number")return d4.bg()
l3=A.hU(c5,c6,(d0&65535|(d1&65535)<<16)>>>0,(d3&65535|(d4&65535)<<16)>>>0)
l4=null
l5=null
l4=l3.a
l5=l3.b
k3=l4
k4=l5
l6=A.mX(k3,k4,m0.c)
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
o1.a.ak(new A.cB([4,c6,i7,i6,i4,i5,d0,o6,l1,l2,d4,d3,j6,d1,p0,j3,p2,j0,p3,i6,j2,k9,c5,m2]))
o1.e.$1(d7)
o1.f.$4$poster(o5,o6,p4,o9)}catch(o0){l9=A.aG(o0)
o1.a.ak(new A.cC(1,J.bA(l9),p0))}},
$S:78}
A.lu.prototype={
$0(){return this.a.gu()},
$S:79}
A.ls.prototype={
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
if(A.oR(q,r,q,a8,o))return s}return-1},
$S:25}
A.lr.prototype={
$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a,b,c,d,e,f,g,h){var s,r,q=this,p=q.b.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a,b,c,d,e,f,g,h)
if(p>=0)return p
r=q.a
s=r.c++
B.a.j(q.c,s,c)
B.a.j(q.d,s,a)
B.a.j(q.e,s,b)
B.a.j(q.f,s,d)
B.a.j(q.r,s,g)
B.a.j(q.w,s,h)
B.a.j(q.x,s,e)
B.a.j(q.y,s,f)
if(d){if(r.d<0)r.d=s}else{r.e=!0
if(g<r.f)r.f=g
if(h<r.r)r.r=h
if(e>r.x)r.x=e
if(f>r.w)r.w=f}return s},
$S:25}
A.lt.prototype={
$2(a,b){var s,r=this,q=r.b,p=r.c,o=r.d,n=r.e,m=r.f,l=r.r,k=r.x,j=q.cG(p,r.w,n,l,k,m,o)
if(j.a[0]){q=r.a
if(j.a[1]>q.b)q.b=j.a[1];++q.a}else{s=q.da(b,p,k,n,l,r.z,a,r.y.$0(),m,o)
q=r.a
if(s.a[2]>q.b)q.b=s.a[2];++q.a}},
$S:81}
A.le.prototype={
$1(j5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3=this,j4=null
A:{if(j5==null){b9=j3.b
b9.e3()
b9.hF()
j3.c.p(0)
j3.d.p(0)
j3.e.p(0)
b9=j3.f
b9.ib()
b9.iL()
b9.hT=null
c0=b9.a
c0.ax=null
c1=c0.at
if(c1!=null)c1.lB()
c0.at=null
c0.Q=c0.as=!0
c0.ch=c0.ay=null
b9.fY()
b9.fZ()
j3.r.a_()
b9=j3.a
b9.c=new Uint32Array(0)
c0=b9.x
if(c0!=null)c0.a_()
b9.x=null
j3.w.a.e2()
A.J(v.G.self).close()
return}c2=t.fA.b(j5)
c3=j4
c4=j4
c5=j4
c6=j4
b9=!1
if(c2){c0=j5.a
c7=c0[0]
if(0===c7){c8=c0[2]
if(t.bl.b(c8)){A.dN(c8)
c9=c0[3]
if(A.n(c9)){A.j(c9)
d0=c0[4]
if(A.n(d0)){A.j(d0)
d1=c0[1]
b9=A.bc(d1)
if(b9){A.aC(d1)
c6=d1}c5=d0}c4=c9}c3=c8}}}else c7=j4
if(b9){b9=j3.b
b9.b=A.j(c5)
b9.jA(0)
b9.sln(c4)
b9.skJ(c6)
b9.is(c3)
break A}if(t.os.b(j5)){if(c2)b9=c7
else{c7=A.B()
b9=c7
c2=!0}if(7===b9)A.B()}d2=t.gx.b(j5)
d3=j4
d4=j4
d5=!1
if(d2){if(c2)b9=c7
else{c7=A.B()
b9=c7
c2=!0}d3=1===b9
b9=d3
if(b9){d4=A.B()
d5=!0}}s=null
r=null
q=null
p=null
o=null
d6=j4
d7=!1
d8=j4
d9=!1
b9=!1
if(t.dc.b(j5)){e0=!0
if(d2)c0=d3
else{if(c2)c0=c7
else{c7=j5.a[0]
c0=c7
c2=!0}d3=1===c0
c0=d3
d2=!0}if(c0){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}d7=typeof c0=="string"
if(d7){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}s=A.H(c0)
c0=j5.a
d6=c0[1]
c1=t.D
if(c1.b(d6)){c1.a(d6)
r=d6
e1=c0[4]
if(A.n(e1)){q=A.j(e1)
e2=c0[5]
d9=t.bl.b(e2)
if(d9){p=A.dN(e2)
d8=c0[3]
b9=d8 instanceof A.ck
if(b9){t.mC.a(d8)
o=d8}}}}}}}if(b9){n=r.length===0&&j3.a.b==q?j3.a.a:j4
if(n==null&&r.length===0){j3.y.M(0,s)
return}try{b9=r
c0=o
c1=p
e3=n
if(c1==null)p=j4
else{p=new A.j3(A.C(t.N,t.A))
p.iC(t.P.a(B.C.c0(c1,j4)),c0)}a3=e3==null?j4:e3.k6(c0,p)
m=a3==null?A.nf(b9,c0,!1,j4,p):a3
if(n==null){b9=j3.a
b9.b=q
b9.a=m}j3.x.$2(s,m)}catch(e4){l=A.aG(e4)
b9=j3.y
if(b9.a>=24)b9.M(0,new A.ai(b9,A.m(b9).i("ai<1>")).ga0(0))
b9.j(0,s,J.bA(l))}break A}k=null
j=null
i=null
b9=!1
if(t.dN.b(j5)){e0=!0
if(d2)c0=d3
else{if(c2)c0=c7
else{c7=j5.a[0]
c0=c7
c2=!0}d3=1===c0
c0=d3}if(c0){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}if(typeof c0=="string"){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}k=A.H(c0)
if(d7)c0=d6
else{d6=j5.a[1]
c0=d6
d7=!0}c1=t.D
if(c1.b(c0)){j=c1.a(d7?d6:j5.a[1])
if(d9)b9=d8
else{d8=j5.a[3]
b9=d8
d9=!0}b9=b9 instanceof A.ck
if(b9){c0=d9?d8:j5.a[3]
i=t.mC.a(c0)}}}}}if(b9){try{h=null
b9=!1
if(j.length>=2){c0=j
if(0>=c0.length)return A.a(c0,0)
if(c0[0]===31){b9=j
if(1>=b9.length)return A.a(b9,1)
b9=b9[1]===139}}if(b9)throw A.b(B.aK)
h=j
j3.x.$2(k,A.nf(h,i,!1,j4,j4))}catch(e4){g=A.aG(e4)
b9=j3.y
if(b9.a>=24)b9.M(0,new A.ai(b9,A.m(b9).i("ai<1>")).ga0(0))
b9.j(0,k,J.bA(g))}break A}e5={}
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
c1=j4
e3=j4
f9=j4
if(t.kE.b(j5)){e0=!0
if(c2)g0=c7
else{c7=j5.a[0]
g0=c7
c2=!0}g1=2===g0
if(g1){g0=j5.a
e6=g0[7]
e8=A.n(e6)
if(e8){A.j(e6)
e5.c=e6
e7=g0[2]
if(typeof e7=="string"){A.H(e7)
e5.b=e7
if(d5)c0=d4
else{d4=g0[1]
c0=d4
d5=e0}if(typeof c0=="string"){if(d5)c0=d4
else{d4=g0[1]
c0=d4
d5=e0}A.H(c0)
e5.a=c0
g2=g0[3]
f0=typeof g2=="number"
if(f0){f=A.S(g2)
e9=g0[4]
f2=A.n(e9)
if(f2){A.j(e9)
e=e9
f1=g0[9]
f4=A.n(f1)
if(f4){A.j(f1)
d=f1
f3=g0[5]
f6=A.n(f3)
if(f6){A.j(f3)
c=f3
f5=g0[8]
f8=A.n(f5)
if(f8){A.j(f5)
e5.e=f5
f7=g0[6]
b9=A.bc(f7)
if(b9){A.aC(f7)
e5.d=f7
c1=f7}else c1=f9
e3=c1
c1=f5}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c0=c1
c1=e3
e3=f9}f9=e3
e3=c1
c1=c0
c0=e7}}}}else g1=!1
if(b9){try{j3.z.$4$poster(c1,c0,e3,f9)
b9=d
g0=c
if(typeof b9!=="number")return b9.b1()
if(typeof g0!=="number")return A.R(g0)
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
a1=b9.ic(a0,c0,g5,g4,f9,e3,g3)
a2=new A.lf(e5,j3.w,b9,a,j3.at,b,j3.ax)
if(a1){a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(a0,-1,b9.ch,b9.CW,0,0,0,!1)
return}c0=j3.c
a3=c0.M(0,c1)
if(a3==null){j3.ay.$2(e5.c,e5.a)
return}c0.j(0,e5.a,a3)
g6=!1
if(!e5.d)if(e5.e>1){c0=a3.e
if(c0.gP()||c0.k4!=null){c0=f
c1=a3.e.e
c1===$&&A.F()
e3=e
if(typeof e3!=="number")return A.R(e3)
if(c0===c1+e3){c0=e
if(typeof c0!=="number")return c0.b7()
if(c0>=0){c0=e
c1=e5.e
if(typeof c0!=="number")return c0.lO()
c1=c0<c1
c0=c1}else c0=g6}else c0=g6}else c0=g6
g6=c0}a4=g6
if(a4){c0=e
c1=e5.e
A.j(c0)
g7=a3.e.dZ(c0,c1)}else g7=e
a5=g7
if(a5!==e){c0=e5.b
c1=d
e3=c
f9=e5.e
g3=e5.d
c1=b9.ic(a0,c0,a5,e3,g3,f9,c1)
c0=c1}else c0=!1
if(c0){c0=e5.b
c1=d
e3=c
f9=e5.e
a6=b9.cG(c0,a5,e3,e5.d,e,f9,c1)
a7=a6.a[0]?a6.a[2]:b9.ch
a8=a6.a[0]?a6.a[3]:b9.CW
b9=a0
c0=a6.a[1]>0?a6.a[1]:-1
a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(b9,c0,a7,a8,0,0,0,!1)
return}if(a5!==e){c0=a3.e.e
c0===$&&A.F()
g8=c0+a5}else g8=f
a9=g8
b0=j3.ch.gc1()
b1=new A.dD($.ag,$.dS)
b2=0
c0=j3.r
c1=d
e3=c
A.mo(a3.gbT(),a9,c0,c1,e3,j3.f,j4)
b3=j3.CW.$3(b0,b1,b2)
e3=e5.b
c1=d
f9=c
g3=e5.e
b4=b9.iw(e3,a5,f9,e5.d,j3.cx,c0.gu(),g3,c1)
b5=b4.a[2]
if(a5!==e){c0=e5.b
c1=d
e3=c
f9=e5.e
b6=b9.cG(c0,a5,e3,e5.d,e,f9,c1)
if(b6.a[1]>b5)b5=b6.a[1]}b7=null
b7=g0.$1(b)
b9=b7
c0=b5
c1=b3.a
e3=b3.b
f9=b3.c
a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(b9,c0,b4.a[3],b4.a[4],f9,e3,c1,!0)}catch(e4){b8=A.aG(e4)
j3.w.ak(new A.cC(1,J.bA(b8),e5.c))}break A}g9=j4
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
if(t.om.b(j5)){e0=!0
i5=!0
i6=!0
i7=!0
i8=!0
i9=!0
j0=!0
if(c2)c0=c7
else{c7=j5.a[0]
c0=c7
c2=!0}if(5===c0){if(g1)c0=e6
else{e6=j5.a[6]
c0=e6
g1=i5}if(A.n(c0)){if(g1)c0=e6
else{e6=j5.a[6]
c0=e6
g1=i5}A.j(c0)
if(e8)c1=e7
else{e7=j5.a[2]
c1=e7
e8=i6}if(typeof c1=="string"){if(e8)c1=e7
else{e7=j5.a[2]
c1=e7
e8=i6}A.H(c1)
if(d5)e3=d4
else{d4=j5.a[1]
e3=d4
d5=e0}h0=typeof e3=="string"
if(h0){if(d5)e3=d4
else{d4=j5.a[1]
e3=d4
d5=e0}A.H(e3)
f9=j5.a
g9=f9[9]
h2=A.n(g9)
if(h2){A.j(g9)
h1=f9[8]
h4=A.n(h1)
if(h4){A.j(h1)
h3=f9[7]
h6=typeof h3=="number"
if(h6){A.S(h3)
h5=f9[3]
if(typeof h5=="number"){A.S(h5)
if(f2)g0=f1
else{f1=f9[11]
g0=f1
f2=i7}if(A.n(g0)){if(f2)g0=f1
else{f1=f9[11]
g0=f1
f2=i7}A.j(g0)
if(f4)g3=f3
else{f3=f9[4]
g3=f3
f4=i8}if(A.n(g3)){if(f4)g3=f3
else{f3=f9[4]
g3=f3
f4=i8}A.j(g3)
if(f6)g4=f5
else{f5=f9[10]
g4=f5
f6=i9}if(A.n(g4)){if(f6)g4=f5
else{f5=f9[10]
g4=f5
f6=i9}A.j(g4)
if(f8)b9=f7
else{f7=f9[5]
b9=f7
f8=j0}b9=A.bc(b9)
if(b9){if(f8)f9=f7
else{f7=f9[5]
f9=f7
f8=j0}A.aC(f9)
i4=f9}i3=g4}c=g3}d=g0}i2=h5}i1=h3}i0=h1}h9=g9}s=e3}h8=c1}h7=c0}}}if(b9){j3.cy.$13$cancelSlot$cancelToken$contentKey$entryKey$frameStep$height$poster$reqId$startFrame$stripCount$stripStart$totalFrames$width(-1,0,s,h8,i2,c,i4,h7,i1,i0,h9,i3,d)
break A}if(t.cY.b(j5)){e0=!0
i5=!0
i6=!0
i7=!0
i8=!0
i9=!0
j0=!0
j1=!0
j2=!0
if(c2)b9=c7
else{c7=A.B()
b9=c7
c2=!0}if(6===b9){if(g1)b9=e6
else{e6=A.B()
b9=e6
g1=i5}if(A.n(b9)){if(g1)b9=e6
else{e6=A.B()
b9=e6
g1=i5}A.j(b9)
if(e8)b9=e7
else{e7=A.B()
b9=e7
e8=i6}if(typeof b9=="string"){if(e8)b9=e7
else{e7=A.B()
b9=e7
e8=i6}A.H(b9)
if(d5)b9=d4
else{d4=A.B()
b9=d4
d5=e0}if(typeof b9=="string"){if(d5)b9=d4
else{d4=A.B()
b9=d4
d5=e0}A.H(b9)
if(h0)b9=g9
else{g9=A.B()
b9=g9
h0=!0}if(A.n(b9)){A.j(h0?g9:A.B())
if(h2)b9=h1
else{h1=A.B()
b9=h1
h2=!0}if(A.n(b9)){A.j(h2?h1:A.B())
if(h4)b9=h3
else{h3=A.B()
b9=h3
h4=j1}if(typeof b9=="number"){if(h4)b9=h3
else{h3=A.B()
b9=h3
h4=j1}A.S(b9)
if(h6)b9=h5
else{h5=A.B()
b9=h5
h6=j2}if(typeof b9=="number"){if(h6)b9=h5
else{h5=A.B()
b9=h5
h6=j2}A.S(b9)
if(f2)b9=f1
else{f1=A.B()
b9=f1
f2=i7}if(A.n(b9)){if(f2)b9=f1
else{f1=A.B()
b9=f1
f2=i7}A.j(b9)
if(f4)b9=f3
else{f3=A.B()
b9=f3
f4=i8}if(A.n(b9)){if(f4)b9=f3
else{f3=A.B()
b9=f3
f4=i8}A.j(b9)
if(f6)b9=f5
else{f5=A.B()
b9=f5
f6=i9}if(A.n(b9)){if(f6)b9=f5
else{f5=A.B()
b9=f5
f6=i9}A.j(b9)
if(f8)b9=f7
else{f7=A.B()
b9=f7
f8=j0}if(A.bc(b9)){if(f8)b9=f7
else{f7=A.B()
b9=f7
f8=j0}A.aC(b9)
A.B()}}}}}}}}}}}}}if(t.mO.b(j5)){i6=!0
if(c2)b9=c7
else{c7=A.B()
b9=c7
c2=!0}if(8===b9){if(g1)b9=e6
else{e6=A.B()
b9=e6
g1=!0}if(A.n(b9)){A.j(g1?e6:A.B())
if(e8)b9=e7
else{e7=A.B()
b9=e7
e8=i6}if(typeof b9=="string"){if(e8)b9=e7
else{e7=A.B()
b9=e7
e8=i6}A.H(b9)
if(d5)b9=d4
else{d4=A.B()
b9=d4
d5=!0}if(typeof b9=="string"){A.H(d5?d4:A.B())
if(f0)b9=e9
else{e9=A.B()
b9=e9
f0=!0}if(A.n(b9)){A.j(f0?e9:A.B())
if(h4)b9=h3
else{h3=A.B()
b9=h3
h4=!0}if(typeof b9=="number"){A.S(h4?h3:A.B())
if(h6)b9=h5
else{h5=A.B()
b9=h5
h6=!0}if(typeof b9=="number"){A.S(h6?h5:A.B())
if(f2)b9=f1
else{f1=A.B()
b9=f1
f2=!0}if(A.n(b9)){A.j(f2?f1:A.B())
if(f4)b9=f3
else{f3=A.B()
b9=f3
f4=!0}if(A.n(b9)){A.j(f4?f3:A.B())
if(f6)b9=f5
else{f5=A.B()
b9=f5
f6=!0}if(A.n(b9)){A.j(f6?f5:A.B())
if(f8)b9=f7
else{f7=A.B()
b9=f7
f8=!0}if(A.bc(b9)){A.aC(f8?f7:A.B())
A.B()}}}}}}}}}}}}h8=j4
b9=!1
if(t.nH.b(j5)){if(c2)c0=c7
else{c7=A.B()
c0=c7
c2=!0}if(3===c0){if(e8)b9=e7
else{e7=A.B()
b9=e7
e8=!0}b9=typeof b9=="string"
if(b9)h8=A.H(e8?e7:A.B())}}if(b9){b9=j3.b
b9.kR(h8)
b9.kZ(h8)
for(c0=j3.d,c0=new A.a9(c0,c0.r,c0.e,A.m(c0).i("a9<2>"));c0.v();)c0.d.M(0,h8)
j3.w.ak(new A.dE(2,h8,b9.at))
break A}if(t.nt.b(j5))b9=4===(c2?c7:j5.a)
else b9=!1
if(b9){b9=j3.a
b9.a=b9.b=null
c0=j3.b
c0.hF()
c0.e3()
c0.eI()
j3.c.p(0)
j3.d.p(0)
j3.e.p(0)
j3.y.p(0)
c1=j3.f
c1.ib()
c1.eA(!0)
c1=j3.cx
c1.c=0
if(c1.b.length>131072)c1.b=new Uint8Array(131072)
b9.f=0
c1=j3.r
if(c1.gu().length>65536)c1.aV(65536,0)
b9.c=new Uint32Array(0)
j3.w.ak(new A.dE(2,"",c0.at))}}},
$S:82}
A.lf.prototype={
$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(a,b,c,d,e,f,g,h){var s=this,r=new Uint8Array(A.aR(a)),q=s.c.at,p=s.a
s.b.ak(new A.fb([0,b,p.b,c,d,e,f,r,g,p.c,s.d,h,q]))
s.e.$1(s.f)
s.r.$4$poster(p.a,p.b,p.e,p.d)},
$S:83}
A.eb.prototype={
b2(){return"FilterQuality2D."+this.b}}
A.fW.prototype={
glq(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.w
if(b!=null)return b
if(c.e)return c.w=new A.d6([c.b,0,c.a,0])
s=c.f
r=c.a
q=c.b
p=c.d
A:for(o=s.length,n=0;n<q;){m=n*p
for(l=0;l<r;++l){k=m+l
if(!(k>=0&&k<o))return A.a(s,k)
if(s[k]!==0)break A}++n}if(n>=q)return c.w=new A.d6([0,0,0,0])
B:for(k=n+1,j=q;j>k;j=i){i=j-1
m=i*p
for(l=0;l<r;++l){h=m+l
if(!(h>=0&&h<o))return A.a(s,h)
if(s[h]!==0)break B}}C:for(g=0;g<r;){for(f=n;f<j;++f){k=f*p+g
if(!(k>=0&&k<o))return A.a(s,k)
if(s[k]!==0)break C}++g}D:for(k=g+1,e=r;e>k;e=d){d=e-1
for(f=n;f<j;++f){h=f*p+d
if(!(h>=0&&h<o))return A.a(s,h)
if(s[h]!==0)break D}}return c.w=new A.d6([j,g,e,n])},
ja(){var s,r,q=this,p=q.r
if(p!=null)return p
s=A.i([q],t.oz)
r=q
for(;;){if(!(r.a>1||r.b>1))break
r=A.qg(r)
B.a.n(s,r)}return q.r=s},
lo(a){var s,r,q
if(a<=0)return this
s=this.ja()
r=s.length
q=a<r?a:r-1
if(!(q>=0&&q<r))return A.a(s,q)
return s[q]},
lp(a){var s=this,r=!0
if(a>0)if(!(a>=0.5))r=s.a<=1&&s.b<=1
if(r)return s
return s.lo(B.c.aC(Math.log(1/a)/0.6931471805599453))}}
A.bB.prototype={
b2(){return"EncodedImageFormat."+this.b}}
A.ha.prototype={
b2(){return"TileMode2D."+this.b}}
A.bm.prototype={}
A.hR.prototype={}
A.iL.prototype={
hR(a,b,c,d,e,f,g){var s,r=!0
if(g.gU(0)){s=a.f
if(s!==0)if(s<=1024){r=a.r
r=r===0||r>128}}if(r)return!1
r=this.f
if(r==null)r=this.f=new A.bU(new Float64Array(256))
r.bd(a.f*4)
g.e6(a.r*2)
for(;;)return!1}}
A.ir.prototype={
bx(a,b){var s,r=this.at
if(!(a>=0&&a<r.length))return A.a(r,a)
s=r[a]
if(s==null){s=A.i([],t.n)
B.a.j(r,a,s)
r=s}else r=s
B.a.n(r,b)},
j8(a){var s,r,q=this,p=q.a,o=p.length
if(o>=a)return
for(s=o;s<a;)s*=2
r=new Float64Array(s)
B.h.A(r,0,o,p)
q.a=r
p=new Float64Array(s)
r=q.b
B.h.A(p,0,r.length,r)
q.b=p
p=new Float64Array(s)
r=q.c
B.h.A(p,0,r.length,r)
q.c=p
p=new Float64Array(s)
r=q.d
B.h.A(p,0,r.length,r)
q.d=p
p=new Float64Array(s)
r=q.e
B.h.A(p,0,r.length,r)
q.e=p
p=new Float64Array(s)
r=q.f
B.h.A(p,0,r.length,r)
q.f=p
p=new Uint16Array(s)
r=q.r
B.W.A(p,0,r.length,r)
q.r=p
p=new Uint16Array(s)
r=q.w
B.W.A(p,0,r.length,r)
q.w=p
q.Q=new Int32Array(s)
q.as=new Float64Array(s)
p=new Int8Array(s)
r=q.x
B.ai.A(p,0,r.length,r)
q.x=p
p=new Uint8Array(s)
r=q.y
B.o.A(p,0,r.length,r)
q.y=p},
a2(){var s,r,q,p,o=this
B.a.p(o.z)
s=o.ax
if(s.length>2048)o.ax=o.ay=o.ch=new Float64Array(0)
s=o.CW
if(s.length>8192){o.CW=new Int32Array(0)
o.cx=new Int32Array(0)
o.cy=new Int32Array(0)}B.a.p(o.db)
B.a.p(o.dx)
B.a.p(o.dy)
B.a.p(o.fr)
B.a.p(o.fx)
B.a.p(o.fy)
B.a.p(o.go)
B.a.p(o.id)
B.a.p(o.k1)
B.a.p(o.k2)
B.a.p(o.k3)
B.a.p(o.k4)
B.a.p(o.ok)
B.a.p(o.p1)
B.a.p(o.p2)
s=o.a
if(s.length>2048){o.a=new Float64Array(256)
o.b=new Float64Array(256)
o.c=new Float64Array(256)
o.d=new Float64Array(256)
o.e=new Float64Array(256)
o.f=new Float64Array(256)
o.r=new Uint16Array(256)
o.w=new Uint16Array(256)
o.Q=new Int32Array(256)
o.as=new Float64Array(256)
o.x=new Int8Array(256)
o.y=new Uint8Array(256)
B.a.p(o.at)}else for(s=o.at,r=s.length,q=0;q<s.length;s.length===r||(0,A.a6)(s),++q){p=s[q]
if(p!=null)B.a.p(p)}}}
A.kK.prototype={
$2(b3,b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2
for(s=this.a,r=this.b,q=r.z,p=r.at,o=0;o<b3.r;++o){n=b3.c
if(!(o<n.length))return A.a(n,o)
m=n[o]
n=b3.d
if(!(o<n.length))return A.a(n,o)
l=n[o]-m
if(l<3)continue
k=s.b
j=s.a
n=b3.a
if(!(m>=0&&m<n.length))return A.a(n,m)
i=n[m]
n=b3.b
if(!(m<n.length))return A.a(n,m)
h=n[m]
for(g=h,f=i,e=0,d=1;d<=l;++d){c=d===l
if(c)b=i
else{n=b3.a
a=m+d
if(!(a<n.length))return A.a(n,a)
b=n[a]}if(c)a0=h
else{n=b3.b
a=m+d
if(!(a<n.length))return A.a(n,a)
a0=n[a]}a1=b-f
a2=a0-g
if(a1*a1+a2*a2<=1e-14)continue
n=s.b
if(n>=8192)return!1
r.j8(n+1)
if(!(f<b))a3=f===b&&g<a0
else a3=!0
n=s.b
a=r.a
a4=r.b
a5=r.c
a6=r.d
a7=r.x
a8=a.$flags|0
a9=a4.$flags|0
b0=a5.$flags|0
b1=a6.$flags|0
b2=a7.$flags|0
if(a3){a8&2&&A.c(a)
if(!(n<a.length))return A.a(a,n)
a[n]=f
a9&2&&A.c(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=g
b0&2&&A.c(a5)
if(!(n<a5.length))return A.a(a5,n)
a5[n]=b
b1&2&&A.c(a6)
if(!(n<a6.length))return A.a(a6,n)
a6[n]=a0
b2&2&&A.c(a7)
if(!(n<a7.length))return A.a(a7,n)
a7[n]=1}else{a8&2&&A.c(a)
if(!(n<a.length))return A.a(a,n)
a[n]=b
a9&2&&A.c(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=a0
b0&2&&A.c(a5)
if(!(n<a5.length))return A.a(a5,n)
a5[n]=f
b1&2&&A.c(a6)
if(!(n<a6.length))return A.a(a6,n)
a6[n]=g
b2&2&&A.c(a7)
if(!(n<a7.length))return A.a(a7,n)
a7[n]=-1}a=r.e
a4=g<a0?g:a0
a.$flags&2&&A.c(a)
if(!(n<a.length))return A.a(a,n)
a[n]=a4
a4=r.f
a=g>a0?g:a0
a4.$flags&2&&A.c(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=a
a=r.r
a4=j+e
a.$flags&2&&A.c(a)
if(!(n<a.length))return A.a(a,n)
a[n]=a4
a=r.w
a.$flags&2&&A.c(a)
if(!(n<a.length))return A.a(a,n)
a[n]=a4+1;++e
a4=r.y
a4.$flags&2&&A.c(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=b4
if(p.length<=n)B.a.n(p,null)
else{n=p[n]
if(n!=null)B.a.p(n)}B.a.n(q,s.b);++s.b
g=a0
f=b}n=s.b
if(n>k){a=r.w;--n
a.$flags&2&&A.c(a)
if(!(n<a.length))return A.a(a,n)
a[n]=j
s.a=s.a+(e+1)}}return!0},
$S:84}
A.kL.prototype={
$2(a,b){var s,r,q,p,o
A.j(a)
A.j(b)
s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
if(!(b>=0&&b<r))return A.a(s,b)
p=B.c.aB(q,s[b])
if(p!==0)return p
s=this.b
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
o=B.c.aB(q,s[b])
return o!==0?o:B.b.aB(a,b)},
$S:10}
A.kN.prototype={
$3(b0,b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=this,a4=19349663,a5=B.c.R(b0*399999.99999999994),a6=B.c.R(b1*399999.99999999994),a7=A.mg(a6-1,a4),a8=A.mg(a6,a4),a9=A.mg(a6+1,a4)
for(s=a3.c,r=s.length,q=a3.e,p=q.ax,o=p.length,n=q.ay,m=n.length,l=a3.d,k=l.length,j=a3.b,i=0,h=-1;h<=1;++h){g=a5+h
f=A.te((g^B.b.S(g,4294967296))>>>0,73856093)&2147483647
if(h===0)i=f^a8
for(e=-1;e<=1;++e){if(e===0)g=a8
else g=e<0?a7:a9
d=f^g
c=(d^d>>>16)&j
for(;;){if(!(c>=0&&c<r))return A.a(s,c)
g=s[c]
if(!(g!==0))break
A:{b=g-1
c=(c+1&j)>>>0
if(!(b>=0&&b<k))return A.a(l,b)
if(l[b]!==d)break A
if(!(b<o))return A.a(p,b)
a=p[b]-b0
if(!(b<m))return A.a(n,b)
a0=n[b]-b1
if(a*a+a0*a0<=6250000000000001e-27){s=q.ch
if(!(b<s.length))return A.a(s,b)
if(b2<s[b]){s.$flags&2&&A.c(s)
s[b]=b2}return b}}}}}p=a3.a
b=p.c
a1=b+1
p.c=a1
p=q.ax
o=p.length
if(b===o){a2=Math.max(16,o*2)
n=new Float64Array(a2)
B.h.A(n,0,o,p)
q.ax=n
p=new Float64Array(a2)
B.h.A(p,0,o,q.ay)
q.ay=p
p=new Float64Array(a2)
B.h.A(p,0,o,q.ch)
q.ch=p}p=q.ax
p.$flags&2&&A.c(p)
if(!(b<p.length))return A.a(p,b)
p[b]=b0
p=q.ay
p.$flags&2&&A.c(p)
if(!(b<p.length))return A.a(p,b)
p[b]=b1
q=q.ch
q.$flags&2&&A.c(q)
if(!(b<q.length))return A.a(q,b)
q[b]=b2
l.$flags&2&&A.c(l)
if(!(b<k))return A.a(l,b)
l[b]=i
c=(i^i>>>16)&j
for(;;){if(!(c>=0&&c<r))return A.a(s,c)
if(!(s[c]!==0))break
c=(c+1&j)>>>0}s.$flags&2&&A.c(s)
s[c]=a1
return b},
$S:86}
A.kJ.prototype={
$2(a,b){var s=this,r=s.b,q=s.a,p=q.d,o=s.c+p
r.$flags&2&&A.c(r)
if(!(o<r.length))return A.a(r,o)
r[o]=a
o=s.d
r=s.e+p
o.$flags&2&&A.c(o)
if(!(r<o.length))return A.a(o,r)
o[r]=b
q.d=p+1},
$S:7}
A.kM.prototype={
$2(a,b){var s,r,q,p,o
A.j(a)
A.j(b)
s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
if(!(b>=0&&b<r))return A.a(s,b)
p=B.c.aB(q,s[b])
if(p!==0)return p
s=this.b
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
o=B.c.aB(q,s[b])
if(o!==0)return o
s=this.c
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
return B.c.aB(q,s[b])},
$S:10}
A.kP.prototype={
$2(a,b){var s,r,q
A.j(a)
A.j(b)
s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
if(!(b>=0&&b<r))return A.a(s,b)
return B.c.aB(q,s[b])},
$S:10}
A.bU.prototype={
bd(a){var s=this.a,r=s.length
if(r>=a)return s
while(r<a)r*=2
return this.a=new Float64Array(r)},
a2(){if(this.a.length>4096)this.a=new Float64Array(256)}}
A.b0.prototype={
gU(a){return this.f===0&&this.r===0&&!this.y},
p(a){var s=this
s.x=s.w=s.r=s.f=0
s.y=!1},
a2(){var s=this
s.p(0)
if(s.a.length>8192){s.a=new Float32Array(512)
s.b=new Float32Array(512)}if(s.c.length>512){s.c=new Int32Array(32)
s.d=new Int32Array(32)
s.e=new Uint8Array(32)}},
e1(){var s=this,r=Math.max(1,s.f),q=A.bE(Math.max(1,s.r),r)
B.e.A(q.a,0,s.f,s.a)
B.e.A(q.b,0,s.f,s.b)
B.f.A(q.c,0,s.r,s.c)
B.f.A(q.d,0,s.r,s.d)
B.o.A(q.e,0,s.r,s.e)
q.f=s.f
q.r=s.r
r=$.nj
$.nj=r+1
q.w=r
return q},
kX(a){if(this.a.length<a)this.fq(a)},
fq(a){var s,r,q=this,p=q.a,o=Math.max(1,p.length*2)
while(o<a)o*=2
s=new Float32Array(o)
B.e.A(s,0,q.f,p)
r=new Float32Array(o)
B.e.A(r,0,q.f,q.b)
q.a=s
q.b=r},
jt(){return this.fq(0)},
e6(a){if(this.c.length<a)this.fp(a)},
fp(a){var s,r,q=this,p=q.c,o=Math.max(1,p.length*2)
while(o<a)o*=2
s=q.y
r=q.r
if(s)++r
s=new Int32Array(o)
B.f.A(s,0,r,p)
q.c=s
p=new Int32Array(o)
B.f.A(p,0,q.r,q.d)
q.d=p
p=new Uint8Array(o)
B.o.A(p,0,r,q.e)
q.e=p},
js(){return this.fp(0)},
aa(a){var s,r,q,p=this
if(p.y)p.a7()
if(p.r===p.c.length)p.js()
p.y=!0
s=p.f
p.x=s
r=p.c
q=p.r
r.$flags&2&&A.c(r)
if(!(q<r.length))return A.a(r,q)
r[q]=s
s=p.e
r=a?1:0
s.$flags&2&&A.c(s)
if(!(q<s.length))return A.a(s,q)
s[q]=r},
t(a,b){var s,r,q,p,o=this
if(!(isFinite(a)&&isFinite(b)))return
s=o.f
if(s>o.x){r=o.a
q=s-1
if(!(q>=0&&q<r.length))return A.a(r,q)
p=r[q]
r=o.b
if(!(q<r.length))return A.a(r,q)
if(Math.abs(a-p)+Math.abs(b-r[q])<1e-7)return}if(s===o.a.length)o.jt()
s=o.a
r=o.f
s.$flags&2&&A.c(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=a
s=o.b
s.$flags&2&&A.c(s)
if(!(r<s.length))return A.a(s,r)
s[r]=b
o.f=r+1},
dX(b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8=this
if(c7>0&&c8===0){s=b9-2*c1+c3
r=c0-2*c2+c4
q=c1-2*c3+c5
p=c2-2*c4+c6
o=s*s+r*r
n=q*q+p*p
m=o>n?o:n
l=m*(0.5625/c7)
if(isFinite(l)&&l<=16777216){if(l<=1){if(isFinite(c5)&&isFinite(c6))b8.t(c5,c6)
return}k=B.c.N(Math.sqrt(Math.sqrt(l)))+1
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
b8.t(((j*b+h)*b+f)*b+b9,((i*b+g)*b+e)*b+c0)}if(isFinite(c5)&&isFinite(c6))b8.t(c5,c6)
return}}if(c8>=10){if(isFinite(c5)&&isFinite(c6))b8.t(c5,c6)
return}a=3*c1-(2*b9+c5)
a0=3*c2-(2*c0+c6)
a1=3*c3-(b9+2*c5)
a2=3*c4-(c0+2*c6)
a3=a*a+a0*a0
a4=a1*a1+a2*a2
if(!(isFinite(a3)&&isFinite(a4))){if(isFinite(c5)&&isFinite(c6))b8.t(c5,c6)
return}if(a3*0.0625<=c7&&a4*0.0625<=c7){b8.t(c5,c6)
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
b8.dX(b9,c0,a5,a6,b1,b2,b5,b6,c7,b7)
b8.dX(b5,b6,b3,b4,a9,b0,c5,c6,c7,b7)},
X(a,b,c,d,e,f,g,h,i){return this.dX(a,b,c,d,e,f,g,h,i,0)},
a7(){var s,r,q,p,o,n,m,l,k,j,i=this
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
s.$flags&2&&A.c(s)
if(!(p<s.length))return A.a(s,p)
s[p]=r
i.r=p+1},
aK(a6,a7,a8,a9,b0,b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=a6.r
if(a5===0||a6.f===0)return
a4.kX(a4.f+a6.f)
a4.e6(a4.r+a5)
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
a4.aa(m[c]===1)
a1=a4.f
if(k){a2=a1+a0
B.e.T(s,a1,a2,q,b)
B.e.T(r,a1,a2,p,b)
a1=a2}else{a3=!1
if(b>=0)if(a<=g)if(a<=f)if(a1>=0){a3=a1+a0
a3=a3<=e&&a3<=d}if(a3){if(l)A.qi(q,p,s,r,b,a,a1,a7,b0,b1,b2)
else A.qh(q,p,s,r,b,a,a1,a7,a8,a9,b0,b1,b2)
a1+=a0}}a4.f=a1
a4.a7()}}}
A.l5.prototype={
$0(){$.mv=null},
$S:5}
A.cU.prototype={
bS(a){var s=$.t!=null
if(s)this.b=A.cf(a*4)
else this.c=new Int32Array(a)},
gu(){var s,r=this
if(r.d)s=$.cM()
else{s=r.b
if(s!=null)s=A.eq(t.a.a(A.J($.t.memory).buffer),s,r.a)
else{s=r.c
s.toString}}return s},
aV(a,b){var s,r,q,p,o,n,m=this
if(m.d)throw A.b(A.at("NativeSpansBuffer has been disposed"))
q=m.b
if(q!=null){s=A.cf(a*4)
try{r=A.eq(t.a.a(A.J($.t.memory).buffer),s,a)
if(b>0)B.f.A(r,0,b,m.gu())
q=$.t
q.toString
p=m.b
p.toString
q.free(p)
m.b=s
m.a=a}catch(o){$.t.free(s)
throw o}}else{n=new Int32Array(a)
if(b>0){q=m.c
q.toString
B.f.A(n,0,b,q)}m.c=n
m.a=a}},
a_(){var s,r=this
if(r.d)return
r.d=!0
s=r.b
if(s!=null){$.t.free(s)
r.b=null}r.c=$.cM()
r.a=0}}
A.bk.prototype={
gu(){var s,r=this
if(r.e)s=$.hP()
else{s=r.c
if(s!=null)s=A.lX(t.a.a(A.J($.t.memory).buffer),s,r.b)
else{s=r.d
s.toString}}return s},
iu(a,b,c){var s,r,q,p=this
if(p.e)throw A.b(A.at("NativePixelBuffer has been disposed"))
s=b+c
A.aP(b,s,p.b)
r=p.c
if(r!=null)return new A.bk(!1,c,r+b*4,null)
q=p.d
q.toString
return new A.bk(!1,c,null,A.qS(q,b,s))},
aV(a,b){var s,r,q,p,o,n,m=this
if(m.e)throw A.b(A.at("NativePixelBuffer has been disposed"))
if(!m.a)throw A.b(A.at("Cannot resize a borrowed pixel buffer"))
q=m.c
if(q!=null){s=A.cf(a*4)
try{r=A.lX(t.a.a(A.J($.t.memory).buffer),s,a)
if(b>0)B.k.A(r,0,b,m.gu())
q=$.t
q.toString
p=m.c
p.toString
q.free(p)
m.c=s
m.b=a}catch(o){$.t.free(s)
throw o}}else{n=new Uint32Array(a)
if(b>0){q=m.d
q.toString
B.k.A(n,0,b,q)}m.d=n
m.b=a}},
a_(){var s,r,q=this
if(q.e)return
q.e=!0
if(q.a&&q.c!=null){s=$.t
s.toString
r=q.c
r.toString
s.free(r)
q.c=null}q.d=$.hP()
q.b=0}}
A.ie.prototype={
hl(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
for(m=c.length,l=d.length,k=0;k<f;++k){if(!(k<m))return A.a(c,k)
j=c[k]
if(!(k<l))return A.a(d,k)
i=d[k]
if(j<0||i<j||i>e)return!1}++g.f
$.dS=$.dS+(e*8+f*8)
m=g.c
if(e>m){if(m>0){$.t.free(g.r)
$.t.free(g.w)
g.c=g.w=g.r=0}s=e*2
r=A.cf(s*4)
q=null
try{q=A.cf(s*4)}catch(h){$.t.free(r)
throw h}g.r=r
g.w=q
g.c=s}m=g.d
if(f>m){if(m>0){$.t.free(g.x)
$.t.free(g.y)
g.d=g.y=g.x=0}p=f*2
o=A.cf(p*4)
n=null
try{n=A.cf(p*4)}catch(h){$.t.free(o)
throw h}g.x=o
g.y=n
g.d=p}m=t.a
B.e.A(A.ii(m.a(A.J($.t.memory).buffer),g.r,g.c),0,e,a)
B.e.A(A.ii(m.a(A.J($.t.memory).buffer),g.w,g.c),0,e,b)
B.f.A(A.eq(m.a(A.J($.t.memory).buffer),g.x,g.d),0,f,c)
B.f.A(A.eq(m.a(A.J($.t.memory).buffer),g.y,g.d),0,f,d)
return!0},
lv(a,b,c,d,e,f,g,h,i,j,k,l){var s,r,q,p,o=this
if(e<2||f<=0||e>a.length||e>b.length||f>c.length||f>d.length||h<0||i<0||h>=j||i>=k||j>65535||k>65535||l.b==null)return-2
s=(j-h)*(k-i)
if(s>262144)return-2
if(s>o.e)o.e=s
if(!o.hl(a,b,c,d,e,f))return-2
r=new A.ih(o,f,h,i,j,k,g,l)
q=r.$0()
while(q===-1){p=l.a
l.aV(p<32?32:p*2,0)
q=r.$0()}return q},
lw(a,b,c,d,e,f,g,h,i,j,k,l,m,n,a0,a1,a2){var s,r,q,p=this,o=!0
if(e>=2)if(f>0)if(e<=a.length)if(e<=b.length)if(f<=c.length)if(f<=d.length)if(h>=0)if(i>=0)if(h<j)if(i<k)if(j<=65535)if(k<=65535)o=l!=null&&l.b==null||m.c==null||a1<=0||a2===0
if(o)return-2
s=(j-h)*(k-i)
if(s>262144)return-2
if(s>p.e)p.e=s
if(!p.hl(a,b,c,d,e,f))return-2
r=new A.ig(p,f,h,i,j,k,g,l,m,n,a0,a1,a2)
q=r.$0()
for(;;){if(!(l!=null&&q===-1))break
o=l.a
l.aV(o<32?32:o*2,0)
q=r.$0()}return q},
dY(a,b,c,d,e,f,g,h,i,j,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k=this
if(b<=0||b>128||b>(a.length/6|0)||a1<0||a2<0||a1>=a3||a2>=a4||a3>65535||a4>65535||a5.c==null||a8<=0||a9===0)return-2
s=(a3-a1)*(a4-a2)
if(s>262144)return-2
if(s>k.e)k.e=s
r=b*6
q=k.Q
if(r>q){q=k.z
if(q!==0){$.t.free(q)
k.Q=k.z=0}p=r<96?96:r*2
k.z=A.cf(p*4)
k.Q=p
q=p}B.e.A(A.ii(t.a.a(A.J($.t.memory).buffer),k.z,q),0,r,a)
$.dS=$.dS+r*4
$.ag=$.ag+1
q=$.t
q.toString
o=k.z
n=c?1:0
m=a0?1:0
l=a5.c
l.toString
return A.cI(q,"fl_bezier_fill_solid",[k.a,o,b,n,d,e,f,g,h,i,j,m,a1,a2,a3,a4,l,a5.b,a6,a7,a8,a9],t.S)},
lB(){if($.em!==this){this.a_()
return}var s=$.dt-1
$.dt=s
if(s>0)return
$.dt=0
$.em=null
this.a_()},
a_(){var s,r=this
if(r.as)return
r.as=!0
if($.em===r){$.em=null
$.dt=0}s=r.a
if(s!==0)$.t.fl_dense_free(s)
$.t.free(r.b)
if(r.c>0){$.t.free(r.r)
$.t.free(r.w)
r.w=r.r=r.c=0}if(r.d>0){$.t.free(r.x)
$.t.free(r.y)
r.y=r.x=r.d=0}s=r.z
if(s>0){$.t.free(s)
r.Q=r.z=0}}}
A.ih.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j=this
$.ag=$.ag+1
s=$.t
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
return A.cI(s,"fl_dense_raster",[r.a,q,p,o,n,j.b,j.c,j.d,j.e,j.f,m,k,B.b.S(l.a,2),r.b],t.S)},
$S:1}
A.ig.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i,h=this
$.ag=$.ag+1
s=$.t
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
l=k?0:B.b.S(l.a,2)
k=h.x
i=k.c
i.toString
return A.cI(s,"fl_dense_raster_solid",[r.a,q,p,o,n,h.b,h.c,h.d,h.e,h.f,m,j,l,r.b,i,k.b,h.y,h.z,h.Q,h.as],t.S)},
$S:1}
A.kX.prototype={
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
if(typeof p!=="number")return A.R(p)
p=q.$1((a>>>16&255)*(255-p))
if(typeof p!=="number")return p.bs()
m=q.$1(f.x*h)
if(typeof m!=="number")return A.R(m)
m=q.$1((a>>>8&255)*(255-m))
if(typeof m!=="number")return m.bs()
g=q.$1(f.y*h)
if(typeof g!=="number")return A.R(g)
g=q.$1((a&255)*(255-g))
if(typeof g!=="number")return A.R(g)
return(a&4278190080|p<<16|m<<8|g)>>>0},
$S:87}
A.iF.prototype={
bP(a,b){var s,r,q,p,o=this,n=o.f
n===$&&A.F()
s=o.x
s===$&&A.F()
r=o.y
r===$&&A.F()
q=o.h3(n,a*s,b*r)
n=o.w
n===$&&A.F()
if(n===0)return q
s=o.r
s===$&&A.F()
r=o.z
r===$&&A.F()
p=o.Q
p===$&&A.F()
return A.iG(q,o.h3(s,a*r,b*p),n)},
h3(a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=a5.a,a2=a5.b,a3=a5.d,a4=a5.f
if(a0.d===B.aH){s=A.eH(B.c.aC(a6),a1,a0.b)
if(s<0)return 0
r=A.eH(B.c.aC(a7),a2,a0.c)
if(r<0)return 0
q=r*a3+s
if(!(q>=0&&q<a4.length))return A.a(a4,q)
return a4[q]}p=a6-0.5
o=a7-0.5
n=B.c.aC(p)
m=B.c.aC(o)
l=B.b.B(B.c.R((p-n)*256),0,256)
k=B.b.B(B.c.R((o-m)*256),0,256)
q=a0.b
j=A.eH(n,a1,q)
i=A.eH(n+1,a1,q)
q=a0.c
h=A.eH(m,a2,q)
g=A.eH(m+1,a2,q)
q=j>=0
if(!q||h<0)f=0
else{e=h*a3+j
if(!(e>=0&&e<a4.length))return A.a(a4,e)
f=a4[e]}e=i>=0
if(!e||h<0)d=0
else{c=h*a3+i
if(!(c>=0&&c<a4.length))return A.a(a4,c)
d=a4[c]}if(!q||g<0)b=0
else{q=g*a3+j
if(!(q>=0&&q<a4.length))return A.a(a4,q)
b=a4[q]}if(!e||g<0)a=0
else{q=g*a3+i
if(!(q>=0&&q<a4.length))return A.a(a4,q)
a=a4[q]}return A.iG(A.iG(f,d,l),A.iG(b,a,l),k)}}
A.iq.prototype={
gaR(a){return this.e}}
A.b1.prototype={
p(a){var s=this
s.b=0
s.d=s.c=2147483647
s.f=s.e=0},
bw(a){var s=this,r=[s.a,s.b,s.c,s.d,s.e,s.f],q=r[0],p=r[1],o=r[2],n=r[3],m=r[4],l=r[5]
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
a2(){this.p(0)
if(this.a.gu().length>32768)this.a.aV(2048,0)},
jr(){var s=this.a
s.aV(Math.max(2,s.gu().length*2),this.b*2)},
kL(){var s,r=this,q=Math.max(1,r.b)*2,p=new A.cU(q)
p.bS(q)
q=new A.b1(p)
s=r.b*2
if(p.gu().length<s)p.aV(s,0)
B.f.A(p.gu(),0,s,r.a.gu())
q.b=r.b
q.c=r.c
q.d=r.d
q.e=r.e
q.f=r.f
return q},
c_(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
if(c<=0||d<=0)return!1
s=(d>256?256:d)-1
r=f.a.gu()
q=f.b
if(q>0){p=(q-1)*2
o=r.length
if(!(p>=0&&p<o))return A.a(r,p)
n=r[p]
if((n>>>16&65535)===a){m=p+1
if(!(m<o))return A.a(r,m)
l=r[m]
if((l&255)===s){k=l>>>8
if((n&65535)+k===b){r.$flags&2&&A.c(r)
r[m]=(k+c<<8|s)>>>0
j=b+c
if(j>f.e)f.e=j
return!1}}}}i=q*2
h=i+2>r.length
if(h)f.jr()
g=f.a.gu()
g.$flags&2&&A.c(g)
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
iq(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=2147483647,a2=-2147483647
if(a3<=0){a0.p(0)
return}if(a3>=256)return
s=a0.a.gu()
for(r=a0.b*2,q=s.$flags|0,p=s.length,o=a2,n=o,m=a1,l=m,k=0,j=0;j<r;j+=2){i=j+1
if(!(i<p))return A.a(s,i)
h=s[i]
g=B.b.J(((h&255)+1)*a3+128,8)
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
q&2&&A.c(s)
if(!(k<p))return A.a(s,k)
s[k]=f
k=a+1
s.$flags&2&&A.c(s)
if(!(a<p))return A.a(s,a)
s[a]=(h&4294967040|g-1)>>>0}a0.b=B.b.S(k,2)
a0.c=l
a0.d=m
a0.e=n
a0.f=o}}
A.i1.prototype={
eW(){var s,r,q,p=this
if(p.at&&!B.f.gU(p.b)){s=Math.max(0,p.ax)
r=p.b
q=Math.min(r.length,p.ay+1)
if(q>s)B.f.ar(r,s,q,-1)}p.at=!1
p.ax=0
p.ay=-1},
lx(a,b,c,d,e,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
c.p(0)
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
B.f.ar(s,0,q,-1)
f.b=s
f.at=!1
f.ax=0
f.ay=-1}else f.eW()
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
f.dq()
f.k2=A.ec(j)
f.k3=A.ec(i)
for(h=l+1;h<k;++h){if(!(h<s))return A.a(o,h)
m=o[h]
if(!(h<r))return A.a(n,h)
g=n[h]
f.h1(A.ec(m),A.ec(g))}f.h1(A.ec(j),A.ec(i))}f.iz(b,c)},
ly(a,b,c,d,e,f,g,h,i,j,k){if(k===0||c>=e||d>=f||a.r===0)return!0
return!1},
dq(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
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
q.$flags&2&&A.c(q)
q[l]=k+s
k=d.e
if(!(l<k.length))return A.a(k,l)
q=k[l]
k.$flags&2&&A.c(k)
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
k.$flags&2&&A.c(k)
if(!(q<k.length))return A.a(k,q)
k[q]=o
k=d.d
k.$flags&2&&A.c(k)
if(!(q<k.length))return A.a(k,q)
k[q]=s
k=d.e
k.$flags&2&&A.c(k)
if(!(q<k.length))return A.a(k,q)
k[q]=m
k=d.f
k.$flags&2&&A.c(k)
j=k.length
if(!(q<j))return A.a(k,q)
k[q]=l
if(h===-1){k=d.b
k.$flags&2&&A.c(k)
if(!(p<k.length))return A.a(k,p)
k[p]=q}else{if(!(h>=0&&h<j))return A.a(k,h)
k[h]=q}},
h5(a,b){var s=this
if(s.p3){if(s.k4===a&&s.ok===b)return
s.dq()}s.k4=a
s.ok=b
s.p2=s.p1=0
s.p3=!0},
b9(a,b,c,d,e){var s,r=this
if(e===0)return
s=r.cy
if(b<s){r.h5(s,a)
r.p1+=e
return}if(b>=r.dx)return
r.h5(b,a)
r.p1+=e
r.p2=r.p2+(c+d)*e},
bk(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=e-c
if(f===0||a<g.db||a>=g.dy)return
s=B.b.bN(B.b.J(b,8),32)
r=B.b.bN(B.b.J(d,8),32)
q=s*256
p=r*256
if(s===r){g.b9(a,s,b-q,d-q,f)
return}o=d-b
n=b-q
if(d>b){m=g.cy
if(s<m){if(r<m){g.b9(a,m,0,0,f)
return}l=c+B.b.a4((g.fr-b)*f,o)
g.b9(a,m,0,0,l-c)
s=g.cy
k=l
n=0}else k=c
for(;;){if(!(s<r&&s<g.dx))break
j=s+1
i=c+B.b.a4((j*256-b)*f,o)
g.b9(a,s,n,256,i-k)
k=i
s=j
n=0}if(s<g.dx)g.b9(a,s,n,d-p,e-k)}else{m=g.dx
if(s>=m){if(r>=m)return
l=c+B.b.a4((g.fy-b)*f,o)
s=m-1
k=l
n=256}else k=c
for(;;){if(!(s>r&&s>=g.cy))break
i=c+B.b.a4((s*256-b)*f,o)
g.b9(a,s,n,0,i-k);--s
k=i
n=256}m=g.cy
h=e-k
if(s<m)g.b9(a,m,0,0,h)
else g.b9(a,s,n,d-p,h)}},
h1(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.k2,a=c.k3
c.k2=a0
c.k3=a1
s=a0-b
r=a1-a
if(r===0)return
q=B.b.bN(B.b.J(a,8),32)
p=B.b.bN(B.b.J(a1,8),32)
o=c.db
n=q<o
if(n&&p<o)return
m=c.dy
l=q>=m
if(l&&p>=m)return
if(q===p){k=q*256
c.bk(q,b,a-k,a0,a1-k)
return}if(r>0){if(n){j=c.fx
i=b+B.b.a4((j-a)*s,r)
h=j
q=o}else{h=a
i=b}for(;;){if(!(q<p&&q<c.dy))break
o=q+1
g=o*256
f=b+B.b.a4((g-a)*s,r)
c.bk(q,i,h-q*256,f,256)
h=g
i=f
q=o}if(q<c.dy){n=q*256
c.bk(q,i,h-n,a0,a1-n)}}else{if(l){j=c.go
i=b+B.b.a4((j-a)*s,r)
q=m-1
h=j}else{h=a
i=b}if(q===p){if(q>=o){k=q*256
c.bk(q,i,h-k,a0,a1-k)}return}e=q*256
d=b+B.b.a4((e-a)*s,r)
if(q>=o)c.bk(q,i,h-e,d,0);--q
i=d
for(;;){if(!(q>p&&q>=c.db))break
f=b+B.b.a4((q*256-a)*s,r)
c.bk(q,i,256,f,0);--q
i=f}if(q>=c.db)c.bk(q,i,256,a0,a1-q*256)}},
iz(a,b){var s,r,q,p,o,n,m,l,k,j,i=this
i.dq()
s=i.k1
r=i.id
if(s<r)return
q=Math.max(i.db,r)
p=Math.min(i.dy-1,s)
for(o=q;o<=p;++o){s=i.b
if(!(o>=0&&o<s.length))return A.a(s,o)
n=s[o]
s.$flags&2&&A.c(s)
s[o]=-1
if(n===-1)continue
m=i.cy
for(l=0;n!==-1;){s=i.c
if(!(n>=0&&n<s.length))return A.a(s,n)
k=s[n]
if(k>m&&l!==0){j=A.lJ(l*512,a)
if(j>0)b.c_(o,m,k-m,j)}s=i.d
if(!(n<s.length))return A.a(s,n)
l+=s[n]
s=i.e
if(!(n<s.length))return A.a(s,n)
j=A.lJ(l*512-s[n],a)
if(j>0)b.c_(o,k,1,j)
m=k+1
s=i.f
if(!(n<s.length))return A.a(s,n)
n=s[n]}if(l!==0&&m<i.dx){j=A.lJ(l*512,a)
if(j>0)b.c_(o,m,i.dx-m,j)}}s=i.db-1
i.k1=s
r=i.dy
i.id=r
i.at=!1
i.ay=s
i.ax=r}}
A.iH.prototype={
gbL(){var s=this
if(!s.Q&&s.b){s.Q=!0
s.at=A.qc()}return s.at},
bp(a,b,c,d,e,f,g){var s,r,q,p,o=this,n=o.gbL()
if(n!=null){s=a.f
if(s>4096||a.r>256)o.z=!0
r=n.f
q=n.lv(a.a,a.b,a.c,a.d,s,a.r,b,d,e,f,g,c.a)
o.r=o.r+(n.f-r)
if(q>=0){p=A.eq(t.a.a(A.J($.t.memory).buffer),n.b,4)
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
return}}s=o.ay;(s==null?o.ay=A.n5(o.a):s).lx(a,b,c,d,e,f,g)},
lz(a,b,c,d,e,f,g,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.gbL()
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
k=h.lw(q,p,o,n,s,m,b,d,e,f,g,l?null:c.a,a0,a1,a2,a3,a4)
i.r=i.r+(h.f-r)
if(k<0)return!1
if(!l){j=A.eq(t.a.a(A.J($.t.memory).buffer),h.b,4)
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
lA(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q){if(this.gbL()==null||a.r===0||q===0)return!1
return!1},
dY(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,a0,a1){var s=this.gbL()
if(s==null||a1===0)return!1
if(s.dY(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,a0,a1)<0)return!1;++this.w;++this.x
return!0},
ix(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,a0,a1,a2,a3,a4,a5){var s,r=this,q=!0
if(r.gbL()!=null)if(r.d)if(a4!==0){s=a.f
if(s!==0)if(s<=1024){q=a.r
q=q===0||q>128}}if(q)return!1
q=r.ch
if(q==null)q=r.ch=new A.bU(new Float64Array(256))
q.bd(a.f*4)
a5.p(0)
a5.e6(a.r*2)
for(;;)return!1}}
A.iQ.prototype={
$3(a,b,c){A.cu(this.a,this.b,this.c,b,c,a)},
$S:21}
A.iM.prototype={
$3(a,b,c){var s=this.a,r=this.b
return B.b.B(B.c.R((a*(255-s)+b*(255-r)+r*s*c)/255),0,this.c)},
$S:88}
A.iP.prototype={
$1(a){var s,r,q=this
a+=q.a
s=q.b
if(s<0){r=q.c
a=r+(a-r)*r/(r-s)}s=q.d
if(s>1){r=q.c
a=r+(a-r)*(1-r)/(s-r)}return a},
$S:19}
A.l9.prototype={
im(a7){var s=0,r=A.kD(t.H),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6
var $async$$1=A.kU(function(a8,a9){if(a8===1){o.push(a9)
s=p}for(;;)switch(s){case 0:p=4
b=n.a
s=!b.a?7:9
break
case 7:a=a7.a
a0=J.z(a)
if(A.j(A.S(a0.h(a,0)))!==-1)throw A.b(B.aJ)
p=11
s=14
return A.d8(A.hM(A.J(A.J(v.G.self).fetch(A.H(a0.h(a,1)))),t.m),$async$$1)
case 14:m=a9
s=A.aC(m.ok)?15:16
break
case 15:a5=A
a6=A
s=18
return A.d8(A.hM(A.J(m.arrayBuffer()),t.a),$async$$1)
case 18:s=17
return A.d8(a5.tY(a6.lY(a9,0,null)),$async$$1)
case 17:case 16:p=4
s=13
break
case 11:p=10
a2=o.pop()
s=13
break
case 10:s=4
break
case 13:A.uc(n.b)
b.a=!0
l=null
k=null
b=$.t
j=A.kZ([-2,b!=null])
l=j.a
k=j.b
A.J(v.G.self).postMessage(l,k)
s=8
break
case 9:i=null
s=a7.gi4()?19:20
break
case 19:h=t.Z.a(J.I(a7.a,2))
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
return A.d8(A.hI(h,16777216),$async$$1)
case 27:i=a9
p=4
s=26
break
case 24:p=23
a3=o.pop()
g=A.aG(a3)
i=B.aB.kK("!gzip:"+A.G(g))
s=26
break
case 23:s=4
break
case 26:case 22:case 20:n.b.a.n(0,a7.hL(i))
case 8:p=2
s=6
break
case 4:p=3
a4=o.pop()
f=A.aG(a4)
e=null
d=null
c=A.kZ([-3,A.G(f)])
e=c.a
d=c.b
A.J(v.G.self).postMessage(e,d)
s=6
break
case 3:s=2
break
case 6:case 1:return A.ks(q,r)
case 2:return A.kr(o.at(-1),r)}})
return A.kt($async$$1,r)},
$1(a){return this.im(a)},
$S:89}
A.l8.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h
A.J(a)
try{m=t.dM.a(a.data)
s=new A.eU(m)
l=this.a
k=!1
if(l.a)if(s.gi4()){j=t.Z
if(j.a(J.I(s.a,2)).length>=2){i=j.a(J.I(s.a,2))
if(0>=i.length)return A.a(i,0)
if(i[0]===31){j=j.a(J.I(s.a,2))
if(1>=j.length)return A.a(j,1)
j=j[1]===139}else j=k}else j=k
k=j}r=k
if(!l.a||l.b>0||r){++l.b
l.c=l.c.lH(new A.l7(l,this.b,s),t.H)
return}this.c.a.n(0,s.kP())}catch(h){q=A.aG(h)
p=null
o=null
n=A.kZ([-3,A.G(q)])
p=n.a
o=n.b
A.J(v.G.self).postMessage(p,o)}},
$S:90}
A.l7.prototype={
$1(a){var s=0,r=A.kD(t.H),q=1,p=[],o=[],n=this
var $async$$1=A.kU(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:q=2
s=5
return A.d8(n.b.$1(n.c),$async$$1)
case 5:o.push(4)
s=3
break
case 2:o=[1]
case 3:q=1;--n.a.b
s=o.pop()
break
case 4:return A.ks(null,r)
case 1:return A.kr(p.at(-1),r)}})
return A.kt($async$$1,r)},
$S:91}
A.jo.prototype={
ak(a){var s=A.tN(a)
A.J(v.G.self).postMessage(s.a,s.b)}};(function aliases(){var s=J.cl.prototype
s.iy=s.E
s=A.D.prototype
s.eN=s.T})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_0,q=hunkHelpers._static_1,p=hunkHelpers._instance_2u,o=hunkHelpers._instance_1u,n=hunkHelpers._instance_0u
s(J,"rY","pR",26)
r(A,"tb","qj",1)
q(A,"tz","qW",4)
q(A,"tA","qX",4)
q(A,"tB","qY",4)
r(A,"oE","ts",0)
s(A,"tD","tg",12)
r(A,"tC","tf",0)
p(A.a0.prototype,"giX","iY",12)
s(A,"tF","q1",26)
q(A,"u8","da",2)
o(A.fZ.prototype,"geO","iF",16)
var m
o(m=A.d0.prototype,"glI","F",57)
o(m,"geL","bu",58)
o(m,"glj","lk",59)
n(A.b0.prototype,"gkU","a7",0)
q(A,"uf","az",62)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.f,null)
q(A.f,[A.lP,J.fK,A.eF,J.cN,A.j1,A.l,A.e0,A.K,A.cj,A.a_,A.iE,A.bW,A.ek,A.eR,A.eG,A.e6,A.eT,A.a1,A.N,A.e1,A.d2,A.c1,A.iR,A.io,A.e7,A.fm,A.i8,A.ej,A.a9,A.ei,A.fN,A.f3,A.dy,A.j2,A.km,A.bn,A.hq,A.kk,A.kh,A.hf,A.fq,A.b6,A.hk,A.c8,A.a0,A.hg,A.eJ,A.fn,A.hh,A.eW,A.cx,A.hl,A.bs,A.hA,A.iU,A.hv,A.ca,A.D,A.fD,A.fG,A.kp,A.hG,A.hn,A.fV,A.eI,A.jp,A.bC,A.aj,A.ay,A.hD,A.iI,A.b8,A.fI,A.im,A.fH,A.k6,A.eB,A.d5,A.hy,A.hT,A.ia,A.dr,A.fZ,A.hw,A.d7,A.au,A.cX,A.cZ,A.hj,A.j3,A.e,A.hm,A.jX,A.hz,A.c7,A.jq,A.kc,A.jr,A.d0,A.jH,A.kb,A.cy,A.b3,A.O,A.bw,A.ce,A.f_,A.hx,A.b2,A.aB,A.aA,A.hs,A.hp,A.cS,A.cm,A.hi,A.f0,A.am,A.jT,A.M,A.ba,A.jS,A.j_,A.an,A.hC,A.hB,A.kg,A.aI,A.ct,A.bl,A.cr,A.cs,A.k1,A.ea,A.ck,A.bY,A.bZ,A.e9,A.e3,A.cR,A.i6,A.E,A.fl,A.eU,A.fW,A.bm,A.hR,A.iL,A.ir,A.bU,A.b0,A.cU,A.bk,A.ie,A.iF,A.iq,A.b1,A.i1,A.iH,A.jo])
q(J.fK,[J.ef,J.dm,J.eh,J.dp,J.dq,J.dn,J.cQ])
q(J.eh,[J.cl,J.r,A.co,A.es])
q(J.cl,[J.fX,J.dx,J.bV])
r(J.fL,A.eF)
r(J.i3,J.r)
q(J.dn,[J.eg,J.fM])
q(A.l,[A.cw,A.A,A.cT,A.eQ,A.c2,A.eS,A.f2,A.he,A.dK])
q(A.cw,[A.cO,A.fw])
r(A.f1,A.cO)
r(A.eX,A.fw)
r(A.bP,A.eX)
q(A.K,[A.bQ,A.bh,A.ht])
q(A.cj,[A.fC,A.hW,A.fB,A.h9,A.l2,A.l4,A.iX,A.iW,A.ku,A.jQ,A.iJ,A.ic,A.lc,A.ld,A.kz,A.jl,A.jm,A.jh,A.j6,A.j4,A.j5,A.je,A.jf,A.jc,A.j9,A.ja,A.jj,A.ji,A.j8,A.jk,A.jy,A.jx,A.jv,A.jE,A.jz,A.jD,A.jC,A.jB,A.js,A.jt,A.ju,A.kj,A.jn,A.kH,A.k8,A.kS,A.kR,A.kT,A.i9,A.jY,A.jZ,A.k_,A.k0,A.k3,A.k2,A.i0,A.i_,A.li,A.lh,A.lk,A.lg,A.ll,A.lp,A.lx,A.lo,A.lv,A.lq,A.ls,A.lr,A.le,A.lf,A.kN,A.kX,A.iQ,A.iM,A.iP,A.l9,A.l8,A.l7])
q(A.fC,[A.hX,A.hY,A.i4,A.l3,A.kv,A.kV,A.jR,A.ib,A.id,A.jW,A.kA,A.iv,A.iw,A.ix,A.iy,A.iz,A.iA,A.iB,A.kG,A.kF,A.j7,A.jb,A.jw,A.jF,A.jG,A.jA,A.k5,A.kB,A.ka,A.lj,A.ly,A.ln,A.lw,A.lt,A.kK,A.kL,A.kJ,A.kM,A.kP])
q(A.a_,[A.bD,A.c4,A.fO,A.hc,A.h4,A.dZ,A.ho,A.bf,A.eP,A.hb,A.c3,A.fE])
q(A.fB,[A.lb,A.is,A.iY,A.iZ,A.ki,A.jI,A.jM,A.jL,A.jK,A.jJ,A.jP,A.jO,A.jN,A.iK,A.kf,A.ke,A.j0,A.k4,A.iV,A.kI,A.ko,A.kn,A.iC,A.iD,A.jd,A.jg,A.k9,A.lm,A.lu,A.l5,A.ih,A.ig])
q(A.A,[A.ap,A.e5,A.ai,A.bi,A.aZ])
q(A.ap,[A.cW,A.aw,A.hu])
r(A.e4,A.cT)
r(A.dk,A.c2)
q(A.N,[A.dC,A.ad,A.cA,A.bu])
r(A.f8,A.dC)
q(A.ad,[A.f9,A.fa,A.fb,A.cB,A.bv,A.dG,A.d6,A.ff,A.fg,A.dH,A.dI,A.dJ,A.fh,A.cb,A.fi,A.fj,A.cD,A.cE])
q(A.cA,[A.w,A.dD,A.fc])
q(A.bu,[A.aQ,A.fd,A.dE,A.fe,A.cC,A.dF])
r(A.bS,A.e1)
q(A.c1,[A.e2,A.fk])
r(A.Q,A.e2)
r(A.ex,A.c4)
q(A.h9,[A.h6,A.dj])
r(A.hF,A.dZ)
r(A.Z,A.bh)
r(A.ds,A.co)
q(A.es,[A.el,A.ax])
q(A.ax,[A.f4,A.f6])
r(A.f5,A.f4)
r(A.cp,A.f5)
r(A.f7,A.f6)
r(A.b_,A.f7)
q(A.cp,[A.du,A.eo])
q(A.b_,[A.fU,A.ep,A.er,A.et,A.eu,A.ew,A.c_])
r(A.dL,A.ho)
r(A.eV,A.hk)
r(A.dz,A.fn)
r(A.fp,A.eJ)
r(A.dA,A.fp)
r(A.dB,A.eW)
r(A.cY,A.cx)
r(A.br,A.fk)
r(A.b4,A.br)
r(A.fP,A.fD)
q(A.fG,[A.i5,A.iT])
q(A.bf,[A.eC,A.fJ])
q(A.hn,[A.d4,A.c9,A.e8,A.as,A.cn,A.bX,A.eb,A.bB,A.ha])
q(A.b3,[A.cz,A.cc,A.aq,A.aJ,A.bt])
r(A.bI,A.b2)
r(A.hd,A.bC)
s(A.fw,A.D)
s(A.f4,A.D)
s(A.f5,A.a1)
s(A.f6,A.D)
s(A.f7,A.a1)
s(A.dz,A.hh)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{d:"int",h:"double",aE:"num",q:"String",o:"bool",ay:"Null",v:"List",f:"Object",X:"Map",a8:"JSObject"},mangledNames:{},types:["~()","d()","o(L)","o(aA)","~(~())","ay()","~(@)","~(d,d)","o(@)","~(q,q,d{poster!o})","d(d,d)","ay(@)","~(f,bo)","@()","~(h,h)","~(h,h,h,h,h,h,h,h)","cv(d)","o(am)","bg(@,e,bg?,d,d)","h(h)","~(v<L>)","~(d,d,d)","~(bg,d)","h(d)","~(d)","d({curFpHi!d,curFpLo!d,curSlotPxOffset!d,isEmpty!o,maxX!d,maxY!d,minX!d,minY!d})","d(@,@)","~(q,@)","~(L,b1)","ay(~())","~(@,q,d,v<h>)","E(d{dimensions:d})","aH<~>()","ay(f,bo)","h(q,h)","~(f?,f?)","o()","@(@,q)","@(q)","E()","L(O)","@(@)","~(L)","d(h,h)","d(d,d,aB?)","d(d,o,h,h,h,h,h,h)","d(d,aB,d)","~(aB,dl)","d(d,d,d,d,d)","~(c7,d,o,d,h,h,d,o)","d(d,h,h,h,h,h,h)","d(am,d)","d(am)","~(M,d,o,h,h,h,h,h,h,h,d,o)","d(h)","~(ed?)","ay(@,bo)","E(E)","L(L)","aA(aA)","o(E)","~(d,@)","d(d)","o(f,cX)","o(d)","q(q)","o(d,v<nP>)","o(bZ)","h(aE)","+(d,d,d)(d,+calls,copiedBytes(d,d),d)","o(an,d7)","bq(d)","f(cv,d)","o(f,au<b0>)","o(q,+lastTouch,requiredFrames(d,d))","~(q,dr)","~(d,q)","~({contentKey!q,entryKey!q,frameIndex!d,frameStep!h,height!d,poster!o,reqId!d,startFrame!h,surfaceHandle!d,totalFrames!d,width!d})","~({cancelSlot!d,cancelToken!d,contentKey!q,entryKey!q,frameStep!h,height!d,poster!o,reqId!d,startFrame!h,stripCount!d,stripStart!d,totalFrames!d,width!d})","cv()","o(f,au<h>)","~(d,+isEmpty,maxX,maxY,minX,minY(o,d,d,d,d))","~(f?)","~({bytes!bq,entryDiskBytes!d,fpHi!d,fpLo!d,geometryCopyBytes!d,kernelCalls!d,renderMicros!d,vectorRendered!o})","o(b0,d)","o(cy,au<bk>)","d(h,h,h)","d(d,d,d?,d?)","d(d,d,h)","aH<~>(eU)","ay(a8)","aH<~>(~)","o(d,v<cZ>)","~(aA,b1)","v<h>(d)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"1;":a=>b=>b instanceof A.f8&&a.b(b.a),"2;":(a,b)=>c=>c instanceof A.w&&a.b(c.a)&&b.b(c.b),"2;calls,copiedBytes":(a,b)=>c=>c instanceof A.dD&&a.b(c.a)&&b.b(c.b),"2;lastTouch,requiredFrames":(a,b)=>c=>c instanceof A.fc&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.aQ&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;contentKey,requestId":(a,b,c)=>d=>d instanceof A.fd&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;entryKey,workerRamBytes":(a,b,c)=>d=>d instanceof A.dE&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;message,requestId":(a,b,c)=>d=>d instanceof A.cC&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;requestId,workerRamBytes":(a,b,c)=>d=>d instanceof A.dF&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;fpHi,fpLo,writtenWords":(a,b,c)=>d=>d instanceof A.fe&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;":a=>b=>b instanceof A.bv&&A.aF(a,b.a),"4;bytes,contentKey,options":a=>b=>b instanceof A.ff&&A.aF(a,b.a),"4;aliased,entryDiskBytes,fpHi,fpLo":a=>b=>b instanceof A.dG&&A.aF(a,b.a),"4;bottom,left,right,top":a=>b=>b instanceof A.d6&&A.aF(a,b.a),"4;height,width,x,y":a=>b=>b instanceof A.fg&&A.aF(a,b.a),"4;originalRgb,path,property,slot":a=>b=>b instanceof A.dH&&A.aF(a,b.a),"5;":a=>b=>b instanceof A.dI&&A.aF(a,b.a),"5;deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes":a=>b=>b instanceof A.fh&&A.aF(a,b.a),"5;compressedBytes,crc31,entryDiskBytes,fpHi,fpLo":a=>b=>b instanceof A.dJ&&A.aF(a,b.a),"5;isEmpty,maxX,maxY,minX,minY":a=>b=>b instanceof A.cb&&A.aF(a,b.a),"6;":a=>b=>b instanceof A.fi&&A.aF(a,b.a),"6;bytes,contentKey,options,sourceId,theme":a=>b=>b instanceof A.fj&&A.aF(a,b.a),"7;compressedCount,frameIndex,presented,renderMicros,requestId,vectorCount":a=>b=>b instanceof A.cD&&A.aF(a,b.a),"9;bytes,codec,fpHi,fpLo,maxX,maxY,minX,minY,words":a=>b=>b instanceof A.cE&&A.aF(a,b.a),"10;contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width":a=>b=>b instanceof A.f9&&A.aF(a,b.a),"12;contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width":a=>b=>b instanceof A.fa&&A.aF(a,b.a),"13;entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes":a=>b=>b instanceof A.fb&&A.aF(a,b.a),"24;compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes":a=>b=>b instanceof A.cB&&A.aF(a,b.a)}}
A.rq(v.typeUniverse,JSON.parse('{"bV":"cl","fX":"cl","dx":"cl","ux":"co","ef":{"o":[],"V":[]},"dm":{"V":[]},"eh":{"a8":[]},"cl":{"a8":[]},"r":{"v":["1"],"A":["1"],"a8":[],"l":["1"]},"fL":{"eF":[]},"i3":{"r":["1"],"v":["1"],"A":["1"],"a8":[],"l":["1"]},"cN":{"Y":["1"]},"dn":{"h":[],"aE":[],"bR":["aE"]},"eg":{"h":[],"d":[],"aE":[],"bR":["aE"],"V":[]},"fM":{"h":[],"aE":[],"bR":["aE"],"V":[]},"cQ":{"q":[],"bR":["q"],"ip":[],"V":[]},"cw":{"l":["2"]},"e0":{"Y":["2"]},"cO":{"cw":["1","2"],"l":["2"],"l.E":"2"},"f1":{"cO":["1","2"],"cw":["1","2"],"A":["2"],"l":["2"],"l.E":"2"},"eX":{"D":["2"],"v":["2"],"cw":["1","2"],"A":["2"],"l":["2"]},"bP":{"eX":["1","2"],"D":["2"],"v":["2"],"cw":["1","2"],"A":["2"],"l":["2"],"D.E":"2","l.E":"2"},"bQ":{"K":["3","4"],"X":["3","4"],"K.K":"3","K.V":"4"},"bD":{"a_":[]},"A":{"l":["1"]},"ap":{"A":["1"],"l":["1"]},"cW":{"ap":["1"],"A":["1"],"l":["1"],"ap.E":"1","l.E":"1"},"bW":{"Y":["1"]},"cT":{"l":["2"],"l.E":"2"},"e4":{"cT":["1","2"],"A":["2"],"l":["2"],"l.E":"2"},"ek":{"Y":["2"]},"aw":{"ap":["2"],"A":["2"],"l":["2"],"ap.E":"2","l.E":"2"},"eQ":{"l":["1"],"l.E":"1"},"eR":{"Y":["1"]},"c2":{"l":["1"],"l.E":"1"},"dk":{"c2":["1"],"A":["1"],"l":["1"],"l.E":"1"},"eG":{"Y":["1"]},"e5":{"A":["1"],"l":["1"],"l.E":"1"},"e6":{"Y":["1"]},"eS":{"l":["1"],"l.E":"1"},"eT":{"Y":["1"]},"f8":{"dC":[],"N":[]},"f9":{"ad":[],"N":[]},"fa":{"ad":[],"N":[]},"fb":{"ad":[],"N":[]},"w":{"cA":[],"N":[]},"cB":{"ad":[],"N":[]},"dD":{"cA":[],"N":[]},"fc":{"cA":[],"N":[]},"aQ":{"bu":[],"N":[]},"fd":{"bu":[],"N":[]},"dE":{"bu":[],"N":[]},"fe":{"bu":[],"N":[]},"cC":{"bu":[],"N":[]},"dF":{"bu":[],"N":[]},"bv":{"ad":[],"N":[]},"dG":{"ad":[],"N":[]},"d6":{"ad":[],"N":[]},"ff":{"ad":[],"N":[]},"fg":{"ad":[],"N":[]},"dH":{"ad":[],"N":[]},"dI":{"ad":[],"N":[]},"dJ":{"ad":[],"N":[]},"fh":{"ad":[],"N":[]},"cb":{"ad":[],"N":[]},"fi":{"ad":[],"N":[]},"fj":{"ad":[],"N":[]},"cD":{"ad":[],"N":[]},"cE":{"ad":[],"N":[]},"e1":{"X":["1","2"]},"bS":{"e1":["1","2"],"X":["1","2"]},"f2":{"l":["1"],"l.E":"1"},"d2":{"Y":["1"]},"e2":{"c1":["1"],"c0":["1"],"A":["1"],"l":["1"]},"Q":{"e2":["1"],"c1":["1"],"c0":["1"],"A":["1"],"l":["1"]},"ex":{"c4":[],"a_":[]},"fO":{"a_":[]},"hc":{"a_":[]},"fm":{"bo":[]},"cj":{"cP":[]},"fB":{"cP":[]},"fC":{"cP":[]},"h9":{"cP":[]},"h6":{"cP":[]},"dj":{"cP":[]},"h4":{"a_":[]},"hF":{"a_":[]},"bh":{"K":["1","2"],"lS":["1","2"],"X":["1","2"],"K.K":"1","K.V":"2"},"ai":{"A":["1"],"l":["1"],"l.E":"1"},"ej":{"Y":["1"]},"bi":{"A":["1"],"l":["1"],"l.E":"1"},"a9":{"Y":["1"]},"aZ":{"A":["aj<1,2>"],"l":["aj<1,2>"],"l.E":"aj<1,2>"},"ei":{"Y":["aj<1,2>"]},"Z":{"bh":["1","2"],"K":["1","2"],"lS":["1","2"],"X":["1","2"],"K.K":"1","K.V":"2"},"cA":{"N":[]},"dC":{"N":[]},"bu":{"N":[]},"ad":{"N":[]},"fN":{"qp":[],"ip":[]},"f3":{"h_":[]},"he":{"l":["h_"],"l.E":"h_"},"dy":{"Y":["h_"]},"ds":{"co":[],"a8":[],"V":[]},"c_":{"b_":[],"bq":[],"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"],"V":[],"D.E":"d","a1.E":"d"},"co":{"a8":[],"V":[]},"es":{"a8":[],"ab":[]},"el":{"lH":[],"a8":[],"ab":[],"V":[]},"ax":{"aY":["1"],"a8":[],"ab":[]},"cp":{"D":["h"],"ax":["h"],"v":["h"],"aY":["h"],"A":["h"],"a8":[],"ab":[],"l":["h"],"a1":["h"]},"b_":{"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"]},"du":{"cp":[],"bg":[],"D":["h"],"ax":["h"],"v":["h"],"aY":["h"],"A":["h"],"a8":[],"ab":[],"l":["h"],"a1":["h"],"V":[],"D.E":"h","a1.E":"h"},"eo":{"cp":[],"dl":[],"D":["h"],"ax":["h"],"v":["h"],"aY":["h"],"A":["h"],"a8":[],"ab":[],"l":["h"],"a1":["h"],"V":[],"D.E":"h","a1.E":"h"},"fU":{"b_":[],"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"],"V":[],"D.E":"d","a1.E":"d"},"ep":{"b_":[],"ed":[],"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"],"V":[],"D.E":"d","a1.E":"d"},"er":{"b_":[],"lL":[],"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"],"V":[],"D.E":"d","a1.E":"d"},"et":{"b_":[],"m8":[],"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"],"V":[],"D.E":"d","a1.E":"d"},"eu":{"b_":[],"cv":[],"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"],"V":[],"D.E":"d","a1.E":"d"},"ew":{"b_":[],"D":["d"],"ax":["d"],"v":["d"],"aY":["d"],"A":["d"],"a8":[],"ab":[],"l":["d"],"a1":["d"],"V":[],"D.E":"d","a1.E":"d"},"ho":{"a_":[]},"dL":{"c4":[],"a_":[]},"fq":{"Y":["1"]},"dK":{"l":["1"],"l.E":"1"},"b6":{"a_":[]},"eV":{"hk":["1"]},"a0":{"aH":["1"]},"fn":{"nw":["1"],"nV":["1"],"d_":["1"]},"dz":{"hh":["1"],"fn":["1"],"nw":["1"],"nV":["1"],"d_":["1"]},"dA":{"fp":["1"],"eJ":["1"]},"dB":{"eW":["1"],"h7":["1"],"d_":["1"]},"eW":{"h7":["1"],"d_":["1"]},"fp":{"eJ":["1"]},"cY":{"cx":["1"]},"hl":{"cx":["@"]},"br":{"c1":["1"],"lT":["1"],"c0":["1"],"A":["1"],"l":["1"]},"b4":{"br":["1"],"c1":["1"],"lT":["1"],"c0":["1"],"A":["1"],"l":["1"]},"ca":{"Y":["1"]},"K":{"X":["1","2"]},"c1":{"c0":["1"],"A":["1"],"l":["1"]},"fk":{"c1":["1"],"c0":["1"],"A":["1"],"l":["1"]},"ht":{"K":["q","@"],"X":["q","@"],"K.K":"q","K.V":"@"},"hu":{"ap":["q"],"A":["q"],"l":["q"],"ap.E":"q","l.E":"q"},"fP":{"fD":["f?","q"]},"h":{"aE":[],"bR":["aE"]},"d":{"aE":[],"bR":["aE"]},"v":{"A":["1"],"l":["1"]},"aE":{"bR":["aE"]},"q":{"bR":["q"],"ip":[]},"hn":{"bT":[]},"dZ":{"a_":[]},"c4":{"a_":[]},"bf":{"a_":[]},"eC":{"a_":[]},"fJ":{"a_":[]},"eP":{"a_":[]},"hb":{"a_":[]},"c3":{"a_":[]},"fE":{"a_":[]},"fV":{"a_":[]},"eI":{"a_":[]},"hD":{"bo":[]},"lH":{"ab":[]},"lL":{"v":["d"],"A":["d"],"ab":[],"l":["d"]},"bq":{"v":["d"],"A":["d"],"ab":[],"l":["d"]},"qT":{"v":["d"],"A":["d"],"ab":[],"l":["d"]},"pP":{"v":["d"],"A":["d"],"ab":[],"l":["d"]},"m8":{"v":["d"],"A":["d"],"ab":[],"l":["d"]},"ed":{"v":["d"],"A":["d"],"ab":[],"l":["d"]},"cv":{"v":["d"],"A":["d"],"ab":[],"l":["d"]},"bg":{"v":["h"],"A":["h"],"ab":[],"l":["h"]},"dl":{"v":["h"],"A":["h"],"ab":[],"l":["h"]},"d4":{"bT":[]},"O":{"L":[]},"M":{"L":[],"b2":[]},"aq":{"b3":[],"L":[]},"an":{"b2":[]},"c9":{"bT":[]},"cz":{"b3":[],"L":[]},"bw":{"L":[]},"cc":{"b3":[],"L":[]},"bI":{"b2":[]},"ba":{"L":[]},"b3":{"L":[]},"aJ":{"b3":[],"L":[]},"bt":{"b3":[],"L":[]},"e8":{"bT":[]},"as":{"bT":[]},"cn":{"bT":[]},"bX":{"bT":[]},"eb":{"bT":[]},"bB":{"bT":[]},"ha":{"bT":[]}}'))
A.rp(v.typeUniverse,JSON.parse('{"fw":2,"ax":1,"cx":1,"fk":1,"fG":2}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",i:"The number of bytes to view must be a multiple of 4",f:"Unescaped control character in string at "}
var t=(function rtii(){var s=A.aM
return{bm:s("@<~>"),v:s("b6"),bP:s("bR<@>"),M:s("Q<q>"),W:s("A<@>"),fz:s("a_"),mC:s("ck"),fn:s("ea"),Y:s("cP"),gN:s("l<bZ>"),id:s("l<h>"),fm:s("l<d>"),mr:s("r<bg>"),fa:s("r<dl>"),aQ:s("r<ed>"),jc:s("r<cR>"),iu:s("r<v<b2>>"),lj:s("r<v<L>>"),mW:s("r<cS>"),B:s("r<cm>"),E:s("r<bZ>"),aA:s("r<c_>"),G:s("r<f>"),b3:s("r<bl>"),oz:s("r<fW>"),p9:s("r<eB>"),eh:s("r<+(v<L>,v<b2>)>"),kk:s("r<+(f,as)>"),hr:s("r<+(+(f,as),+originalRgb,path,property,slot(d?,v<q>,as,q?))>"),fK:s("r<b1>"),s:s("r<q>"),e:s("r<E>"),bs:s("r<bq>"),dz:s("r<c7>"),Q:s("r<b2>"),dq:s("r<cZ>"),k:s("r<am>"),hi:s("r<aA>"),gs:s("r<hw>"),o:s("r<L>"),lQ:s("r<O>"),ml:s("r<an>"),gt:s("r<aB>"),n:s("r<h>"),I:s("r<@>"),X:s("r<d>"),mQ:s("r<dl?>"),iP:s("r<v<h>?>"),dI:s("r<bk?>"),dM:s("r<f?>"),k2:s("r<b0?>"),ff:s("r<b1?>"),gP:s("r<E?>"),n1:s("r<am?>"),jf:s("r<aB?>"),fe:s("r<ce?>"),g2:s("r<aE>"),T:s("dm"),m:s("a8"),dY:s("bV"),dX:s("aY<@>"),g:s("Z<f,f>"),ng:s("Z<f,cX>"),f8:s("Z<am,d>"),bR:s("Z<an,d7>"),eB:s("Z<X<q,@>,aq>"),hf:s("Z<f,au<b0>>"),dl:s("Z<f,au<h>>"),kP:s("Z<c7,+(d,d,d)>"),eG:s("Z<cy,au<bk>>"),f4:s("Z<am,X<q,@>>"),aG:s("v<cS>"),e7:s("v<cm>"),ez:s("v<f>"),c_:s("v<bl>"),nC:s("v<+(f,as)>"),bF:s("v<q>"),x:s("v<E>"),p3:s("v<uY>"),R:s("v<b2>"),pi:s("v<cZ>"),fd:s("v<nP>"),u:s("v<L>"),lI:s("v<O>"),fW:s("v<aB>"),bd:s("v<h>"),j:s("v<@>"),L:s("v<d>"),b:s("cS"),bb:s("cm"),ad:s("cn"),bB:s("as"),i3:s("dr"),nK:s("bX"),g6:s("bZ"),eD:s("X<q,bq>"),P:s("X<q,@>"),ac:s("X<am,d>"),f:s("X<@,@>"),fC:s("X<d,am>"),hs:s("X<q,+lastTouch,requiredFrames(d,d)>"),ly:s("X<am,+(d,e)>"),a:s("ds"),hG:s("bk"),dQ:s("cp"),aj:s("b_"),Z:s("c_"),c:s("ay"),K:s("f"),a8:s("cs"),lZ:s("uy"),aK:s("+()"),kE:s("+contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),mO:s("+contentKey,entryKey,frameIndex,frameStep,height,poster,requestId,startFrame,surfaceHandle,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),om:s("+contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),iK:s("+entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),cY:s("+cancelSlot,cancelToken,contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),nt:s("+(f?)"),es:s("+compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),ia:s("+(bY,as)"),km:s("+(X<q,@>,e)"),j7:s("+(f,as)"),ni:s("+(o,o)"),bj:s("+(d,e)"),oQ:s("+lastTouch,requiredFrames(d,d)"),nH:s("+entryKey(f?,f?)"),os:s("+sharedCacheId(f?,f?)"),c6:s("+contentKey,requestId(f?,f?,f?)"),gx:s("+contentKey,scene(f?,f?,f?)"),b1:s("+entryKey,workerRamBytes(f?,f?,f?)"),e2:s("+message,requestId(f?,f?,f?)"),dN:s("+bytes,contentKey,options(f?,f?,f?,f?)"),ai:s("+(q,h,h,h,h)"),fA:s("+deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes(f?,f?,f?,f?,f?)"),dc:s("+bytes,contentKey,options,sourceId,theme(f?,f?,f?,f?,f?,f?)"),lu:s("h_"),in:s("c0<f>"),gi:s("c0<q>"),l:s("bo"),N:s("q"),A:s("E"),aJ:s("V"),do:s("c4"),jv:s("ab"),D:s("bq"),cx:s("dx"),o_:s("eS<d5>"),cI:s("dz<f?>"),d:s("c7"),iQ:s("cX"),oh:s("f_"),p:s("b2"),_:s("a0<@>"),hy:s("a0<d>"),cU:s("a0<~>"),eq:s("b3"),iB:s("cy"),ct:s("M"),C:s("am"),bY:s("b4<X<q,@>>"),gF:s("b4<f>"),eP:s("b4<L>"),lH:s("b4<ce>"),J:s("aA"),jg:s("v3"),t:s("L"),cf:s("bt"),aP:s("hy"),nS:s("d5"),oU:s("au<bk>"),lP:s("au<b0>"),hN:s("au<h>"),kx:s("O"),gL:s("fo<f?>"),dd:s("hB"),be:s("d7"),r:s("an"),cl:s("aB"),a9:s("ce"),y:s("o"),iW:s("o(f)"),i:s("h"),z:s("@"),mY:s("@()"),w:s("@(f)"),U:s("@(f,bo)"),S:s("d"),hB:s("bg(@,e,bg?,d,d)?"),gK:s("aH<ay>?"),mU:s("a8?"),mi:s("v<@>?"),kl:s("v<d>?"),ls:s("X<q,cS>?"),lG:s("X<q,q>?"),f9:s("X<q,E>?"),h:s("X<q,@>?"),lx:s("X<+(q,h,h,h,h),c7>?"),ji:s("X<q,+(X<q,@>,e)>?"),eo:s("c_?"),iD:s("f?"),bT:s("eB?"),ja:s("c0<f>?"),et:s("c0<ce>?"),bl:s("q?"),mc:s("E?"),nh:s("bq?"),dU:s("f_?"),lT:s("cx<@>?"),F:s("c8<@,@>?"),ku:s("cy?"),bQ:s("M?"),V:s("hv?"),ib:s("aA?"),l7:s("d5?"),oi:s("fl?"),iw:s("aB?"),gH:s("ce?"),fU:s("o?"),a5:s("o()?"),jX:s("h?"),aV:s("d?"),jh:s("aE?"),jE:s("~()?"),q:s("aE"),H:s("~"),O:s("~()"),i6:s("~(f)"),b9:s("~(f,bo)"),lc:s("~(q,@)"),oI:s("~(L)"),gJ:s("~(h,h)"),n0:s("~(h,h,h,h,h,h,h,h)"),lD:s("~(d,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.aO=J.fK.prototype
B.a=J.r.prototype
B.M=J.ef.prototype
B.b=J.eg.prototype
B.aP=J.dm.prototype
B.c=J.dn.prototype
B.m=J.cQ.prototype
B.aQ=J.bV.prototype
B.aR=J.eh.prototype
B.ah=A.el.prototype
B.e=A.du.prototype
B.h=A.eo.prototype
B.f=A.ep.prototype
B.ai=A.er.prototype
B.W=A.et.prototype
B.k=A.eu.prototype
B.o=A.c_.prototype
B.aj=J.fX.prototype
B.Y=J.dx.prototype
B.at=new A.e6(A.aM("e6<0&>"))
B.cs=new A.fH()
B.a_=new A.fH()
B.a0=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.au=function() {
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
B.az=function(getTagFallback) {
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
B.av=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.ay=function(hooks) {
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
B.ax=function(hooks) {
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
B.aw=function(hooks) {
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
B.a1=function(hooks) { return hooks; }

B.C=new A.fP()
B.aA=new A.fV()
B.i=new A.iE()
B.aB=new A.iT()
B.p=new A.iU()
B.a2=new A.hl()
B.d=new A.hC()
B.K=new A.hD()
B.aC=new A.bB(0,"png")
B.aD=new A.bB(1,"jpeg")
B.aE=new A.bB(2,"webp")
B.aF=new A.bB(3,"gif")
B.aG=new A.bB(4,"bmp")
B.a3=new A.bB(5,"svg")
B.a4=new A.bB(6,"unknown")
B.a5=new A.e8(0,"strict")
B.t=new A.e8(1,"lenient")
B.ab=s([],t.E)
B.L=new A.e9(null,B.ab)
B.aH=new A.eb(0,"none")
B.aI=new A.eb(2,"medium")
B.aJ=new A.bC("Incompatible FastLottie worker host",null,null)
B.aK=new A.bC("Compressed scene payload must be decoded before worker registration",null,null)
B.aL=new A.bC("Invalid raster worker request",null,null)
B.aM=new A.bC("Expected JSON object at root",null,null)
B.aN=new A.bC("Lottie gzip payload exceeds decode budget",null,null)
B.aS=new A.i5(null)
B.j=s([0],t.n)
B.u=s([0,0],t.n)
B.q=s([0,0,0],t.n)
B.a6=s([1],t.n)
B.x=s([100],t.n)
B.aT=s([100,100],t.n)
B.aU=s([120],t.n)
B.a7=s([135],t.n)
B.a8=s([4],t.n)
B.F=s([5],t.n)
B.aV=s([75],t.n)
B.B=new A.bX(0,"slot")
B.T=new A.bX(1,"path")
B.U=new A.bX(2,"originalColor")
B.V=new A.bX(3,"all")
B.aW=s([B.B,B.T,B.U,B.V],A.aM("r<bX>"))
B.aX=s([10,7,2,7,0,0,0],t.X)
B.aY=s(["assets","comps"],t.s)
B.r=new A.as(0,"color")
B.v=new A.as(1,"opacity")
B.H=new A.as(2,"strokeWidth")
B.S=new A.as(3,"rotation")
B.D=new A.as(4,"position")
B.z=new A.as(5,"scale")
B.A=new A.as(6,"gradient")
B.aZ=s([B.r,B.v,B.H,B.S,B.D,B.z,B.A],A.aM("r<as>"))
B.O=s([],A.aM("r<ea>"))
B.b0=s([],t.mW)
B.y=s([],t.B)
B.ac=s([],t.s)
B.N=s([],t.Q)
B.Q=s([],t.o)
B.aa=s([],A.aM("r<o>"))
B.a9=s([],t.n)
B.P=s([],t.I)
B.b_=s([],A.aM("r<+(o,o)>"))
B.b1=s(["fonts","chars","props"],t.s)
B.ad=s([1,10,100,1000,1e4,1e5,1e6,1e7,1e8,1e9,1e10,1e11,1e12,1e13,1e14,1e15,1e16],t.n)
B.ae=s([127.5],t.n)
B.R=new A.cn(0,"replace")
B.af=new A.cn(1,"add")
B.b5=new A.cn(2,"multiply")
B.b2=s([B.R,B.af,B.b5],A.aM("r<cn>"))
B.b3=s(["_initialize","malloc","free","fastlottie_clear_pixels","fastlottie_fill_solid_spans_v2","fastlottie_blend_rect","fastlottie_blend_solid_v2","fastlottie_inner_shadow","fastlottie_gradient_spans_v2","fastlottie_composite_matte","fl_dense_new","fl_dense_free","fl_dense_trim","fl_dense_raster","fl_dense_raster_solid","fl_bezier_fill_solid"],t.s)
B.b4=s([10,7,7,7,7,7],t.X)
B.G=s([1,10,100,1000,1e4,1e5,1e6,1e7,1e8,1e9,1e10,1e11,1e12,1e13,1e14,1e15],t.n)
B.b6=new A.bY(B.V,B.ac,null)
B.I={}
B.w=new A.bS(B.I,[],A.aM("bS<q,E>"))
B.ag=new A.bS(B.I,[],A.aM("bS<q,bq>"))
B.b7=new A.bS(B.I,[],A.aM("bS<@,@>"))
B.bB=new A.f8(4)
B.X=new A.w(0,0)
B.bC=new A.w(0,-1)
B.bD=new A.w(1,4)
B.bE=new A.w(2,0)
B.bF=new A.w(3,1)
B.bG=new A.w(4,1)
B.bH=new A.w(5,1)
B.bI=new A.w(!1,!1)
B.bJ=new A.w(null,null)
B.bK=new A.aQ(0,0,0)
B.bL=new A.bv([null,null,null,null])
B.bM=new A.bv([0/0,0/0,0/0,0/0])
B.bN=new A.bm(0,0,0,0)
B.bo={ty:0,nm:1,mn:2,ix:3,a:4,p:5,s:6,r:7,so:8,eo:9}
B.bO=new A.Q(B.bo,10,t.M)
B.b9={v:0,i:1,o:2,c:3}
B.bP=new A.Q(B.b9,4,t.M)
B.br={ty:0,nm:1,mn:2,c:3,o:4,a:5,s:6,d:7,ch:8,bm:9,no:10}
B.bQ=new A.Q(B.br,11,t.M)
B.bf={ty:0,nm:1,mn:2,ix:3,v:4}
B.J=new A.Q(B.bf,5,t.M)
B.bw={t:0,s:1,e:2,h:3,i:4,o:5,to:6,ti:7,n:8}
B.bR=new A.Q(B.bw,9,t.M)
B.bj={inv:0,mode:1,pt:2,o:3,x:4,nm:5}
B.bS=new A.Q(B.bj,6,t.M)
B.bu={ddd:0,ind:1,ty:2,nm:3,sr:4,st:5,ip:6,op:7,ks:8,shapes:9,parent:10,ao:11,bm:12,tt:13,td:14,tp:15,masksProperties:16,hasMask:17,ef:18,hd:19,cl:20,ln:21,refId:22,w:23,h:24,ct:25,sw:26,sh:27,sc:28,tm:29,sy:30}
B.bT=new A.Q(B.bu,31,t.M)
B.be={ty:0,nm:1,mn:2,ix:3,hd:4,c:5,o:6,r:7,w:8,lc:9,lj:10,ml:11,ml2:12,d:13,bm:14,g:15,s:16,e:17,t:18,h:19,a:20,fillEnabled:21}
B.bU=new A.Q(B.be,22,t.M)
B.bm={a:0,k:1,ix:2,x:3,l:4}
B.ak=new A.Q(B.bm,5,t.M)
B.bA={v:0,fr:1,ip:2,op:3,w:4,h:5,nm:6,ddd:7,assets:8,layers:9,markers:10,meta:11,fonts:12,chars:13,slots:14,tgs:15,comps:16,fitz:17,props:18}
B.bV=new A.Q(B.bA,19,t.M)
B.bq={ddd:0,ind:1,ty:2,nm:3,sr:4,st:5,ip:6,op:7,ks:8,shapes:9,parent:10,ao:11,bm:12,tt:13,td:14,tp:15,masksProperties:16,hasMask:17,ef:18,hd:19,cl:20,ln:21,refId:22,w:23,h:24,ct:25,sw:26,sh:27,sc:28,tm:29,sy:30,hix:31}
B.bW=new A.Q(B.bq,32,t.M)
B.bx={ty:0,nm:1,mn:2,ix:3,hd:4,it:5,np:6,cix:7,bm:8,cl:9}
B.bX=new A.Q(B.bx,10,t.M)
B.bs={hix:0}
B.al=new A.Q(B.bs,1,t.M)
B.bd={s:0,x:1,y:2,ix:3}
B.bY=new A.Q(B.bd,4,t.M)
B.bz={sid:0,a:1,k:2,ix:3,x:4,l:5}
B.bZ=new A.Q(B.bz,6,t.M)
B.bp={ty:0,nm:1,mn:2,ix:3,hd:4,bm:5,a:6,lj:7,ml:8}
B.c_=new A.Q(B.bp,9,t.M)
B.bt={ty:0,nm:1,mn:2,ix:3,hd:4,bm:5,c:6,o:7,m:8,tr:9}
B.c0=new A.Q(B.bt,10,t.M)
B.bb={ty:0,nm:1,mn:2,ix:3,hd:4,ks:5,ind:6,d:7,bm:8}
B.c1=new A.Q(B.bb,9,t.M)
B.bg={ty:0,nm:1,mn:2,ix:3,hd:4,mm:5,bm:6,cix:7}
B.c2=new A.Q(B.bg,8,t.M)
B.bn={ty:0,nm:1,mn:2,c:3,o:4,a:5,s:6,d:7,ch:8,bm:9,no:10,ls:11}
B.c3=new A.Q(B.bn,12,t.M)
B.am=new A.Q(B.I,0,t.M)
B.bc={a:0,s:1,i:2,f:3,n:4}
B.c4=new A.Q(B.bc,5,t.M)
B.by={ty:0,nm:1,mn:2,ix:3,hd:4,sy:5,pt:6,p:7,r:8,ir:9,is:10,or:11,os:12,d:13,bm:14}
B.c5=new A.Q(B.by,15,t.M)
B.b8={ty:0,nm:1,np:2,mn:3,ix:4,en:5,ef:6}
B.c6=new A.Q(B.b8,7,t.M)
B.ba={ty:0,nm:1,mn:2,ix:3,hd:4,p:5,s:6,r:7,d:8,bm:9}
B.c7=new A.Q(B.ba,10,t.M)
B.bl={n:0,nm:1,v:2}
B.c8=new A.Q(B.bl,3,t.M)
B.bk={ty:0,nm:1,mn:2,ix:3,hd:4,s:5,e:6,o:7,m:8,bm:9}
B.c9=new A.Q(B.bk,10,t.M)
B.bi={ty:0,nm:1,mn:2,ix:3,hd:4,a:5,p:6,s:7,r:8,o:9,sk:10,sa:11,rx:12,ry:13,rz:14,or:15}
B.ca=new A.Q(B.bi,16,t.M)
B.bh={ty:0,nm:1,mn:2,ix:3,hd:4,bm:5,r:6}
B.cb=new A.Q(B.bh,7,t.M)
B.bv={p:0,k:1}
B.cc=new A.Q(B.bv,2,t.M)
B.an=new A.ha(0,"clamp")
B.cd=A.bx("ul")
B.ce=A.bx("lH")
B.cf=A.bx("bg")
B.cg=A.bx("dl")
B.ch=A.bx("pP")
B.ci=A.bx("ed")
B.cj=A.bx("lL")
B.ck=A.bx("f")
B.cl=A.bx("m8")
B.cm=A.bx("cv")
B.cn=A.bx("qT")
B.co=A.bx("bq")
B.l=new A.e(null,null)
B.cp=new A.e(B.l,"layers")
B.ao=new A.c9(0,"fill")
B.cq=new A.c9(1,"setMatte")
B.ap=new A.c9(2,"control")
B.aq=new A.c9(3,"passiveControl")
B.ar=new A.c9(4,"blur")
B.as=new A.c9(5,"dropShadow")
B.n=new A.d4(0,"empty")
B.E=new A.d4(1,"flq")
B.cr=new A.d4(2,"rle32")
B.Z=new A.d4(3,"rawU32")})();(function staticFields(){$.jV=null
$.b5=A.i([],t.G)
$.nl=null
$.nm=null
$.iu=0
$.m_=A.tb()
$.n_=null
$.mZ=null
$.oN=null
$.oD=null
$.oS=null
$.kY=null
$.l6=null
$.mz=null
$.k7=A.i([],A.aM("r<v<f>?>"))
$.dO=null
$.fx=null
$.fy=null
$.mi=!1
$.a2=B.p
$.ou=1
$.nj=1
$.t=null
$.mv=null
$.ag=0
$.dS=0
$.em=null
$.dt=0})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"un","oX",()=>A.l_("_$dart_dartClosure"))
s($,"um","mE",()=>A.l_("_$dart_dartClosure_dartJSInterop"))
s($,"v_","pd",()=>A.il(0))
s($,"vh","pl",()=>B.p.cB(B.p,A.aM("aH<~>()").a(new A.lb()),A.aM("aH<~>")))
s($,"ve","pk",()=>A.i([new J.fL()],A.aM("r<eF>")))
s($,"uO","p3",()=>A.c5(A.iS({
toString:function(){return"$receiver$"}})))
s($,"uP","p4",()=>A.c5(A.iS({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"uQ","p5",()=>A.c5(A.iS(null)))
s($,"uR","p6",()=>A.c5(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"uU","p9",()=>A.c5(A.iS(void 0)))
s($,"uV","pa",()=>A.c5(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"uT","p8",()=>A.c5(A.nI(null)))
s($,"uS","p7",()=>A.c5(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"uX","pc",()=>A.c5(A.nI(void 0)))
s($,"uW","pb",()=>A.c5(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"uZ","mN",()=>A.qV())
s($,"uq","mF",()=>$.pl())
s($,"v8","pj",()=>A.il(4096))
s($,"v6","ph",()=>new A.ko().$0())
s($,"v7","pi",()=>new A.kn().$0())
s($,"vc","dX",()=>A.cJ(B.ck))
s($,"uC","mK",()=>{A.ql()
return $.iu})
s($,"uk","mD",()=>A.ev(0))
s($,"uj","hN",()=>A.il(0))
s($,"uA","p0",()=>A.ev(16384))
s($,"uz","p_",()=>A.il(65536))
s($,"v9","mP",()=>A.h0("content\\('([^']*)'\\)"))
s($,"v2","pg",()=>A.h0("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*transform\\.[xy]Position;\\s*$"))
s($,"v0","pe",()=>A.h0("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*((?:content\\('[^']*'\\)\\.)+)(transform\\.scale|transform\\.rotation|opacity);\\s*$"))
s($,"v1","pf",()=>A.h0('[\\\\"\\x00-\\x1f]'))
s($,"v4","mO",()=>A.h0("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*thisComp\\.layer\\('([^']*)'\\)\\.((?:content\\('[^']*'\\)\\.)+)path;\\s*$"))
s($,"v5","by",()=>{var r=null,q=$.bd()
return A.hE(q,q,$.cL(),$.W(),$.aX(),r,r,r,r,!1)})
s($,"uw","mJ",()=>A.q2())
s($,"vd","mQ",()=>new A.fI(new WeakMap(),"lottieExprHint",A.aM("fI<o>")))
s($,"uo","hO",()=>A.pK(A.lW(0)))
s($,"us","mG",()=>A.lW(0))
s($,"ur","lz",()=>A.lV(0))
s($,"ut","mH",()=>A.ij(0))
s($,"uu","mI",()=>new A.fl(A.lV(0),A.lV(0)))
s($,"uv","oZ",()=>A.lW(0))
s($,"uL","W",()=>A.eM(A.en(A.i([0],t.n)),!1))
s($,"uK","dg",()=>A.eM(A.en(A.i([1],t.n)),!1))
s($,"uI","aX",()=>A.eM(A.en(A.i([100],t.n)),!1))
s($,"uM","bd",()=>A.eM(A.en(A.i([0,0],t.n)),!1))
s($,"uJ","cL",()=>A.eM(A.en(A.i([100,100],t.n)),!1))
s($,"uN","lB",()=>A.eM(A.en(A.i([0,0,0],t.n)),!0))
s($,"uH","lA",()=>A.qO())
s($,"uG","mM",()=>A.qN())
s($,"vf","mR",()=>A.ev(16384))
s($,"va","cM",()=>A.ij(0))
s($,"vb","hP",()=>A.ev(0))
s($,"uB","p1",()=>A.ij(8))
s($,"up","oY",()=>A.ij(0))
s($,"uF","p2",()=>A.ev(16384))
s($,"uE","mL",()=>A.ev(2048))})();(function nativeSupport(){!function(){var s=function(a){var m={}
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
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.co,ArrayBuffer:A.ds,ArrayBufferView:A.es,DataView:A.el,Float32Array:A.du,Float64Array:A.eo,Int16Array:A.fU,Int32Array:A.ep,Int8Array:A.er,Uint16Array:A.et,Uint32Array:A.eu,Uint8ClampedArray:A.ew,CanvasPixelArray:A.ew,Uint8Array:A.c_})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.ax.$nativeSuperclassTag="ArrayBufferView"
A.f4.$nativeSuperclassTag="ArrayBufferView"
A.f5.$nativeSuperclassTag="ArrayBufferView"
A.cp.$nativeSuperclassTag="ArrayBufferView"
A.f6.$nativeSuperclassTag="ArrayBufferView"
A.f7.$nativeSuperclassTag="ArrayBufferView"
A.b_.$nativeSuperclassTag="ArrayBufferView"})()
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
Function.prototype.$7=function(a,b,c,d,e,f,g){return this(a,b,c,d,e,f,g)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.u1
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()