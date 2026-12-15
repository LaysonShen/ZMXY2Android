package export.hero
{
   import base.*;
   import com.greensock.*;
   import config.*;
   import event.CommonEvent;
   import export.*;
   import export.bullet.*;
   import flash.display.*;
   import flash.events.*;
   import flash.geom.*;
   import flash.utils.*;
   import manager.*;
   import my.*;
   
   public class Role2 extends BaseHero
   {
       
      
      public var hit2Count:int = 0;
      
      public var hit2NeedCount:int = 30;
      
      public var shadow:Role2Shadow;
      
      public function Role2()
      {
         super();
         roleName = "唐僧";
         userType = "唐僧";
         this.horizenSpeed = 6;
         this.attackBackInfoDict["hit1"] = {
            "hitMaxCount":1,
            "attackBackSpeed":[4,-7],
            "attackInterval":4,
            "attackRange":60,
            "attackKind":"physics"
         };
         this.attackBackInfoDict["hit2"] = {
            "hitMaxCount":200,
            "attackBackSpeed":[20,-5],
            "attackInterval":4,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["hit3"] = {
            "hitMaxCount":200,
            "attackBackSpeed":[6,-7],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["hit4"] = {
            "hitMaxCount":200,
            "attackBackSpeed":[25,-5],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.attackBackInfoDict["hit4-1"] = {
            "hitMaxCount":200,
            "attackBackSpeed":[25,-5],
            "attackInterval":999,
            "attackKind":"magic"
         };
         this.exceedPowerSprite = new ExceedPower(this.width,9,this.hit2NeedCount);
         this.exceedPowerSprite.x = this.x - this.width / 2;
         this.exceedPowerSprite.y = this.y - this.height / 2 - 30;
         this.addChild(this.exceedPowerSprite);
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
      }
      
      public function doHit1() : void
      {
         var _loc1_:EnemyMoveBullet = new EnemyMoveBullet("Role2Bullet1");
         _loc1_.x = this.x;
         _loc1_.y = this.y;
         _loc1_.setRole(this);
         _loc1_.setSpeed(8);
         _loc1_.setDistance(300);
         _loc1_.setScale(0.6,1);
         _loc1_.setAction("hit1");
         gc.gameSence.addChild(_loc1_);
         this.magicBulletArray.push(_loc1_);
      }
      
      public function doHit2() : void
      {
         var _loc1_:EnemyMoveBullet = new EnemyMoveBullet("Role2Bullet2");
         _loc1_.x = this.x;
         _loc1_.y = this.y;
         _loc1_.setRole(this);
         _loc1_.setSpeed(15);
         _loc1_.setDistance(600);
         _loc1_.setScale(0.8,1);
         _loc1_.setAction("hit2");
         gc.gameSence.addChild(_loc1_);
         this.magicBulletArray.push(_loc1_);
      }
      
      override public function start() : void
      {
         super.start();
         if(!gc.eventManger.hasEventListener("cureRole"))
         {
            gc.eventManger.addEventListener("cureRole",this.__cureRole);
         }
         else
         {
            gc.eventManger.removeEventListener("cureRole",this.__cureRole);
            gc.eventManger.addEventListener("cureRole",this.__cureRole);
         }
      }
      
      override public function step() : void
      {
         super.step();
         if(this.curAction == "hit2")
         {
            if(this.body.currentFrame == 1)
            {
               ++this.hit2Count;
            }
         }
         else
         {
            this.hit2Count = 0;
         }
         if(this.hit2Count > this.hit2NeedCount)
         {
            this.hit2Count = this.hit2NeedCount;
         }
         this.exceedPowerSprite.step(this.hit2Count,this.transform.matrix.a);
         if(this.body)
         {
            this.setEquips(this.body);
         }
      }
      
      public function setEquips(param1:MovieClip) : void
      {
         var _loc3_:int = 0;
         var _loc4_:* = undefined;
         var _loc2_:MovieClip = param1;
         if(_loc2_)
         {
            _loc3_ = 0;
            while(_loc3_ < _loc2_.numChildren)
            {
               if((_loc4_ = _loc2_.getChildAt(_loc3_)) is MovieClip)
               {
                  if(_loc4_.name == "bodyEquip")
                  {
                     if(this.protectedEquipObject.curClothId > 3)
                     {
                        _loc4_.visible = false;
                        _loc4_.stop();
                     }
                     else
                     {
                        if(_loc4_.currentFrame != this.protectedEquipObject.curClothId)
                        {
                           try
                           {
                              _loc4_.gotoAndStop(this.protectedEquipObject.curClothId);
                           }
                           catch(e:*)
                           {
                           }
                        }
                        _loc4_.visible = true;
                     }
                  }
                  else
                  {
                     this.setEquips(_loc4_);
                  }
               }
               _loc3_++;
            }
         }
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
                  if(this.isAttacking() || this.isBeAttacking())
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
                           gc.eventManger.dispatchEvent(new Event("LevelClear"));
                           gc.eventManger.dispatchEvent(new Event("LevelVictor"));
                        }
                     });
                     break;
                  }
            }
         }
      }
      
      public function judgexq() : Boolean
      {
         return this.getPlayer().isstudyskill[0] == 1;
      }
      
      public function __cureRole(param1:CommonEvent) : void
      {
         var _loc4_:int = 0;
         var _loc6_:BaseHero = null;
         var _loc2_:Point = param1.data[0] as Point;
         var _loc3_:Array = gc.getPlayerArray();
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_.length)
         {
            if((_loc6_ = BaseHero(_loc3_[_loc5_])) != this)
            {
               if(gc.gameMode != Config.MODE3)
               {
                  if(Math.abs(_loc6_.x - _loc2_.x) <= 200 && Math.abs(_loc6_.y - _loc2_.y) <= 200)
                  {
                     _loc4_ = this.getRealPower("hit5");
                     if(!_loc6_.isDead())
                     {
                        _loc6_.cureHp(_loc4_);
                     }
                  }
               }
            }
            else
            {
               _loc4_ = this.getRealPower("hit5");
               if(!this.isDead())
               {
                  this.cureHp(_loc4_);
               }
            }
            _loc5_++;
         }
      }
      
      override protected function showSkillL() : void
      {
         var _loc1_:SpecialEffectBullet = null;
         if(this.isInSky())
         {
            return;
         }
         if(this.getPlayer().isstudyskill[4] != 1)
         {
            return;
         }
         if(this.curAction == "hit4" && this.body && this.body.roundMc && this.body.contains(this.body.roundMc))
         {
            _loc1_ = new SpecialEffectBullet("hit4FallDown");
            _loc1_.setRole(this);
            this.lastHit = "hit4-1";
            _loc1_.setAction("hit4-1");
            if(this.transform.matrix.a == 1)
            {
               _loc1_.x = this.x + this.body.roundMc.x;
            }
            else
            {
               _loc1_.x = this.x - this.body.roundMc.x;
            }
            _loc1_.y = this.y + this.body.roundMc.y - 300;
            gc.gameSence.addChild(_loc1_);
            this.magicBulletArray.push(_loc1_);
            this.body.roundMc.stop();
            this.body.removeChild(this.body.roundMc);
            this.body.gotoAndPlay(43);
         }
         else
         {
            if(this.isAttacking() || this.isBeAttacking())
            {
               return;
            }
            if(this.roleProperies.getMMP() >= 100)
            {
               this.lastHit = "hit4";
               this.curAction = "hit4";
               this.newAttackId();
               this.roleProperies.setMMP(this.roleProperies.getMMP() - 100);
            }
         }
      }
      
      override protected function showSkillU() : void
      {
         if(this.getPlayer().isstudyskill[1] != 1)
         {
            return;
         }
         if(this.isAttacking() || this.isBeAttacking())
         {
            return;
         }
         if(this.roleProperies.getMMP() >= 40)
         {
            this.lastHit = "hit3";
            this.curAction = "hit3";
            if(this.shadow)
            {
               this.shadow.doHit3();
               this.shadow = null;
            }
            this.roleProperies.setMMP(this.roleProperies.getMMP() - 40);
         }
      }
      
      override public function destroy() : void
      {
         super.destroy();
         if(this.shadow)
         {
            this.shadow.destroy();
            this.shadow = null;
         }
         gc.eventManger.removeEventListener("cureRole",this.__cureRole);
      }
      
      override protected function showSkillI() : void
      {
         var _loc1_:Role2Shadow = null;
         if(this.getPlayer().isstudyskill[2] != 1)
         {
            return;
         }
         if(this.isAttacking() || this.isBeAttacking())
         {
            return;
         }
         if(this.shadow)
         {
            SoundManager.play("Role2_hit6");
            this.x = this.shadow.x;
            this.y = this.shadow.y;
            this.shadow.destroy();
            this.shadow = null;
         }
         else if(this.roleProperies.getMMP() >= 30)
         {
            SoundManager.play("Role2_hit6");
            _loc1_ = new Role2Shadow();
            if(this.transform.matrix.a == 1)
            {
               _loc1_.isLeft = true;
               AUtils.flipHorizontal(_loc1_,1);
            }
            else
            {
               _loc1_.isRight = true;
               AUtils.flipHorizontal(_loc1_,-1);
            }
            _loc1_.x = this.x;
            _loc1_.y = this.y;
            gc.gameSence.addChild(_loc1_);
            gc.otherList.push(_loc1_);
            this.shadow = _loc1_;
            _loc1_.setSource(this);
            this.roleProperies.setMMP(this.roleProperies.getMMP() - 30);
         }
      }
      
      override protected function showSkillO() : void
      {
         if(this.getPlayer().isstudyskill[3] != 1)
         {
            return;
         }
         if(this.isAttacking() || this.isBeAttacking())
         {
            return;
         }
         if(this.roleProperies.getMMP() >= 60)
         {
            this.doHit5Effect();
            SoundManager.play("Role2_hit5");
            this.lastHit = "hit5";
            this.curAction = "hit5";
            if(this.shadow)
            {
               SoundManager.play("Role2_hit5");
               this.shadow.doHit5();
               this.shadow = null;
            }
            this.roleProperies.setMMP(this.roleProperies.getMMP() - 60);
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
      
      public function doHit5Effect() : void
      {
         var _loc1_:MovieClip = AUtils.getNewObj("cureRoleMc");
         _loc1_.x = this.x;
         _loc1_.y = this.y - 60;
         if(this.isGXP)
         {
            _loc1_.scaleX = 1.6;
            _loc1_.scaleY = 1.6;
         }
         gc.gameSence.addChild(_loc1_);
      }
      
      public function SpecialAttack() : void
      {
         SoundManager.play("Role2_hit3");
         var _loc1_:SpecialEffectBullet = new SpecialEffectBullet("Role2Bullet3");
         _loc1_.x = this.x;
         _loc1_.y = this.y;
         _loc1_.setRole(this);
         if(this.isGXP)
         {
            _loc1_.setScale(1.8,1.8);
         }
         _loc1_.setAction(this.lastHit);
         gc.gameSence.addChild(_loc1_);
         this.magicBulletArray.push(_loc1_);
      }
      
      override public function normalHit() : *
      {
         this.curtime = getTimer();
         if(this.timers <= 0)
         {
            this.timers = 18;
            this.newAttackId();
            this.hitNum = 1;
            this.curAction = "hit1";
            this.lastHit = "hit1";
            SoundManager.play("Role2_hit1");
         }
         this.lasttime = this.curtime;
      }
      
      override public function __keyBoardDown(param1:KeyboardEvent) : void
      {
         super.__keyBoardDown(param1);
      }
      
      override public function __keyBoardUp(param1:KeyboardEvent) : void
      {
         super.__keyBoardUp(param1);
         if(param1.keyCode == gc.keyboardControl.getNormalAttackKeyCodeByPlayer(this.player))
         {
            if(this.curAction == "hit2")
            {
               this.body.play();
            }
         }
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
            this.roleProperies.setSHHP((50 + 20 * (this.roleProperies.getLevel() - 1)) * 500);
         }
         else
         {
            this.roleProperies.setSHHP(50 + 20 * (this.roleProperies.getLevel() - 1));
         }
         this.roleProperies.setHHP(this.roleProperies.getSHHP());
         this.roleProperies.setSMMP(100 + 40 * (this.roleProperies.getLevel() - 1));
         this.roleProperies.setMMP(this.roleProperies.getSMMP());
         this.roleProperies.baselowerpower = 12 + Math.random();
         this.roleProperies.baseuppower = 12 + Math.random();
         this.roleProperies.baseadd = 8 + Math.random() / 1000;
         this.roleProperies.setPower(12 + 8 * (this.roleProperies.getLevel() - 1));
         this.roleProperies.setDefense(this.roleProperies.getLevel() - 1);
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
         if(Math.random() <= this.roleProperies.properiesObj.crit)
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
               return gc.shenmoScalePower(this.roleProperies.getPower() * _loc3_ * _loc4_);
            case "hit2":
               return gc.shenmoScalePower(this.roleProperies.getPower() / 5 * _loc3_ * _loc4_);
            case "hit3":
               return gc.shenmoScalePower(this.roleProperies.getPower() * 0.8 * _loc3_ * _loc4_);
            case "hit4":
               return gc.shenmoScalePower(this.roleProperies.getPower() * 2 * _loc3_ * _loc4_);
            case "hit4-1":
               return gc.shenmoScalePower(8 * this.roleProperies.getPower() * _loc3_ * _loc4_);
            case "hit5":
               return gc.shenmoScalePower((this.roleProperies.getSMMP() / 8 + 8) * _loc3_ * _loc4_);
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
      
      override protected function isCannotMoveWhenAttackOnFloor() : Boolean
      {
         return this.curAction == "hit1" && gc.protectedPerproty.getProperty(this,"jumpCount") == 0 || this.curAction == "hit2" && gc.protectedPerproty.getProperty(this,"jumpCount") == 0 || this.curAction == "hit4" || this.curAction == "hit5";
      }
      
      override protected function isCannotMoveWhenAttack() : Boolean
      {
         return this.curAction == "hit3" || this.curAction == "hit5";
      }
      
      override public function isAttacking() : Boolean
      {
         return this.curAction == "hit1" || this.curAction == "hit2" || this.curAction == "hit3" || this.curAction == "hit4" || this.curAction == "hit5";
      }
      
      override public function isNormalHit() : Boolean
      {
         return this.curAction == "hit1" || this.curAction == "hit2";
      }
   }
}
