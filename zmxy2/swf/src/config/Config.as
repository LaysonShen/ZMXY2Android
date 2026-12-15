package config
{
   import PhysicsWorlds.PhysicsWorld;
   import base.*;
   import event.*;
   import export.*;
   import export.saveInterface.SaveInter;
   import flash.display.*;
   import flash.events.*;
   import flash.external.ExternalInterface;
   import flash.net.*;
   import flash.utils.Timer;
   import my.*;
   import storage.*;
   import user.*;
   
   public class Config
   {
      
      static var instance:Config;
      
      public static var MODE1:int = 1;
      
      public static var MODE2:int = 2;
      
      public static var MODE3:int = 3;
       
      
      public var memory:MemoryClass;
      
      public var opening:Boolean = false;
      
      public var openinghhe:Boolean = true;
      
      public var gameinwhere:String = "开场";
      
      public var eventManger:AEventDispatcher;
      
      public var playNum:uint;
      
      public var hero1:BaseHero;
      
      public var hero2:BaseHero;
      
      public var player1:User;
      
      public var player2:User;
      
      public var gameSence:BaseGameSence;
      
      public var gameInfo:GameInfo;
      
      public var pWorld:PhysicsWorld;
      
      public var bg1:FloorBg;
      
      public var bg2:MovieClip;
      
      public var stage:Stage;
      
      public var isStopGame:Boolean = false;
      
      public var vControllor:ViewControllor;
      
      public var keyboardControl:KeyBoardControl;
      
      public var allEquip:AllEquipment;
      
      public var otherList:Array;
      
      public var isAirGame:Boolean = false;
      
      public var hasGetZhuanyuanPresent:Boolean = false;
      
      public var hasGetZhuanyuanPresent2:Boolean = false;
      
      public var MONSTER60_PER_DAY_TIMES:int = 1;
      
      public var ZHUWEI_1_PER_DAY_TIMES:int = 1;
      
      public var ZHUWEI_2_PER_DAY_TIMES:int = 1;
      
      public var ZHUWEI_3_PER_DAY_TIMES:int = 1;
      
      public var monster60Reward:int = 50;
      
      public var needGongxun:int = 0;
      
      public var gongxun:int = 0;
      
      public var zhuwei_1_times:int = 0;
      
      public var zhuwei_2_times:int = 0;
      
      public var zhuwei_3_times:int = 0;
      
      public var monster60RewardTimes:int = 0;
      
      public var curDate:String = "";
      
      public var isHideDebug:Boolean = true;
      
      public var isYourFather:Boolean = false;
      
      public var shenmoEnabled:Boolean = false;
      
      public var openPig:Boolean = false;
      
      public var isFirstPlayGame:Boolean = true;
      
      public var isinthestrengthpack:Boolean = false;
      
      public var isintheselectmap:Boolean = false;
      
      public var isingamemenu:Boolean = false;
      
      public var isingameshop:Boolean = false;
      
      public var curBigStage:uint = 1;
      
      public var curBigLevel:uint = 1;
      
      public var lc:LocalConnection;
      
      public var playerName:String;
      
      public var logInfo:Object;
      
      public var isfirstLogin:Boolean = true;
      
      public var loginAlert:MovieClip;
      
      public var dealAlert:Sprite;
      
      public var saveInter:SaveInter;
      
      public var lastSubmitScore:int;
      
      public var saveIntervelCount:int;
      
      public var saveTimer:Timer;
      
      public var startTime:int;
      
      public var pausepre:int;
      
      public var pauseaft:int;
      
      public var pauseTime:int;
      
      public var endTime:int;
      
      public var dropRateCount:Number;
      
      public var buffHpAddRateCount:Number;
      
      public var moonCakeLuckyCount:Number;
      
      public var moonCakeHpAddCount:Number;
      
      public var moonCakeMpAddCount:Number;
      
      public var moonCakeAtkAddCount:Number;
      
      public var moonCakeDefAddCount:Number;
      
      public var guoqingAtkCount:Number;
      
      public var guoqingDefCount:Number;
      
      public var guoqingHuiHuangCount:Number;
      
      public var protectedPerproty:MyProtectedProperty;
      
      public var ts:Infomation;
      
      public var saveId:int = -1;
      
      public var expolerMd5Hash:String;
      
      public var isManyOpen:Boolean = false;
      
      public var afterManyOpenCheckFunc:Function = null;
      
      public var num1:int = 1;
      
      public var num2:int = 2;
      
      public var num5:int = 3;
      
      public var num7:int = 7;
      
      public var num3:int = 3;
      
      public var num6:int = 6;
      
      public var num4:int = 4;
      
      public var num8:int = 8;
      
      public var num9:int = 9;
      
      public var num0:int = 0;
      
      public var hdInfo:Array;
      
      public var qhsInfo:Array;
      
      public var curLevel:uint = 1;
      
      public var curStage:uint = 4;
      
      public var isLevelClear:Boolean = false;
      
      public var maxMonsterPerScreen:int = 8;
      
      public var gameMode:int;
      
      public var gameScore:Object;
      
      private var urlLoader:Object;
      
      private var getTimeCb:Function;
      
      public function Config()
      {
         this.eventManger = new AEventDispatcher();
         this.allEquip = new AllEquipment();
         this.otherList = new Array();
         this.ts = new Infomation();
         this.hdInfo = [];
         this.qhsInfo = [];
         this.gameScore = {
            "sl1_1":0,
            "sl1_2":0,
            "sl1_3":0,
            "sl2_1":0,
            "sl2_2":0,
            "sl2_3":0,
            "sl3_1":0,
            "sl3_2":0,
            "sl3_3":0,
            "sl4_1":0,
            "sl5_1":0,
            "sl6_1":0,
            "sl7_1":0,
            "sl8_1":0,
            "sl9_1":0
         };
         super();
         if(!instance)
         {
            instance = this;
            this.initData();
            this.setupShenmoBridge();
            this.eventManger.addEventListener("MonsterIsBeat",this.onMonsterIsBeat);
         }
      }
      
      public static function getInstance() : Config
      {
         return instance;
      }
      
      public function shenmoScalePower(param1:Number) : int
      {
         if(!this.shenmoEnabled || isNaN(param1) || param1 <= 0)
         {
            return int(param1);
         }
         return int(param1 * 11);
      }
      
      private function setupShenmoBridge() : void
      {
         var initialState:* = null;
         try
         {
            ExternalInterface.addCallback("zmxySetShenmo",this.setShenmoFromJs);
            initialState = ExternalInterface.call("zmxyGetShenmo");
            this.applyShenmoState(initialState);
            try
            {
               ExternalInterface.call("zmxyShenmoAck",this.shenmoEnabled ? "1" : "0");
            }
            catch(ackError:*)
            {
            }
         }
         catch(e:*)
         {
         }
      }
      
      private function setShenmoFromJs(param1:*) : String
      {
         this.applyShenmoState(param1);
         try
         {
            ExternalInterface.call("zmxyShenmoAck",this.shenmoEnabled ? "1" : "0");
         }
         catch(e:*)
         {
         }
         return this.shenmoEnabled ? "1" : "0";
      }
      
      private function applyShenmoState(param1:*) : void
      {
         this.shenmoEnabled = param1 === true || param1 === 1 || param1 === "1" || param1 === "true";
      }
      
      private function onMonsterIsBeat(param1:CommonEvent) : void
      {
         var data:Array = null;
         var hero:BaseHero = null;
         var damage:int = 0;
         var currentHp:Number = NaN;
         var maxHp:Number = NaN;
         var missingHp:Number = NaN;
         var heal:int = 0;
         if(!this.shenmoEnabled || !param1 || !(param1.data is Array))
         {
            return;
         }
         data = param1.data as Array;
         if(data.length < 2)
         {
            return;
         }
         hero = data[1] as BaseHero;
         damage = int(data[0]);
         if(!hero || damage <= 0 || hero.isDead())
         {
            return;
         }
         currentHp = Number(hero.roleProperies.getHHP());
         maxHp = Number(hero.roleProperies.getSHHP());
         missingHp = maxHp - currentHp;
         if(isNaN(currentHp) || isNaN(maxHp) || missingHp <= 0)
         {
            return;
         }
         heal = int(Math.min(damage,Math.ceil(missingHp)));
         if(heal > 0)
         {
            hero.cureHp(heal);
         }
      }
      
      public function initData() : void
      {
         this.saveId = -1;
         this.openPig = false;
         this.destroyHero();
         if(this.protectedPerproty)
         {
            this.protectedPerproty.clear();
         }
         this.protectedPerproty = new MyProtectedProperty();
         this.player1 = new User();
         this.player1.controlPlayer = 0;
         this.player2 = new User();
         this.player2.controlPlayer = 1;
         this.curBigLevel = 1;
         this.curBigStage = 1;
         this.curStage = 1;
         this.curLevel = 1;
         this.memory = new MemoryClass();
         this.needGongxun = 0;
         this.gongxun = 0;
         this.zhuwei_1_times = 0;
         this.zhuwei_2_times = 0;
         this.zhuwei_3_times = 0;
         this.monster60RewardTimes = 0;
      }
      
      public function destroyHero() : void
      {
         if(this.hero1)
         {
            this.hero1.roleProperies.destory();
            this.hero1.roleProperies = null;
            this.hero1.destroy();
         }
         if(this.hero2)
         {
            this.hero2.roleProperies.destory();
            this.hero2.roleProperies = null;
            this.hero2.destroy();
         }
         this.hero1 = null;
         this.hero2 = null;
      }
      
      public function getGameTime(param1:*) : void
      {
         var _loc2_:Date = null;
         trace("===获取时间===");
         this.getTimeCb = param1;
         if(GMain.serviceHold)
         {
            GMain.serviceHold.getServerTime();
         }
         else
         {
            _loc2_ = new Date();
            this.curDate = _loc2_.getFullYear() + "-" + (_loc2_.getMonth() + 1) + "-" + _loc2_.getDate();
            trace("单机 this.curDate:" + this.curDate);
            this.getTimeCb();
         }
      }
      
      public function showFloatTip(param1:String) : void
      {
         var _loc2_:Infomation = new Infomation();
         _loc2_.setTxt(param1);
         this.stage.addChild(_loc2_);
      }
      
      public function onGetServerTime(param1:*) : void
      {
         if(param1 == "")
         {
            this.ts.setTxt("获取时间失败！请刷新网页");
            this.stage.addChild(this.ts);
            return;
         }
         var _loc2_:Array = param1.split(" ");
         this.curDate = _loc2_[0];
         trace("联机 this.curDate:" + this.curDate);
         if(this.getTimeCb)
         {
            this.getTimeCb();
         }
      }
      
      public function newRole() : void
      {
         if(this.player1.roleid > 0)
         {
            this.hero1 = null;
            this.hero1 = AUtils.getNewObj("export.hero.Role" + this.player1.roleid) as BaseHero;
            this.hero1.name = "1";
            this.hero1.setPlayer(this.player1);
         }
         if(this.player2.roleid > 0)
         {
            this.hero2 = null;
            this.hero2 = AUtils.getNewObj("export.hero.Role" + this.player2.roleid) as BaseHero;
            this.hero2.name = "2";
            this.hero2.setPlayer(this.player2);
         }
      }
      
      public function newGameClick() : void
      {
         this.curBigStage = 1;
         this.curBigLevel = 1;
         this.curStage = 1;
         this.curLevel = 1;
         this.hdInfo = [];
         this.buffHpAddRateCount = 0 - Math.random();
         this.dropRateCount = 0 - Math.random();
         this.moonCakeAtkAddCount = 0 - Math.random();
         this.moonCakeDefAddCount = 0 - Math.random();
         this.moonCakeHpAddCount = 0 - Math.random();
         this.moonCakeLuckyCount = 0 - Math.random();
         this.moonCakeMpAddCount = 0 - Math.random();
         this.guoqingAtkCount = 0 - Math.random();
         this.guoqingDefCount = 0 - Math.random();
         this.guoqingHuiHuangCount = 0 - Math.random();
         this.saveId = -1;
      }
      
      public function destroyGame() : void
      {
         this.otherList = [];
         this.isLevelClear = false;
      }
      
      public function isFb() : Boolean
      {
         return this.curStage == 9 && this.curLevel == 1;
      }
      
      public function isFb1() : Boolean
      {
         return this.curStage == 9 && this.curLevel == 1;
      }
      
      public function getPlayerArray() : Array
      {
         var _loc1_:Array = [];
         if(this.hero1)
         {
            _loc1_.push(this.hero1);
         }
         if(this.hero2)
         {
            _loc1_.push(this.hero2);
         }
         return _loc1_;
      }
      
      public function setDropRateCount() : void
      {
         this.dropRateCount = 86400 + Math.random();
      }
      
      public function setHpAddRateCount() : void
      {
         this.buffHpAddRateCount = 86400 + Math.random();
      }
      
      public function setGuoqingAtkCount() : void
      {
         this.guoqingAtkCount = 86400 + Math.random();
      }
      
      public function setGuoqingDefCount() : void
      {
         this.guoqingDefCount = 86400 + Math.random();
      }
      
      public function setHuiHuang() : void
      {
         this.guoqingHuiHuangCount = 86400 + Math.random();
      }
      
      public function getRandomPlayer() : BaseHero
      {
         var _loc1_:int = Math.random() * this.getPlayerArray().length;
         return this.getPlayerArray()[_loc1_];
      }
      
      public function putQhsInBackPack(param1:BaseHero, param2:String) : void
      {
         param1.getPlayer().djlist = this.putQHsInArray(param2,param1.getPlayer().djlist);
      }
      
      public function set8Storage() : void
      {
         this.isingamemenu = true;
         this.memory.set8Storage();
         var _loc1_:Sprite = AUtils.getNewObj("ManyOpenAlert") as Sprite;
         _loc1_.name = "mask";
         this.stage.addChild(_loc1_);
      }
      
      public function manyOpenCheck() : void
      {
         if(!this.isManyOpen)
         {
            GMain.serviceHold.getData(false,6);
         }
         else
         {
            this.donotopenmany();
         }
      }
      
      public function donotopenmany() : void
      {
         this.ts.setTxt("不要多开啦...真是的...");
         this.stage.addChild(this.ts);
      }
      
      public function putQHsInArray(param1:String, param2:Array = null) : Array
      {
         var _loc3_:MyEquipObj = null;
         var _loc4_:uint = param2.length;
         while(_loc4_-- > 0)
         {
            if(param1 == param2[_loc4_].fillName)
            {
               _loc3_ = param2[_loc4_];
            }
         }
         if(_loc3_ != null)
         {
            _loc3_.setNum(1);
            this.eventManger.dispatchEvent(new Event("CHANGETXT"));
         }
         else
         {
            this.allEquip.reNewAll();
            _loc3_ = this.allEquip.findByName(param1);
            param2.push(_loc3_);
         }
         return param2;
      }
      
      public function openUrl(param1:String) : void
      {
         if(this.isAirGame)
         {
            ExternalInterface.call("openUrl",param1);
         }
         else
         {
            navigateToURL(new URLRequest(param1),"_blank");
         }
      }
      
      public function openPay() : void
      {
         var _loc1_:Object = {
            "index":2,
            "username":this.logInfo.name,
            "role":this.logInfo.nickName
         };
         ExternalInterface.call("openPay",JSON.stringify(_loc1_));
      }
      
      public function goBack() : void
      {
         ExternalInterface.call("goBack");
      }
   }
}
