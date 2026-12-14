package export
{
   import config.Config;
   import event.CommonEvent;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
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
      
      public var showBuySkill:MovieClip;
      
      public var arena:MovieClip;
      
      public var submitbtn:SimpleButton;
      
      public var savebtn:SimpleButton;
      
      public var saveInterval:TextField;
      
      public var s4_2:MovieClip;
      
      public var s4_3:MovieClip;
      
      private var gc:Config;
      
      private var __mapAct:Boolean = false;

      private var lastSaveAt:Number = 0;
      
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
         this.showBuySkill.buttonMode = true;
         this.arena.buttonMode = true;
         if(this.gc.player1 && this.gc.player1.protectedObject.lhValue >= 160 || this.gc.player2 && this.gc.player2.protectedObject.lhValue >= 160)
         {
            this.showBuySkill.gotoAndStop(3);
         }
         if(this.gc.playNum == 2)
         {
            this.arena.gotoAndStop(3);
         }
         this.gc.saveTimer = new Timer(1000);
         this.gc.saveTimer.addEventListener(TimerEvent.TIMER,this.__timer);
         this.savebtn.enabled = true;
         this.savebtn.mouseEnabled = true;
         this.gc.logInfoTimer = new Timer(1000);
         this.gc.logInfoTimer.addEventListener(TimerEvent.TIMER,this.__logInfoTimer);
         this.gc.logInfoTimer.start();
      }
      
      private function added(param1:Event) : void
      {
         this.autoSaveOnMapEnter();
         var _zmxi:int = 0;
         var _zmxs:* = undefined;
         var _zmxr:* = undefined;
         var _zmxsh:Shape = null;
         var _zmxyArr:Array = new Array();
         _zmxyArr.push(this.submitbtn);
         _zmxyArr.push(this.savebtn);
         _zmxi = 0;
         while(_zmxi < _zmxyArr.length)
         {
            _zmxs = _zmxyArr[_zmxi];
            if(_zmxs != null)
            {
               try
               {
                  _zmxr = _zmxs.getRect(this);
                  _zmxsh = new Shape();
                  _zmxsh.graphics.beginFill(0,0.01);
                  _zmxsh.graphics.drawRect(_zmxr.x - _zmxs.x,_zmxr.y - _zmxs.y,_zmxr.width,_zmxr.height);
                  _zmxsh.graphics.endFill();
                  _zmxs.hitTestState = _zmxsh;
               }
               catch(e:*)
               {
               }
            }
            _zmxi++;
         }
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         if(!this.gc.isHideDebug || this.gc.isYourFather)
         {
            this.gc.curBigStage = uint(4);
            this.gc.curBigLevel = uint(1);
         }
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
               this["s" + (_loc2_ + 1) + "_" + (_loc4_ + 1)].addEventListener(MouseEvent.MOUSE_DOWN,this.onSelected);
               this["s" + (_loc2_ + 1) + "_" + (_loc4_ + 1)].addEventListener(MouseEvent.ROLL_OVER,this.mOver);
               this["s" + (_loc2_ + 1) + "_" + (_loc4_ + 1)].addEventListener(MouseEvent.ROLL_OUT,this.mOut);
               _loc4_++;
            }
            _loc2_++;
         }
         this["s" + this.gc.curBigStage + "_" + this.gc.curBigLevel].gotoAndStop(3);
         this.showBuySkill.addEventListener(MouseEvent.CLICK,this.buySkill);
         this.showBuySkill.addEventListener(MouseEvent.MOUSE_DOWN,this.buySkill);
         this.showBuySkill.addEventListener(MouseEvent.ROLL_OVER,this.mOver);
         this.showBuySkill.addEventListener(MouseEvent.ROLL_OUT,this.mOut);
         if(this.gc.playNum == 2)
         {
            this.arena.addEventListener(MouseEvent.CLICK,this.arenaClick);
            this.arena.addEventListener(MouseEvent.MOUSE_DOWN,this.arenaClick);
            this.arena.addEventListener(MouseEvent.ROLL_OVER,this.mOver);
            this.arena.addEventListener(MouseEvent.ROLL_OUT,this.mOut);
         }
         this.submitbtn.addEventListener(MouseEvent.CLICK,this.submitScore);
         this.submitbtn.addEventListener(MouseEvent.MOUSE_DOWN,this.submitScore);
         this.savebtn.addEventListener(MouseEvent.CLICK,this.saveGame);
         this.savebtn.addEventListener(MouseEvent.MOUSE_DOWN,this.saveGame);
         this.savebtn.enabled = true;
         this.savebtn.mouseEnabled = true;
         this.savebtn.visible = true;
         this.stage.addEventListener(MouseEvent.MOUSE_DOWN,this.__zmxySaveTap,false,0,true);
         this.stage.addEventListener(MouseEvent.MOUSE_UP,this.__zmxySaveTap,false,0,true);
         this.stage.addEventListener(MouseEvent.MOUSE_UP,this.__zmxyTap,false,0,true);
      }

      private function autoSaveOnMapEnter() : void
      {
         if(this.gc == null || this.gc.memory == null)
         {
            return;
         }
         this.gc.memory.setStorage();
         if(this.gc.memory.lastSaveOk)
         {
            this.gc.showFloatTip("保存成功");
            this.gc.ts.setTxt("保存成功");
            this.addChild(this.gc.ts);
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
         this.showBuySkill.removeEventListener(MouseEvent.ROLL_OVER,this.mOver);
         this.showBuySkill.removeEventListener(MouseEvent.ROLL_OUT,this.mOut);
         this.arena.removeEventListener(MouseEvent.CLICK,this.arenaClick);
         this.arena.removeEventListener(MouseEvent.ROLL_OVER,this.mOver);
         this.arena.removeEventListener(MouseEvent.ROLL_OUT,this.mOut);
         this.submitbtn.removeEventListener(MouseEvent.CLICK,this.submitScore);
         this.savebtn.removeEventListener(MouseEvent.CLICK,this.saveGame);
         this.stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.__zmxySaveTap);
         this.stage.removeEventListener(MouseEvent.MOUSE_UP,this.__zmxySaveTap);
         this.stage.removeEventListener(MouseEvent.MOUSE_UP,this.__zmxyTap);
         this.gc.saveTimer.removeEventListener(TimerEvent.TIMER,this.__timer);
         this.gc.saveTimer.stop();
         this.gc.saveTimer = null;
         this.gc.logInfoTimer.removeEventListener(TimerEvent.TIMER,this.__logInfoTimer);
         this.gc.logInfoTimer.stop();
         this.gc.logInfoTimer = null;
      }
      
      private function __zmxyTap(param1:MouseEvent) : void
      {
         if(this.parent == null || this.stage == null)
         {
            return;
         }
         var _loc2_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc6_:* = null;
         var _loc7_:* = null;
         if(this.savebtn != null && this.savebtn.visible)
         {
            _loc7_ = this.savebtn.getRect(this);
            if(param1.stageX >= _loc7_.x && param1.stageX <= _loc7_.x + _loc7_.width && param1.stageY >= _loc7_.y && param1.stageY <= _loc7_.y + _loc7_.height)
            {
               this.saveGame(null);
               return;
            }
         }
         _loc2_ = 0;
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
               _loc6_ = this["s" + (_loc2_ + 1) + "_" + (_loc4_ + 1)];
               if(_loc6_ != null && _loc6_.visible)
               {
                  _loc7_ = _loc6_.getRect(this);
                  if(param1.stageX >= _loc7_.x && param1.stageX <= _loc7_.x + _loc7_.width && param1.stageY >= _loc7_.y && param1.stageY <= _loc7_.y + _loc7_.height)
                  {
                     _loc6_.dispatchEvent(new MouseEvent(MouseEvent.CLICK,true,false));
                     return;
                  }
               }
               _loc4_++;
            }
            _loc2_++;
         }
         _loc6_ = this.showBuySkill;
         if(_loc6_ != null && _loc6_.visible)
         {
            _loc7_ = _loc6_.getRect(this);
            if(param1.stageX >= _loc7_.x && param1.stageX <= _loc7_.x + _loc7_.width && param1.stageY >= _loc7_.y && param1.stageY <= _loc7_.y + _loc7_.height)
            {
               _loc6_.dispatchEvent(new MouseEvent(MouseEvent.CLICK,true,false));
               return;
            }
         }
         if(this.gc.playNum == 2)
         {
            _loc6_ = this.arena;
            if(_loc6_ != null && _loc6_.visible)
            {
               _loc7_ = _loc6_.getRect(this);
               if(param1.stageX >= _loc7_.x && param1.stageX <= _loc7_.x + _loc7_.width && param1.stageY >= _loc7_.y && param1.stageY <= _loc7_.y + _loc7_.height)
               {
                  _loc6_.dispatchEvent(new MouseEvent(MouseEvent.CLICK,true,false));
               }
            }
         }
      }

      private function __zmxySaveTap(param1:MouseEvent) : void
      {
         if(this.parent == null || this.stage == null || this.savebtn == null || !this.savebtn.visible)
         {
            return;
         }
         var rect:* = this.savebtn.getRect(this);
         if(param1.stageX >= rect.x && param1.stageX <= rect.x + rect.width && param1.stageY >= rect.y && param1.stageY <= rect.y + rect.height)
         {
            this.saveGame(null);
         }
      }
      
      private function mOver(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(2);
      }
      
      private function mOut(param1:MouseEvent) : void
      {
         if(param1.currentTarget != this["s" + this.gc.curBigStage + "_" + this.gc.curBigLevel])
         {
            param1.currentTarget.gotoAndStop(1);
         }
         else
         {
            param1.currentTarget.gotoAndStop(3);
         }
      }
      
      private function arenaClick(param1:MouseEvent) : *
      {
         if(this.__mapAct)
         {
            return;
         }
         this.__mapAct = true;
         this.gc.gameMode = Config.MODE3;
         this.gc.eventManger.dispatchEvent(new CommonEvent("selectStageOver"));
      }
      
      private function onSelected(param1:MouseEvent) : void
      {
         if(this.__mapAct)
         {
            return;
         }
         this.__mapAct = true;
         if(this.gc.playNum == 1)
         {
            this.gc.gameMode = Config.MODE1;
         }
         else if(this.gc.playNum == 2)
         {
            this.gc.gameMode = Config.MODE2;
         }
         this.gc.curStage = uint(int(String(param1.currentTarget.name).substr(1,1)));
         this.gc.curLevel = uint(int(String(param1.currentTarget.name).substr(3,1)));
         this.gc.eventManger.dispatchEvent(new CommonEvent("selectStageOver"));
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      public function doAfterChangeIn() : void
      {
         this.visible = true;
      }
      
      private function buySkill(param1:*) : void
      {
         if(this.__mapAct)
         {
            return;
         }
         this.__mapAct = true;
         this.gc.eventManger.dispatchEvent(new CommonEvent("showBuySkill",{"state":"maping"}));
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function submitScore(param1:*) : void
      {
         var _loc2_:int = 0;
         this.gc.eventManger.dispatchEvent(new CommonEvent("showNightYears"));
      }
      
      private function saveGame(param1:MouseEvent) : void
      {
         var now:Number = new Date().getTime();
         if(now - this.lastSaveAt < 700)
         {
            return;
         }
         this.lastSaveAt = now;
         this.gc.memory.setStorage();
         var text:String = this.gc.memory.lastSaveOk ? "存档成功" : "存档失败";
         this.gc.ts.setTxt(text);
         this.addChild(this.gc.ts);
         this.gc.showFloatTip(text);
      }
      
      private function __logInfoTimer(param1:TimerEvent) : void
      {
         if(GMain.serviceHold)
         {
            this.gc.logInfo = GMain.serviceHold.isLog;
            if(!this.gc.logInfo)
            {
               if(this.parent)
               {
                  this.parent.removeChild(this);
               }
               if(this.gc.hero1)
               {
                  this.gc.hero1.dispose();
                  this.gc.hero1.roleProperies.destory();
               }
               if(this.gc.hero2)
               {
                  this.gc.hero2.dispose();
                  this.gc.hero2.roleProperies.destory();
               }
               this.gc.initData();
               GMain.getInstance().switchSence("GameMenu");
            }
         }
      }
      
      private function __timer(param1:TimerEvent) : void
      {
         this.savebtn.enabled = true;
         this.savebtn.mouseEnabled = true;
         this.saveInterval.text = "";
      }
   }
}
