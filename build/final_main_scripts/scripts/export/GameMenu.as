package export
{
   import base.BaseHero;
   import com.hexagonstar.util.debug.Debug;
   import config.Config;
   import event.CommonEvent;
   import flash.display.Shape;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.net.FileReference;
   import manager.SoundManager;
   import user.User;
   
   public class GameMenu extends Sprite
   {
       
      
      public var _data:FileReference;
      
      public var simpleGame:SimpleButton;
      
      public var doubleGame:SimpleButton;
      
      public var successRoom:SimpleButton;
      
      public var gameShop:SimpleButton;
      
      public var gameHelp:SimpleButton;
      
      public var gameRecommend:SimpleButton;
      
      public var aboutUs:SimpleButton;
      
      public var backbtn:SimpleButton;
      
      public var continueGame:SimpleButton;
      
      public var newGame:SimpleButton;
      
      public var tangseng:SimpleButton;
      
      public var wukong:SimpleButton;
      
      private var isnew:Boolean;
      
      private var gc:Config;
      
      private var currentName:String;
      
      var readid:uint = 0;
      
      public function GameMenu()
      {
         super();
         this._data = new FileReference();
         this.gc = Config.getInstance();
         this.gc.initData();
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
      }
      
      private function added(param1:Event) : *
      {
         var _zmxi:int = 0;
         var _zmxs:* = undefined;
         var _zmxr:* = undefined;
         var _zmxsh:Shape = null;
         var _zmxyArr:Array = new Array();
         _zmxyArr.push(this.simpleGame);
         _zmxyArr.push(this.doubleGame);
         _zmxyArr.push(this.successRoom);
         _zmxyArr.push(this.gameShop);
         _zmxyArr.push(this.gameHelp);
         _zmxyArr.push(this.gameRecommend);
         _zmxyArr.push(this.aboutUs);
         _zmxyArr.push(this.newGame);
         _zmxyArr.push(this.continueGame);
         _zmxyArr.push(this.backbtn);
         _zmxyArr.push(this.tangseng);
         _zmxyArr.push(this.wukong);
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
         this._data.addEventListener(Event.SELECT,this.onSelected);
         this._data.addEventListener(Event.COMPLETE,this.onComplete);
         this.simpleGame.addEventListener(MouseEvent.CLICK,this.selectNum);
         this.doubleGame.addEventListener(MouseEvent.CLICK,this.selectNum);
         this.backbtn.addEventListener(MouseEvent.CLICK,this.backClick);
         this.continueGame.addEventListener(MouseEvent.CLICK,this.continueGameGetTime);
         this.newGame.addEventListener(MouseEvent.CLICK,this.newGameGetTime);
         this.gameHelp.addEventListener(MouseEvent.CLICK,this.hellpClick);
         this.aboutUs.addEventListener(MouseEvent.CLICK,this.about);
         this.tangseng.addEventListener(MouseEvent.CLICK,this.tangSeng);
         this.wukong.addEventListener(MouseEvent.CLICK,this.wuKong);
         this.gameShop.addEventListener(MouseEvent.CLICK,this.shoping);
         this.successRoom.addEventListener(MouseEvent.CLICK,this.sroom);
         this.gc.playerName = "";
         SoundManager.play("begin");
      }
      
      private function removed(param1:Event) : *
      {
         this._data.removeEventListener(Event.SELECT,this.onSelected);
         this._data.removeEventListener(Event.COMPLETE,this.onComplete);
         this.simpleGame.removeEventListener(MouseEvent.CLICK,this.selectNum);
         this.doubleGame.removeEventListener(MouseEvent.CLICK,this.selectNum);
         this.backbtn.removeEventListener(MouseEvent.CLICK,this.backClick);
         this.continueGame.removeEventListener(MouseEvent.CLICK,this.continueGameGetTime);
         this.newGame.removeEventListener(MouseEvent.CLICK,this.newGameGetTime);
         this.gameHelp.removeEventListener(MouseEvent.CLICK,this.hellpClick);
         this.aboutUs.removeEventListener(MouseEvent.CLICK,this.about);
         this.tangseng.removeEventListener(MouseEvent.CLICK,this.tangSeng);
         this.wukong.removeEventListener(MouseEvent.CLICK,this.wuKong);
         this.gameShop.removeEventListener(MouseEvent.CLICK,this.shoping);
         this.successRoom.removeEventListener(MouseEvent.CLICK,this.sroom);
      }
      
      private function about(param1:MouseEvent) : void
      {
         SoundManager.play("xz");
         this.gc.eventManger.dispatchEvent(new CommonEvent("showAboutUs"));
      }
      
      private function backClick(param1:MouseEvent) : void
      {
         SoundManager.play("xz");
         this.showMenu();
      }
      
      private function onSelected(param1:Event) : void
      {
         this._data.load();
      }
      
      private function newGameGetTime(param1:MouseEvent) : void
      {
         this.gc.getGameTime(this.newGameClick);
      }
      
      private function continueGameGetTime(param1:MouseEvent) : void
      {
         this.gc.getGameTime(this.continueClick);
      }
      
      private function continueClick() : void
      {
         SoundManager.play("xz");
         this.isnew = false;
         if(!this.gc.memory.judgeSave())
         {
            this.gc.ts.setTxt("没有找到存档");
            this.addChild(this.gc.ts);
            return;
         }
         if(this.gc.playNum == 1)
         {
            this.showTW();
         }
         else if(this.gc.playNum == 2)
         {
            this.continueStart(2);
         }
      }
      
      private function newGameClick() : void
      {
         SoundManager.play("xz");
         this.isnew = true;
         this.doAfterChangeOut();
         this.showMenu();
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function onComplete(param1:Event) : void
      {
         var _loc2_:Object = null;
         var _loc4_:String = this._data.data;
         if(_loc4_ == null || _loc4_ == "")
         {
            _loc4_ = this.gc.memory.so.data.saveData;
         }
         if(_loc4_ == null || _loc4_ == "")
         {
            this.gc.ts.setTxt("没有找到存档");
            this.addChild(this.gc.ts);
            return;
         }
         _loc2_ = JSON.parse(_loc4_);
         if(_loc2_.playNum != this.gc.playNum)
         {
            this.gc.ts.setTxt("角色数量错误,请检查存档!");
            this.addChild(this.gc.ts);
            return;
         }
         this.gc.player1.setSaveObj(_loc2_.player1_obj);
         this.gc.player2.setSaveObj(_loc2_.player2_obj);
         this.gc.curBigLevel = uint(_loc2_.curBigLevel);
         this.gc.curBigStage = uint(_loc2_.curBigStage);
         if(_loc2_.gongxun != undefined)
         {
            this.gc.gongxun = int(_loc2_.gongxun);
         }
         if(_loc2_.cangetDHQF != undefined)
         {
            this.gc.cangetDHQF = Boolean(_loc2_.cangetDHQF);
         }
         else
         {
            this.gc.cangetDHQF = true;
         }
         if(_loc2_.cangetJGZ != undefined)
         {
            this.gc.cangetJGZ = Boolean(_loc2_.cangetJGZ);
         }
         else
         {
            this.gc.cangetJGZ = true;
         }
         if(_loc2_.lastDate != undefined)
         {
            if(_loc2_.lastDate != this.gc.curDate)
            {
               this.gc.monster24RewardTimes = 0;
               this.gc.zhuwei_1_times = 0;
               this.gc.zhuwei_2_times = 0;
               this.gc.zhuwei_3_times = 0;
            }
            else
            {
               this.gc.monster24RewardTimes = int(_loc2_.monster24RewardTimes);
               this.gc.zhuwei_1_times = int(_loc2_.zhuwei_1_times);
               this.gc.zhuwei_2_times = int(_loc2_.zhuwei_2_times);
               this.gc.zhuwei_3_times = int(_loc2_.zhuwei_3_times);
            }
         }
         if(this.gc.playNum == 1)
         {
            this.newRole(this.gc.player1.getControlPlayer() + 1,this.gc.player1.roleid);
         }
         if(this.gc.playNum == 2)
         {
            this.newRole(this.gc.player1.getControlPlayer() + 1,this.gc.player1.roleid);
            this.newRole(this.gc.player2.getControlPlayer() + 1,this.gc.player2.roleid);
         }
         this.gc.ts.setTxt("读取成功!");
         this.addChild(this.gc.ts);
         GMain.getInstance().switchSence("showStageMap");
      }
      
      private function newRole(param1:int, param2:int) : void
      {
         this.gc["hero" + param1] = AUtils.getNewObj("export.hero.Role" + param2) as BaseHero;
         this.gc["hero" + param1].x = 300;
         this.gc["hero" + param1].y = 100;
         this.gc["hero" + param1].name = param1 + "";
         this.gc["hero" + param1].setPlayer(this.gc["player" + param1]);
         this.gc["hero" + param1].roleProperies.setinitExper(User(this.gc["player" + param1]).protectedObject.curExp);
         this.gc["hero" + param1].roleProperies.setinitLevel(User(this.gc["player" + param1]).protectedObject.curLevel);
      }
      
      private function continueStart(param1:uint) : void
      {
         if(!this.gc.memory.searchSave(param1))
         {
            this.gc.ts.setTxt("没有找到存档");
            this.addChild(this.gc.ts);
            return;
         }
         this.gc.memory.getStorage(param1);
         this.isnew = false;
         this.doAfterChangeOut();
         this.showMenu();
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function tangSeng(param1:MouseEvent) : void
      {
         SoundManager.play("xz");
         this.continueStart(0);
      }
      
      private function wuKong(param1:MouseEvent) : void
      {
         SoundManager.play("xz");
         this.continueStart(1);
      }
      
      private function selectNum(param1:MouseEvent) : *
      {
         this.currentName = param1.currentTarget.name;
         this.doSelectNum();
      }
      
      public function doSelectNum() : void
      {
         var _loc1_:Boolean = true;
         SoundManager.play("xz");
         Debug.trace("this.currentName:" + this.currentName);
         if(this.currentName == "simpleGame")
         {
            this.gc.playNum = uint(1);
            this.gc.gameMode = 1;
         }
         else if(this.currentName == "doubleGame")
         {
            this.gc.playNum = uint(2);
            this.gc.gameMode = 2;
         }
         _loc1_ = this.gc.memory.judgeSave();
         this.hideMenu(_loc1_);
      }
      
      private function showTW() : void
      {
         if(this.gc.memory.searchSave(1) && this.gc.memory.searchSave(0))
         {
            this.wukong.x = 751.15;
            this.wukong.y = 195;
            this.tangseng.x = 751.15;
            this.tangseng.y = 248.8;
         }
         else if(this.gc.memory.searchSave(1))
         {
            this.wukong.x = 751.15;
            this.wukong.y = 248.8;
         }
         else if(this.gc.memory.searchSave(0))
         {
            this.tangseng.x = 751.15;
            this.tangseng.y = 248.8;
         }
         this.backbtn.x = 800;
         this.continueGame.x = 1110;
         this.newGame.x = 1110;
         this.newGame.y = 314.35;
      }
      
      public function showAndHide() : void
      {
         var _loc1_:Boolean = false;
         Debug.trace("--showAndHide--");
         if(this.gc.playNum == 1)
         {
            ++this.readid;
         }
         else if(this.gc.playNum == 2)
         {
            this.readid = uint(2);
         }
         if(this.readid >= 2)
         {
            _loc1_ = this.gc.memory.judgeSave();
            this.hideMenu(_loc1_);
         }
      }
      
      private function hideMenu(param1:Boolean) : void
      {
         this.simpleGame.x = 1110;
         this.doubleGame.x = 1110;
         this.successRoom.x = 1110;
         this.gameShop.x = 1110;
         this.gameHelp.x = 1110;
         this.gameRecommend.x = 1110;
         this.aboutUs.x = 1110;
         this.backbtn.x = 800;
         this.continueGame.x = 800;
         this.newGame.x = 800;
         this.newGame.y = 205.5;
      }
      
      private function showMenu() : void
      {
         this.simpleGame.x = 751.15;
         this.doubleGame.x = 751.15;
         this.successRoom.x = 751.15;
         this.gameShop.x = 751.15;
         this.gameHelp.x = 751.15;
         this.gameRecommend.x = 751.15;
         this.aboutUs.x = 751.15;
         this.backbtn.x = 1110;
         this.continueGame.x = 1110;
         this.newGame.x = 1110;
         this.newGame.y = 314.35;
         this.wukong.x = 1110;
         this.wukong.y = 338.05;
         this.tangseng.x = 1110;
         this.tangseng.y = 387.55;
      }
      
      private function hellpClick(param1:*) : void
      {
         SoundManager.play("xz");
         this.gc.eventManger.dispatchEvent(new CommonEvent("GameHelp",{"state":"menu"}));
      }
      
      public function doAfterChangeOut() : void
      {
         if(this.isnew)
         {
            this.gc.eventManger.dispatchEvent(new Event("StartSelectRole"));
         }
         else
         {
            this.gc.eventManger.dispatchEvent(new Event("SelectOver"));
         }
      }
      
      private function shoping(param1:MouseEvent) : void
      {
         this.gc.ts.setTxt("暂未开放，敬请期待");
         this.addChild(this.gc.ts);
      }
      
      private function sroom(param1:MouseEvent) : void
      {
         this.gc.ts.setTxt("暂未开放，敬请期待");
         this.addChild(this.gc.ts);
      }
   }
}
