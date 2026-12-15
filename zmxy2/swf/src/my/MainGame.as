package my
{
   import base.*;
   import com.greensock.*;
   import config.*;
   import event.*;
   import export.*;
   import flash.display.*;
   import flash.events.*;
   import flash.utils.*;
   import manager.*;
   
   public class MainGame
   {
      
      private static var _this:MainGame;
       
      
      private var gc:Config;
      
      private var root:Sprite;
      
      public function MainGame(param1:Sprite)
      {
         super();
         this.gc = Config.getInstance();
         this.root = param1;
         this.gc.eventManger.addEventListener("LevelClear",this.__levelClear);
         this.gc.eventManger.addEventListener("fbfbfbfb",this.__fbfbfbfb);
         if(!_this)
         {
            _this = this;
         }
      }
      
      public static function getInstance() : MainGame
      {
         return _this;
      }
      
      public function GameStart(param1:uint = 1, param2:uint = 1) : void
      {
         var name:String = null;
         var stage:uint = param1;
         var level:uint = param2;
         try
         {
            AUtils.getClass("files" + stage);
         }
         catch(e:*)
         {
            trace(e);
            name = stage + "";
            if(name == "1")
            {
               name = "1_v6";
            }
            else if(name == "5")
            {
               name = "5_v7";
            }
            if(name == "5")
            {
               GMain.getInstance().loader.loadByName(name,function():*
               {
                  GMain.getInstance().loader.loadByName("1",newGame);
               });
            }
            else
            {
               GMain.getInstance().loader.loadByName(name,newGame);
            }
            return;
         }
         this.newGame();
      }
      
      private function __fbfbfbfb(param1:Event) : void
      {
         if(this.gc.curStage == 2 && (this.gc.curLevel == 2 || this.gc.curLevel == 3) || this.gc.curStage == 11 && this.gc.curLevel == 1)
         {
            this.destroyGame();
            this.gc.curStage = 7;
            this.gc.curLevel = 1;
            this.gc.eventManger.dispatchEvent(new Event("ReStart"));
         }
         else if(this.gc.curStage == 1 && this.gc.curLevel == 2)
         {
            this.destroyGame();
            this.gc.curStage = 5;
            this.gc.curLevel = 1;
            this.gc.eventManger.dispatchEvent(new Event("ReStart"));
         }
         else if(this.gc.curStage == 3 && this.gc.curLevel == 1)
         {
            this.destroyGame();
            this.gc.curStage = 8;
            this.gc.curLevel = 1;
            this.gc.eventManger.dispatchEvent(new Event("ReStart"));
         }
         else
         {
            this.destroyGame();
            this.gc.eventManger.dispatchEvent(new Event("ReStart"));
         }
      }
      
      private function __levelClear(param1:Event) : void
      {
         trace("--levelClear--");
         SoundManager.play("begin");
         if(this.gc.curStage == this.gc.curBigStage)
         {
            if(this.gc.curBigStage <= 3)
            {
               if(this.gc.curLevel == this.gc.curBigLevel)
               {
                  if(this.gc.curLevel == 3)
                  {
                     ++this.gc.curBigStage;
                     this.gc.curBigLevel = 1;
                  }
                  else if(this.gc.curLevel < 3)
                  {
                     ++this.gc.curBigLevel;
                  }
               }
            }
            else if(this.gc.curBigStage == 4)
            {
               this.gc.curBigLevel = 1;
            }
         }
         SoundManager.play("Game_Victory");
         this.destroyGame();
         if(this.gc.isHideDebug)
         {
            this.doSaveGame();
         }
      }
      
      private function doSaveGame() : void
      {
         if(this.gc.saveId < 0)
         {
            this.gc.saveId = 0;
         }
         this.gc.memory.setStorage(this.gc.saveId);
      }
      
      public function createMonster(param1:int, param2:Number, param3:Number, param4:int = -1) : BaseMonster
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         if(param1 == 79)
         {
            param1 += Math.round(Math.random());
         }
         var _loc5_:BaseMonster;
         (_loc5_ = AUtils.getNewObj("export.monster.Monster" + param1) as BaseMonster).x = param2;
         _loc5_.y = param3;
         this.gc.pWorld.monsterArray.push(_loc5_);
         if(param1 != 60 && param1 != 52 && param1 != 53 && param1 != 54 && param1 != 55)
         {
            if(this.gc.hero1 && this.gc.gameSence.contains(this.gc.hero1))
            {
               _loc6_ = this.gc.gameSence.getChildIndex(this.gc.hero1);
            }
            else
            {
               _loc6_ = 99999;
            }
            if(this.gc.hero2 && this.gc.gameSence.contains(this.gc.hero2))
            {
               _loc7_ = this.gc.gameSence.getChildIndex(this.gc.hero2);
            }
            else
            {
               _loc7_ = 99999;
            }
            if((_loc8_ = Math.min(_loc6_,_loc7_)) != 99999)
            {
               this.gc.gameSence.addChildAt(_loc5_,_loc8_);
            }
            else
            {
               this.gc.gameSence.addChild(_loc5_);
            }
         }
         else
         {
            this.gc.gameSence.addChildAt(_loc5_,this.gc.gameSence.getChildIndex(this.gc.gameSence.bgContainer) + 1);
         }
         return _loc5_;
      }
      
      public function stopGame(param1:int = 0) : void
      {
         var b:BaseHero = null;
         var m:int = 0;
         var mba1:BaseBullet = null;
         var bm:BaseMonster = null;
         var n:int = 0;
         var mba2:BaseBullet = null;
         var time:int = param1;
         this.root.removeEventListener(Event.ENTER_FRAME,this.__enterFrame);
         var i:int = 0;
         while(i < this.gc.getPlayerArray().length)
         {
            b = this.gc.getPlayerArray()[i] as BaseHero;
            AUtils.stopAllChildren(b);
            m = 0;
            while(m < b.magicBulletArray.length)
            {
               mba1 = b.magicBulletArray[m] as BaseBullet;
               AUtils.stopAllChildren(mba1);
               m++;
            }
            if(b.getCurMagicWeapon())
            {
               AUtils.stopAllChildren(b.getCurMagicWeapon());
            }
            i++;
         }
         var j:int = 0;
         while(j < this.gc.pWorld.monsterArray.length)
         {
            bm = this.gc.pWorld.monsterArray[j] as BaseMonster;
            AUtils.stopAllChildren(bm);
            n = 0;
            while(n < bm.magicBulletArray.length)
            {
               mba2 = bm.magicBulletArray[n] as BaseBullet;
               AUtils.stopAllChildren(mba2);
               n++;
            }
            j++;
         }
         if(time != 0)
         {
            setTimeout(function():*
            {
               continueGame();
            },time);
         }
         TweenMax.pauseAll(true,true);
         this.gc.isStopGame = true;
      }
      
      public function continueGame() : void
      {
         var _loc3_:BaseHero = null;
         var _loc4_:int = 0;
         var _loc5_:BaseBullet = null;
         var _loc6_:BaseMonster = null;
         var _loc7_:int = 0;
         var _loc8_:BaseBullet = null;
         if(!this.root.hasEventListener(Event.ENTER_FRAME))
         {
            this.root.addEventListener(Event.ENTER_FRAME,this.__enterFrame);
         }
         var _loc1_:int = 0;
         while(_loc1_ < this.gc.getPlayerArray().length)
         {
            _loc3_ = this.gc.getPlayerArray()[_loc1_] as BaseHero;
            AUtils.startAllChildren(_loc3_);
            _loc4_ = 0;
            while(_loc4_ < _loc3_.magicBulletArray.length)
            {
               _loc5_ = _loc3_.magicBulletArray[_loc4_] as BaseBullet;
               AUtils.startAllChildren(_loc5_);
               _loc4_++;
            }
            if(_loc3_.getCurMagicWeapon())
            {
               AUtils.startAllChildren(_loc3_.getCurMagicWeapon());
            }
            _loc1_++;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.gc.pWorld.monsterArray.length)
         {
            _loc6_ = this.gc.pWorld.monsterArray[_loc2_] as BaseMonster;
            AUtils.startAllChildren(_loc6_);
            _loc7_ = 0;
            while(_loc7_ < _loc6_.magicBulletArray.length)
            {
               _loc8_ = _loc6_.magicBulletArray[_loc7_] as BaseBullet;
               AUtils.startAllChildren(_loc8_);
               _loc7_++;
            }
            _loc2_++;
         }
         TweenMax.resumeAll();
         this.gc.isStopGame = false;
      }
      
      public function destroyGame() : void
      {
         var _loc1_:int = 0;
         this.root.removeEventListener(Event.ENTER_FRAME,this.__enterFrame);
         this.gc.eventManger.removeEventListener("LevelClear",this.__levelClear);
         this.gc.eventManger.removeEventListener("fbfbfbfb",this.__fbfbfbfb);
         this.gc.destroyGame();
         this.gc.gameSence.destroy();
         this.gc.gameInfo.destroy();
         this.gc.pWorld.destroy();
         this.gc.bg1.destroy();
         this.gc.keyboardControl.destroy();
         this.gc.vControllor.destroy();
         if(this.gc.hero1)
         {
            _loc1_ = this.gc.pWorld.heroArray.indexOf(this.gc.hero1);
            if(_loc1_ != -1)
            {
               this.gc.hero1.destroy();
            }
         }
         if(this.gc.hero2)
         {
            _loc1_ = this.gc.pWorld.heroArray.indexOf(this.gc.hero2);
            if(_loc1_ != -1)
            {
               this.gc.hero2.destroy();
            }
         }
         _this = null;
         this.root = null;
         TweenMax.killAll(false);
      }
      
      public function destroyMode() : void
      {
         this.destroyGame();
         this.gc.initData();
      }
      
      public function newGame() : void
      {
         this.gc.pauseTime = 0;
         this.gc.startTime = getTimer();
         this.createFloorBg();
         if(this.gc.gameMode == 1)
         {
            this.gc.maxMonsterPerScreen = 6;
         }
         else if(this.gc.gameMode == 2)
         {
            this.gc.maxMonsterPerScreen = 8;
         }
         if(this.gc.gameSence)
         {
            this.gc.gameSence = null;
         }
         this.gc.gameSence = AUtils.getNewObj("export.gameSence.sl" + this.gc.curStage + this.gc.curLevel) as BaseGameSence;
         AUtils.checkLoadOK(this.gc.gameSence,this.nextDoAfterLoad);
      }
      
      private function createFloorBg() : void
      {
         this.gc.bg1 = new FloorBg();
         var _loc1_:BitmapData = AUtils.getNewObj("floorBg" + this.gc.curStage);
         var _loc2_:Bitmap = new Bitmap(_loc1_);
         _loc2_.name = "floorBitmap";
         this.gc.bg1.addChild(_loc2_);
         this.root.addChild(this.gc.bg1);
      }
      
      private function nextDoAfterLoad() : void
      {
         this.root.addChild(this.gc.gameSence);
         this.gc.pWorld.pWorldStart();
         if(!this.gc.keyboardControl)
         {
            this.gc.keyboardControl = new KeyBoardControl(this.gc.stage);
         }
         if(this.gc.hero1)
         {
            this.gc.pWorld.heroArray.push(this.gc.hero1);
            this.gc.keyboardControl.setRole1(this.gc.hero1);
            this.gc.vControllor.setRole1(this.gc.hero1);
            this.gc.hero1.x = 200;
            this.gc.hero1.y = 200;
            this.gc.hero1.start();
            this.gc.gameSence.addChild(this.gc.hero1);
         }
         if(this.gc.hero2)
         {
            this.gc.pWorld.heroArray.push(this.gc.hero2);
            this.gc.keyboardControl.setRole2(this.gc.hero2);
            this.gc.vControllor.setRole2(this.gc.hero2);
            if(this.gc.gameMode != Config.MODE3)
            {
               this.gc.hero2.x = 300;
            }
            else
            {
               this.gc.hero2.x = 750;
            }
            this.gc.hero2.y = 200;
            this.gc.hero2.start();
            this.gc.gameSence.addChild(this.gc.hero2);
         }
         if(this.gc.gameInfo)
         {
            this.gc.gameInfo = null;
         }
         this.gc.gameInfo = new GameInfo();
         this.root.addChild(this.gc.gameInfo);
         if(!this.root.hasEventListener(Event.ENTER_FRAME))
         {
            this.root.addEventListener(Event.ENTER_FRAME,this.__enterFrame);
         }
         if(this.gc.curStage > 7)
         {
            SoundManager.play("stage4");
         }
         else
         {
            SoundManager.play("stage" + this.gc.curStage);
         }
      }
      
      private function __enterFrame(param1:Event) : void
      {
         this.gc.pWorld.step();
         this.updateOther();
         this.setFource();
      }
      
      public function updateOther() : void
      {
         var _loc1_:uint = this.gc.otherList.length;
         while(_loc1_-- > 0)
         {
            this.gc.otherList[_loc1_].step();
         }
      }
      
      private function setFource() : void
      {
         if(this.root)
         {
            if(this.root.stage.focus != this.root)
            {
               this.root.stage.focus = this.root.stage;
            }
         }
      }
      
      public function gameOver() : void
      {
         trace("---gameOver---");
         var _loc1_:uint = this.gc.getPlayerArray().length;
         if(_loc1_ == 1)
         {
            if(this.gc.hero1.isDead())
            {
               this.destroyGame();
               this.gc.eventManger.dispatchEvent(new CommonEvent("GameOver"));
            }
         }
         else if(this.gc.hero1.isDead() && this.gc.hero2.isDead())
         {
            this.destroyGame();
            this.gc.eventManger.dispatchEvent(new CommonEvent("GameOver"));
         }
      }
   }
}
