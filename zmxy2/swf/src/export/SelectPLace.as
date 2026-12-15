package export
{
   import config.*;
   import event.*;
   import export.huodong.*;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.*;
   import flash.net.URLLoader;
   import flash.text.TextField;
   import flash.utils.*;
   import my.MyEquipObj;
   
   public class SelectPLace extends Sprite
   {
       
      
      public var s1_1:MovieClip;
      
      public var s1_2:MovieClip;
      
      public var s1_3:MovieClip;
      
      public var s2_1:MovieClip;
      
      public var s2_2:MovieClip;
      
      public var s2_3:MovieClip;
      
      public var s3_1:MovieClip;
      
      public var s3_2:MovieClip;
      
      public var s3_3:MovieClip;
      
      public var s4_1:MovieClip;
      
      public var showBuySkill:SimpleButton;
      
      public var arena:MovieClip;
      
      public var submitbtn:SimpleButton;
      
      public var ldl:SimpleButton;
      
      public var scgm:SimpleButton;
      
      public var savebtn:SimpleButton;
      
      public var saveInterval:TextField;
      
      public var btnback:SimpleButton;
      
      public var btnnmg:MovieClip;
      
      public var huodongbtn:SimpleButton;
      
      public var lxdy:MovieClip;
      
      public var s4_2:MovieClip;
      
      public var s4_3:MovieClip;
      
      private var gc:Config;
      
      private var urlLoader:URLLoader;
      
      public function SelectPLace()
      {
         super();
         this.gc = Config.getInstance();
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
         this.init();
      }
      
      private function init() : void
      {
         var _loc2_:uint = 0;
         if(!this.gc.isHideDebug)
         {
            this.gc.curBigStage = 4;
         }
         var _loc1_:uint = 0;
         while(_loc1_ < 4)
         {
            _loc2_ = 0;
            while(_loc2_ < 3)
            {
               this["s" + (_loc1_ + 1) + "_" + (_loc2_ + 1)].buttonMode = true;
               _loc2_++;
            }
            _loc1_++;
         }
         this.arena.buttonMode = true;
         if(this.gc.playNum == 2)
         {
            this.arena.gotoAndStop(3);
         }
         this.gc.saveTimer = new Timer(1000);
         this.gc.saveTimer.addEventListener(TimerEvent.TIMER,this.__timer);
         if(this.gc.saveIntervelCount != 0)
         {
            this.savebtn.enabled = false;
            this.savebtn.mouseEnabled = false;
            this.gc.saveTimer.start();
         }
      }
      
      private function added(param1:Event) : void
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc2_:uint = 0;
         while(_loc2_ < this.gc.curBigStage)
         {
            _loc3_ = _loc2_ + 1;
            if(_loc3_ < this.gc.curBigStage)
            {
               _loc3_ = 3;
            }
            else
            {
               _loc3_ = this.gc.curBigLevel;
            }
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               this["s" + (_loc2_ + 1) + "_" + (_loc4_ + 1)].addEventListener(MouseEvent.CLICK,this.onSelected);
               this["s" + (_loc2_ + 1) + "_" + (_loc4_ + 1)].addEventListener(MouseEvent.ROLL_OVER,this.mOver);
               this["s" + (_loc2_ + 1) + "_" + (_loc4_ + 1)].addEventListener(MouseEvent.ROLL_OUT,this.mOut);
               _loc4_++;
            }
            _loc2_++;
         }
         this["s" + this.gc.curBigStage + "_" + this.gc.curBigLevel].gotoAndStop(2);
         this.showBuySkill.addEventListener(MouseEvent.CLICK,this.buySkill);
         if(this.gc.playNum == 2)
         {
            this.arena.addEventListener(MouseEvent.CLICK,this.arenaClick);
            this.arena.addEventListener(MouseEvent.ROLL_OVER,this.mOver);
            this.arena.addEventListener(MouseEvent.ROLL_OUT,this.mOut);
         }
         this.submitbtn.addEventListener(MouseEvent.CLICK,this.submitScore);
         this.savebtn.addEventListener(MouseEvent.CLICK,this.saveGame);
         this.ldl.addEventListener(MouseEvent.CLICK,this.ldlClick);
         this.scgm.addEventListener(MouseEvent.CLICK,this.scgmClick);
         this.btnback.addEventListener(MouseEvent.CLICK,this.backtomenu);
         this.huodongbtn.addEventListener(MouseEvent.CLICK,this.huodongClick);
         this.btnnmg.buttonMode = true;
         this.btnnmg.addEventListener(MouseEvent.CLICK,this.nmgClick);
         this.btnnmg.addEventListener(MouseEvent.ROLL_OVER,this.mOver);
         this.btnnmg.addEventListener(MouseEvent.ROLL_OUT,this.mOut);
         this.lxdy.buttonMode = true;
         this.lxdy.addEventListener(MouseEvent.CLICK,this.lxdyClick);
         this.lxdy.addEventListener(MouseEvent.ROLL_OVER,this.mOver);
         this.lxdy.addEventListener(MouseEvent.ROLL_OUT,this.mOut);
         this.gc.isintheselectmap = true;
         this.stage.addEventListener(MouseEvent.MOUSE_UP,this.stageTouchFallback,false,0,true);
         if(this.gc.hero1 != null)
         {
            if(this.gc.saveId < 0)
            {
               this.gc.saveId = 0;
            }
            this.doSaveGame();
         }
      }
      
      private function removed(param1:Event) : void
      {
         var _loc3_:uint = 0;
         var _loc2_:uint = 0;
         while(_loc2_ < 4)
         {
            _loc3_ = 0;
            while(_loc3_ < 3)
            {
               this["s" + (_loc2_ + 1) + "_" + (_loc3_ + 1)].removeEventListener(MouseEvent.CLICK,this.onSelected);
               this["s" + (_loc2_ + 1) + "_" + (_loc3_ + 1)].removeEventListener(MouseEvent.ROLL_OVER,this.mOver);
               this["s" + (_loc2_ + 1) + "_" + (_loc3_ + 1)].removeEventListener(MouseEvent.ROLL_OUT,this.mOut);
               _loc3_++;
            }
            _loc2_++;
         }
         this.showBuySkill.removeEventListener(MouseEvent.CLICK,this.buySkill);
         this.arena.removeEventListener(MouseEvent.CLICK,this.arenaClick);
         this.arena.removeEventListener(MouseEvent.ROLL_OVER,this.mOver);
         this.arena.removeEventListener(MouseEvent.ROLL_OUT,this.mOut);
         this.submitbtn.removeEventListener(MouseEvent.CLICK,this.submitScore);
         this.savebtn.removeEventListener(MouseEvent.CLICK,this.saveGame);
         this.ldl.removeEventListener(MouseEvent.CLICK,this.ldlClick);
         this.scgm.removeEventListener(MouseEvent.CLICK,this.scgmClick);
         this.huodongbtn.removeEventListener(MouseEvent.CLICK,this.huodongClick);
         this.btnback.removeEventListener(MouseEvent.CLICK,this.backtomenu);
         this.btnnmg.removeEventListener(MouseEvent.CLICK,this.nmgClick);
         this.btnnmg.removeEventListener(MouseEvent.ROLL_OVER,this.mOver);
         this.btnnmg.removeEventListener(MouseEvent.ROLL_OUT,this.mOut);
         this.gc.saveTimer.removeEventListener(TimerEvent.TIMER,this.__timer);
         this.gc.saveTimer.stop();
         this.gc.saveTimer = null;
         this.stage.removeEventListener(MouseEvent.MOUSE_UP,this.stageTouchFallback,false);
         this.gc.isintheselectmap = false;
      }
      
      private function mOver(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(3);
      }
      
      private function mOut(param1:MouseEvent) : void
      {
         if(param1.currentTarget != this["s" + this.gc.curBigStage + "_" + this.gc.curBigLevel])
         {
            param1.currentTarget.gotoAndStop(1);
         }
         else
         {
            param1.currentTarget.gotoAndStop(2);
         }
      }
      
      private function arenaClick(param1:MouseEvent) : *
      {
         if(this.gc.isManyOpen)
         {
            this.gc.donotopenmany();
            return;
         }
         this.gc.gameMode = Config.MODE3;
         this.gc.eventManger.dispatchEvent(new CommonEvent("selectStageOver"));
      }
      
      private function onSelected(param1:MouseEvent) : void
      {
         if(this.gc.isManyOpen)
         {
            this.gc.donotopenmany();
            return;
         }
         if(this.gc.playNum == 1)
         {
            this.gc.gameMode = Config.MODE1;
         }
         else if(this.gc.playNum == 2)
         {
            this.gc.gameMode = Config.MODE2;
         }
         this.gc.curStage = int(String(param1.currentTarget.name).substr(1,1));
         this.gc.curLevel = int(String(param1.currentTarget.name).substr(3,1));
         this.gc.eventManger.dispatchEvent(new CommonEvent("selectStageOver"));
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function stageTouchFallback(param1:MouseEvent) : void
      {
         if(this.gc.isManyOpen || this.stage == null)
         {
            return;
         }
         var _loc2_:flash.geom.Point = this.globalToLocal(new flash.geom.Point(param1.stageX,param1.stageY));
         var _loc3_:uint = 0;
         while(_loc3_ < this.gc.curBigStage)
         {
            var _loc4_:uint = _loc3_ + 1;
            var _loc5_:uint = _loc4_ < this.gc.curBigStage ? 3 : this.gc.curBigLevel;
            var _loc6_:uint = 0;
            while(_loc6_ < _loc5_)
            {
               var _loc7_:MovieClip = this["s" + _loc4_ + "_" + (_loc6_ + 1)] as MovieClip;
               if(_loc7_ != null)
               {
                  var _loc8_:flash.geom.Rectangle = _loc7_.getBounds(this);
                  if(_loc2_.x >= _loc8_.x - 10 && _loc2_.x <= _loc8_.x + _loc8_.width + 10 && _loc2_.y >= _loc8_.y - 10 && _loc2_.y <= _loc8_.y + _loc8_.height + 10)
                  {
                     if(this.gc.playNum == 1)
                     {
                        this.gc.gameMode = Config.MODE1;
                     }
                     else if(this.gc.playNum == 2)
                     {
                        this.gc.gameMode = Config.MODE2;
                     }
                     this.gc.curStage = _loc4_;
                     this.gc.curLevel = _loc6_ + 1;
                     this.gc.eventManger.dispatchEvent(new CommonEvent("selectStageOver"));
                     if(this.parent)
                     {
                        this.parent.removeChild(this);
                     }
                     return;
                  }
               }
               _loc6_++;
            }
            _loc3_++;
         }
      }
            public function doAfterChangeIn() : void
      {
         this.visible = true;
      }
      
      private function buySkill(param1:*) : void
      {
         if(this.gc.isManyOpen)
         {
            this.gc.donotopenmany();
            return;
         }
         this.gc.eventManger.dispatchEvent(new CommonEvent("showBuySkill",{"state":"maping"}));
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function submitScore(param1:*) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         if(this.gc.isManyOpen)
         {
            this.gc.donotopenmany();
            return;
         }
         if(GMain.serviceHold)
         {
            _loc2_ = 0;
            _loc3_ = 1;
            while(_loc3_ <= 3)
            {
               _loc4_ = 1;
               while(_loc4_ <= 3)
               {
                  _loc2_ += this.gc.gameScore["sl" + _loc3_ + "_" + _loc4_] == undefined ? 0 : this.gc.gameScore["sl" + _loc3_ + "_" + _loc4_];
                  _loc4_++;
               }
               _loc3_++;
            }
            this.gc.gameScore.sl8_1 = this.gc.gameScore.sl8_1 == undefined ? 0 : this.gc.gameScore.sl8_1;
            this.gc.gameScore.sl9_1 = this.gc.gameScore.sl9_1 == undefined ? 0 : this.gc.gameScore.sl9_1;
            _loc2_ += this.gc.gameScore.sl4_1 == undefined ? 0 : this.gc.gameScore.sl4_1;
            _loc2_ += this.gc.gameScore.sl5_1 == undefined ? 0 : this.gc.gameScore.sl5_1;
            _loc2_ += this.gc.gameScore.sl6_1 == undefined ? 0 : this.gc.gameScore.sl6_1;
            _loc2_ += this.gc.gameScore.sl7_1 == undefined ? 0 : this.gc.gameScore.sl7_1;
            _loc2_ += this.gc.gameScore.sl8_1 == undefined ? 0 : this.gc.gameScore.sl8_1;
            _loc2_ += this.gc.gameScore.sl9_1 == undefined ? 0 : this.gc.gameScore.sl9_1;
            if(this.gc.lastSubmitScore != _loc2_)
            {
               this.gc.lastSubmitScore = _loc2_;
               GMain.serviceHold.showRefer(int(_loc2_));
            }
         }
      }
      
      private function ldlClick(param1:MouseEvent) : void
      {
         if(this.gc.isManyOpen)
         {
            this.gc.donotopenmany();
            return;
         }
         this.gc.eventManger.dispatchEvent(new CommonEvent("showStrengthEquip",{"state":"maping"}));
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function scgmClick(param1:MouseEvent) : void
      {
         this.gc.eventManger.dispatchEvent(new CommonEvent("showShoping"));
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function saveGame(param1:MouseEvent) : void
      {
         if(this.gc.isManyOpen)
         {
            this.gc.donotopenmany();
            return;
         }
         this.doSaveGame();
      }
      
      private function doSaveGame() : void
      {
         if(GMain.serviceHold)
         {
            this.gc.logInfo = GMain.serviceHold.isLog;
            if(this.gc.isHideDebug)
            {
               if(this.gc.saveIntervelCount <= 0)
               {
                  if(this.gc.saveId < 0)
                  {
                     this.gc.saveId = 0;
                  }
                  this.gc.memory.setStorage(this.gc.saveId);
                  this.gc.saveIntervelCount = 1;
                  this.gc.saveTimer.start();
               }
            }
         }
      }
      
      private function __timer(param1:TimerEvent) : void
      {
         if(this.gc.saveIntervelCount > 0)
         {
            --this.gc.saveIntervelCount;
            this.saveInterval.text = "(" + String(this.gc.saveIntervelCount) + ")";
            this.savebtn.enabled = false;
            this.savebtn.mouseEnabled = false;
         }
         else
         {
            this.savebtn.enabled = true;
            this.savebtn.mouseEnabled = true;
            this.saveInterval.text = "";
         }
      }
      
      private function backtomenu(param1:MouseEvent) : void
      {
         GMain.getInstance().switchSence("GameMenu");
         this.gc.initData();
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function huodongClick(param1:MouseEvent) : void
      {
         var _loc3_:MyEquipObj = null;
         var _loc2_:ZMPresent2025 = AUtils.getNewObj("export.huodong.ZMPresent2025") as ZMPresent2025;
         _loc2_.name = "ZMPresent2025";
         this.parent.addChild(_loc2_);
      }
      
      private function nmgClick(param1:MouseEvent) : void
      {
         if(this.gc.playNum == 1)
         {
            this.gc.gameMode = Config.MODE1;
         }
         else if(this.gc.playNum == 2)
         {
            this.gc.gameMode = Config.MODE2;
         }
         this.gc.curStage = 6;
         this.gc.curLevel = 1;
         if(this.gc.openinghhe)
         {
            this.gc.gameinwhere = "红孩儿副本";
            this.gc.eventManger.dispatchEvent(new CommonEvent("ShowOpenAnimation"));
         }
         else
         {
            this.gc.eventManger.dispatchEvent(new CommonEvent("selectStageOver"));
         }
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function lxdyClick(param1:MouseEvent) : void
      {
         this.gc.curStage = 10;
         this.gc.curLevel = 1;
         this.gc.eventManger.dispatchEvent(new CommonEvent("selectStageOver"));
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
   }
}
