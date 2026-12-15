package export.hero
{
   import base.*;
   import com.greensock.*;
   import config.*;
   import event.*;
   import export.*;
   import export.bullet.*;
   import export.monster.*;
   import flash.display.DisplayObject;
   import flash.events.*;
   import flash.geom.*;
   import flash.utils.*;
   import manager.*;
   import my.*;
   
   public class Role3 extends BaseHero
   {
       
      
      public function Role3()
      {
         super();
         roleName = "八戒";
         userType = "八戒";
         this.horizenSpeed = 6;
         this.attackBackInfoDict["hit1"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[0.5,-3],
            "attackInterval":4,
            "attackKind":"physics"
         };
         this.attackBackInfoDict["hit2"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[0.5,-3],
            "attackInterval":4,
            "attackKind":"physics"
         };
         this.attackBackInfoDict["hit3"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[0.5,-3],
            "attackInterval":4,
            "attackKind":"physics"
         };
         this.attackBackInfoDict["hit4"] = {
            "hitMaxCount":100,
            "attackBackSpeed":[8,-3],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["hit5"] = {
            "hitMaxCount":100,
            "attackBackSpeed":[15,-2],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["hit6"] = {
            "hitMaxCount":99,
            "attackBackSpeed":[0,-2],
            "attackInterval":5,
            "attackKind":"physics"
         };
         this.attackBackInfoDict["hit7-1"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[0,-2],
            "attackInterval":4,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["hit7-2"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[0,-2],
            "attackInterval":4,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["hit8"] = {
            "hitMaxCount":100,
            "attackBackSpeed":[2,-22],
            "attackInterval":2,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["fabao-sword"] = {
            "hitMaxCount":99,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["fabao-cucurbit"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["fabao-pearl"] = {
            "hitMaxCount":99,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["fabao-wudu-hit1"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["fabao-wudu-hit2-1"] = {
            "hitMaxCount":99,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["fabao-wudu-hit2-2"] = {
            "hitMaxCount":99,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["fabao-wudu-hit2-3"] = {
            "hitMaxCount":99,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"physics"
         };
         this.attackBackInfoDict["fabao-wudu-hit2-4"] = {
            "hitMaxCount":99,
            "attackBackSpeed":[2,-2],
            "attackInterval":999,
            "attackKind":"physics"
         };
         this.protectedEquipObject.curClothId = 8;
      }
      
      override public function step() : void
      {
         super.step();
      }
      
      override protected function checkAttackBack(param1:BaseObject, param2:String) : void
      {
         var _loc3_:int = 0;
         if(this.curAction == "hit7-1" || this.curAction == "hit7-2")
         {
            _loc3_ = param1.getRealPower(param2);
            gc.eventManger.dispatchEvent(new CommonEvent("MonsterIsBeat",[_loc3_,this]));
            param1.getHurtByPig8(_loc3_);
         }
         else
         {
            super.checkAttackBack(param1,param2);
         }
      }
      
      override public function beAttackDoing() : void
      {
         if(!(this.curAction == "hit7-1" || this.curAction == "hit7-2"))
         {
            if(!this.isBeAttacking())
            {
               this.curAction = "hurt";
               this.doubleCount = 0;
            }
            else if(this.body)
            {
               this.body.gotoAndPlay(1);
            }
            this.curAddEffect.updateFather();
         }
         this.resetGraity();
         this.addBeAttackEffect(null);
      }
      
      override protected function myKeyDown(param1:String) : *
      {
         var keyStr:String = param1;
         super.myKeyDown(keyStr);
         if(cannextaction)
         {
            switch(keyStr)
            {
               case "0010":
                  if(this.isAttacking() || this.isBeAttacking())
                  {
                     return;
                  }
                  this.jump();
                  cannextaction = false;
                  break;
               case "0100":
               case "1100":
                  if(this.isBeAttacking())
                  {
                     return;
                  }
                  this.normalHit();
                  cannextaction = false;
                  break;
               case "1010":
                  if(this.isAttacking() || this.isBeAttacking())
                  {
                     return;
                  }
                  this.getFallDown();
                  cannextaction = false;
                  break;
               case "0110":
                  if(this.isAttacking() || this.isBeAttacking())
                  {
                     return;
                  }
                  cannextaction = false;
                  break;
               case "0101":
                  if(this.getPlayer().isstudyskill[3] != 1)
                  {
                     return;
                  }
                  if(this.isAttacking() || this.isBeAttacking())
                  {
                     return;
                  }
                  if(this.roleProperies.getMMP() >= 20)
                  {
                     SoundManager.play("Role3_hit8");
                     this.lastHit = "hit8";
                     this.curAction = "hit8";
                     this.hitNum = 0;
                     this.timers = 40;
                     this.newAttackId();
                     this.roleProperies.setMMP(this.roleProperies.getMMP() - 20);
                     break;
                  }
                  this.normalHit();
                  cannextaction = false;
                  break;
               case "0001":
                  gc.pWorld.getBaseLevelListener().keyBoardDownForW(this);
                  if(!gc.isLevelClear && this.checkTransferDoor())
                  {
                     gc.isLevelClear = true;
                     gc.keyboardControl.destroy();
                     TweenMax.to(gc.gameInfo,1,{"alpha":0});
                     TweenMax.to(gc.gameSence,1,{
                        "alpha":0,
                        "onComplete":function():*
                        {
                           gc.eventManger.dispatchEvent(new Event("LevelVictor"));
                           gc.eventManger.dispatchEvent(new Event("LevelClear"));
                        }
                     });
                     break;
                  }
            }
         }
      }
      
      override protected function showSkillL() : void
      {
         if(this.getPlayer().isstudyskill[4] != 1)
         {
            return;
         }
         if(!this.isAttackingButCanAttack() && (this.isAttacking() || this.isBeAttacking()))
         {
            return;
         }
         if(this.curAction == "hit7-1")
         {
            if(this.roleProperies.getMMP() >= 30)
            {
               SoundManager.play("Role3_hit7-2");
               this.lastHit = "hit7-2";
               this.curAction = "hit7-2";
               this.hitNum = 0;
               this.timers = 30;
               this.newAttackId();
               this.roleProperies.setMMP(this.roleProperies.getMMP() - 30);
            }
         }
         else if(this.roleProperies.getMMP() >= 30)
         {
            SoundManager.play("Role3_hit7-1");
            this.lastHit = "hit7-1";
            this.curAction = "hit7-1";
            this.hitNum = 0;
            this.timers = 200;
            this.newAttackId();
            this.roleProperies.setMMP(this.roleProperies.getMMP() - 30);
         }
      }
      
      public function createStab() : void
      {
         var _loc2_:BaseMonster = null;
         var _loc3_:StabBullet = null;
         var _loc6_:Point = null;
         var _loc8_:BaseMonster = null;
         var _loc9_:Number = NaN;
         var _loc1_:int = 10;
         if(this.isGXP)
         {
            _loc1_ = 20;
         }
         var _loc4_:int = 0;
         while(_loc4_ < gc.pWorld.monsterArray.length)
         {
            if(!((_loc8_ = gc.pWorld.monsterArray[_loc4_] as BaseMonster) is Monster47 && _loc8_.isYourFather() || _loc8_ is Monster52))
            {
               _loc2_ = _loc8_;
            }
            _loc4_++;
         }
         var _loc5_:Point = !!_loc2_ ? new Point(_loc2_.x,_loc2_.y) : null;
         var _loc7_:int = 0;
         while(_loc7_ < _loc1_)
         {
            _loc9_ = 360 / _loc1_ * _loc7_;
            _loc6_ = new Point(this.x + Math.sin(_loc9_ * Math.PI / 180) * 100,this.y - Math.cos(_loc9_ * Math.PI / 180) * 100);
            _loc3_ = new StabBullet("Role3Bullet_hit7",_loc5_,1,_loc6_);
            _loc3_.setRole(this);
            this.lastHit = "hit7-2";
            _loc3_.setAction("hit7-2");
            _loc3_.rotation = _loc9_;
            _loc3_.x = _loc6_.x;
            _loc3_.y = _loc6_.y;
            gc.gameSence.addChild(_loc3_);
            this.magicBulletArray.push(_loc3_);
            _loc7_++;
         }
      }
      
      override protected function showSkillU() : void
      {
         if(this.isInSky())
         {
            return;
         }
         if(this.getPlayer().isstudyskill[0] != 1)
         {
            return;
         }
         if(this.isAttacking() || this.isBeAttacking())
         {
            return;
         }
         if(this.roleProperies.getMMP() >= 15)
         {
            SoundManager.play("Role3_hit4");
            this.lastHit = "hit4";
            this.curAction = "hit4";
            this.hitNum = 0;
            this.timers = 15;
            this.newAttackId();
            this.roleProperies.setMMP(this.roleProperies.getMMP() - 15);
         }
      }
      
      public function doHit8() : void
      {
         var _loc2_:BaseMonster = null;
         var _loc1_:int = 0;
         while(_loc1_ < gc.pWorld.monsterArray.length)
         {
            _loc2_ = gc.pWorld.monsterArray[_loc1_] as BaseMonster;
            if(!(_loc2_ is Monster70 || _loc2_ is Monster78 || _loc2_ is Monster72 && _loc2_.isAttacking() || _loc2_ is Monster60 || _loc2_ is Monster71 || _loc2_ is Monster53 || _loc2_ is Monster54 || _loc2_ is Monster55 || _loc2_ is Monster52 || _loc2_ is Monster57 || _loc2_ is Monster47 && gc.protectedPerproty.getProperty(_loc2_,"isYourFather")))
            {
               if(!gc.protectedPerproty.getProperty(_loc2_,"isYourFather"))
               {
                  TweenMax.to(_loc2_,1,{
                     "x":this.x,
                     "y":this.y - 100
                  });
               }
            }
            _loc1_++;
         }
      }
      
      override protected function showSkillI() : void
      {
         if(this.getPlayer().isstudyskill[1] != 1)
         {
            return;
         }
         if(this.isAttacking() || this.isBeAttacking())
         {
            return;
         }
         if(this.roleProperies.getMMP() >= 10)
         {
            SoundManager.play("Role3_hit6");
            this.lastHit = "hit6";
            this.curAction = "hit6";
            this.newAttackId();
            this.hitNum = 0;
            this.timers = 14;
            this.roleProperies.setMMP(this.roleProperies.getMMP() - 10);
         }
      }
      
      override protected function showSkillO() : void
      {
         if(this.getPlayer().isstudyskill[2] != 1)
         {
            return;
         }
         if(this.isAttacking() || this.isBeAttacking())
         {
            return;
         }
         if(this.roleProperies.getMMP() >= 35)
         {
            SoundManager.play("Role3_hit5");
            this.lastHit = "hit5";
            this.curAction = "hit5";
            this.hitNum = 0;
            this.timers = 30;
            this.roleProperies.setMMP(this.roleProperies.getMMP() - 35);
         }
      }
      
      override protected function showSkillKongGe() : void
      {
         var _loc1_:RoleInfo = gc.gameInfo.getRoleInfoByPlayer(this.player) as RoleInfo;
         if(_loc1_.isGXPReady() && !this.isGXP)
         {
            this.turnToGXP();
         }
      }
      
      override protected function canMissAttack(param1:DisplayObject, param2:Object) : Boolean
      {
         if(param2)
         {
            if(this.isDefending())
            {
               if(param2.attackKind == "physics")
               {
                  if(this.transform.matrix.a * param1.transform.matrix.a < 0)
                  {
                     return true;
                  }
               }
            }
         }
         return false;
      }
      
      override public function normalHit() : *
      {
         this.curtime = getTimer();
         if(this.timers <= 0)
         {
            if(!this.isInSky())
            {
               if(!this.isRunning() && (!this.isAttacking() || this.isNormalHit()))
               {
                  this.timers = 13;
                  if(this.curtime - this.lasttime > 1500)
                  {
                     this.hitNum = 1;
                  }
                  else if(++this.hitNum > 3)
                  {
                     this.hitNum = 1;
                  }
                  SoundManager.play("Role3_hit" + this.hitNum);
                  this.curAction = "hit" + this.hitNum;
                  this.lastHit = "hit" + this.hitNum;
                  this.newAttackId();
               }
               else if(this.isRunning() && !this.isAttacking())
               {
                  this.doubleCount = 0;
                  this.normalHit();
               }
            }
            else
            {
               this.timers = 15;
               this.lastHit = "hit3";
               this.curAction = "hit3";
               this.hitNum = 0;
               SoundManager.play("Role3_hit3");
               this.newAttackId();
            }
         }
         this.lasttime = this.curtime;
      }
      
      private function isDefending() : Boolean
      {
         return this.curAction == "hit6";
      }
      
      override public function isNormalHit() : Boolean
      {
         return this.curAction == "hit1" || this.curAction == "hit2" || this.curAction == "hit3" || this.curAction == "hit4" || this.curAction == "hit5";
      }
      
      private function runAttack() : void
      {
         if(!this.isInSky())
         {
            if(this.roleProperies.getMMP() >= 20)
            {
               SoundManager.play("Role3_hit6");
               this.hitNum = 1;
               this.doubleCount = 0;
               this.lastHit = "hit6";
               this.curAction = "hit6";
               this.newAttackId();
               this.roleProperies.setMMP(this.roleProperies.getMMP() - 20);
            }
            else
            {
               this.doubleCount = 0;
               this.normalHit();
            }
         }
      }
      
      override public function __keyBoardDown(param1:KeyboardEvent) : void
      {
         super.__keyBoardDown(param1);
      }
      
      override public function __keyBoardUp(param1:KeyboardEvent) : void
      {
         super.__keyBoardUp(param1);
      }
      
      override public function upGrade(param1:int = 1) : *
      {
         if(!this.isfirstinit)
         {
            this.roleProperies.destory();
            this.roleProperies.setWho(this);
         }
         this.isfirstinit = false;
         if(gc.gameMode == Config.MODE3)
         {
            this.roleProperies.setSHHP((100 + 70 * (this.roleProperies.getLevel() - 1)) * 500);
         }
         else
         {
            this.roleProperies.setSHHP(100 + 70 * (this.roleProperies.getLevel() - 1));
         }
         this.roleProperies.setHHP(this.roleProperies.getSHHP());
         this.roleProperies.setSMMP(35 + 15 * (this.roleProperies.getLevel() - 1));
         this.roleProperies.setMMP(this.roleProperies.getSMMP());
         this.roleProperies.baselowerpower = 10 + Math.random();
         this.roleProperies.baseuppower = 20 + Math.random();
         this.roleProperies.baseadd = 5 + Math.random() / 1000;
         this.roleProperies.setPower(10 + Math.round(Math.random() * 10) + 6 * (this.roleProperies.getLevel() - 1));
         this.roleProperies.setDefense(4 + (this.roleProperies.getLevel() - 1));
         if(this.roleProperies.getLevel() <= 19)
         {
            this.roleProperies.setexp(this.levelexp[this.roleProperies.getLevel() - 1]);
         }
         else
         {
            this.roleProperies.setexp(5000 + (this.roleProperies.getLevel() - 19) * 5000);
         }
         this.roleProperies.initAll();
      }
      
      override public function getRealPower(param1:String, param2:Boolean = true) : int
      {
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc3_:Number = 1;
         if(this.isGXP)
         {
            _loc3_ = 1.5;
         }
         var _loc4_:int = 1;
         if(param2 && Math.random() <= this.roleProperies.properiesObj.crit)
         {
            _loc4_ = 2;
         }
         var _loc5_:MyEquipObj;
         if(_loc5_ = this.getPlayer().getCurEquipByType("zbfb"))
         {
            _loc6_ = _loc5_.changeObj.elevel;
            _loc7_ = _loc5_.getWX();
         }
         switch(param1)
         {
            case "hit1":
            case "hit2":
            case "hit3":
               return gc.shenmoScalePower(this.roleProperies.getPower() * _loc3_ * _loc4_);
            case "hit4":
               return gc.shenmoScalePower(0.7 * this.roleProperies.getPower() * _loc3_ * _loc4_);
            case "hit5":
               return gc.shenmoScalePower(this.roleProperies.getPower() * _loc3_ * _loc4_);
            case "hit6":
               return gc.shenmoScalePower(2 * this.roleProperies.getPower() * _loc3_ * _loc4_);
            case "hit7-1":
               return gc.shenmoScalePower(0.5 * this.roleProperies.getPower() * _loc3_ * _loc4_);
            case "hit7-2":
               return gc.shenmoScalePower(0.5 * this.roleProperies.getPower() * _loc3_ * _loc4_ + this.roleProperies.getHHP() * 0.03);
            case "hit8":
               return gc.shenmoScalePower(0);
            case "fabao-cucurbit":
               if(_loc7_.indexOf("木") != -1)
               {
                  return gc.shenmoScalePower((300 + _loc6_ * 50 + (Math.random() - 0.5) * 20) * (1.5 + Math.random() * 0.5));
               }
               return gc.shenmoScalePower(300 + _loc6_ * 50 + (Math.random() - 0.5) * 20);
               break;
            case "fabao-sword":
               if(_loc7_.indexOf("木") != -1)
               {
                  return gc.shenmoScalePower((400 + _loc6_ * 60 + (Math.random() - 0.5) * 20) * (1.5 + Math.random() * 0.5));
               }
               return gc.shenmoScalePower(400 + _loc6_ * 60 + (Math.random() - 0.5) * 20);
               break;
            case "fabao-pearl":
               if(_loc7_.indexOf("木") != -1)
               {
                  return gc.shenmoScalePower(0.05 * _loc6_ * this.roleProperies.getPower() * (1.5 + Math.random() * 0.5));
               }
               return gc.shenmoScalePower(0.05 * _loc6_ * this.roleProperies.getPower() * (1 + (Math.random() - 0.5) * 0.2));
               break;
            case "fabao-umbrella":
               return gc.shenmoScalePower(10);
            case "fabao-wudu-hit1":
               return gc.shenmoScalePower(this.roleProperies.getPower());
            case "fabao-wudu-hit2-1":
               if(_loc7_.indexOf("木") != -1)
               {
                  return gc.shenmoScalePower(0.25 * _loc6_ * this.roleProperies.getPower() * (1.2 + Math.random() * 0.3));
               }
               return gc.shenmoScalePower(0.25 * _loc6_ * this.roleProperies.getPower());
               break;
            case "fabao-wudu-hit2-2":
               if(_loc7_.indexOf("木") != -1)
               {
                  return gc.shenmoScalePower(0.3 * _loc6_ * this.roleProperies.getPower() * (1.2 + Math.random() * 0.3));
               }
               return gc.shenmoScalePower(0.3 * _loc6_ * this.roleProperies.getPower());
               break;
            case "fabao-wudu-hit2-3":
               if(_loc7_.indexOf("木") != -1)
               {
                  return gc.shenmoScalePower(0.3 * _loc6_ * this.roleProperies.getPower() * (1.2 + Math.random() * 0.3));
               }
               return gc.shenmoScalePower(0.3 * _loc6_ * this.roleProperies.getPower());
               break;
            case "fabao-wudu-hit2-4":
               if(_loc7_.indexOf("木") != -1)
               {
                  return gc.shenmoScalePower(0.6 * _loc6_ * this.roleProperies.getPower() * (1.2 + Math.random() * 0.3));
               }
               return gc.shenmoScalePower(0.6 * _loc6_ * this.roleProperies.getPower());
               break;
            default:
               return gc.shenmoScalePower(0);
         }
      }
      
      override protected function toBlood(param1:uint) : int
      {
         var _loc2_:uint = 1;
         if(param1 > this.roleProperies.getDefense())
         {
            _loc2_ = Math.round(param1 - this.roleProperies.getDefense());
            if(this.isGXP)
            {
               _loc2_ /= 2;
            }
         }
         else
         {
            _loc2_ = 1;
         }
         this.setBlood(_loc2_);
         return _loc2_;
      }
      
      override protected function setBlood(param1:int) : void
      {
         if(this.isGXP)
         {
            param1 /= 2;
         }
         this.roleProperies.setHHP(this.roleProperies.getHHP() - param1);
      }
      
      override public function addHeroHurtMc(param1:int) : void
      {
         if(this.isGXP)
         {
            param1 /= 2;
         }
         var _loc2_:ANumber = new ANumber();
         gc.gameSence.addChild(_loc2_);
         _loc2_.aNumImage("pnum",param1,this.x - 20,this.y - 60,20);
      }
      
      private function isAttackingButCanAttack() : Boolean
      {
         return (this.curAction == "hit1" || this.curAction == "hit2" || this.curAction == "hit3" || this.curAction == "hit4") && this.body.currentFrame / this.body.totalFrames >= 0.7 || this.curAction == "hit7-1" && this.body.currentFrame > 40;
      }
      
      override protected function isCannotMoveWhenAttackOnFloor() : Boolean
      {
         return this.curAction == "hit1" || this.curAction == "hit2" || this.curAction == "hit3" && gc.protectedPerproty.getProperty(this,"jumpCount") == 0 || this.curAction == "hit4" || this.curAction == "hit7-1" || this.curAction == "hit7-2";
      }
      
      override public function isAttacking() : Boolean
      {
         return this.curAction == "hit1" || this.curAction == "hit2" || this.curAction == "hit3" || this.curAction == "hit4" || this.curAction == "hit5" || this.curAction == "hit6" || this.curAction == "hit7-1" || this.curAction == "hit7-2" || this.curAction == "hit8";
      }
      
      override public function isCanMoveWhenAttack() : Boolean
      {
         return this.curAction == "hit5";
      }
   }
}
