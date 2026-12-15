package base
{
   import com.greensock.*;
   import event.*;
   import export.aura.*;
   import export.cure.*;
   import export.hero.*;
   import export.monster.*;
   import flash.display.*;
   import flash.filters.*;
   import flash.geom.*;
   import manager.*;
   import my.*;
   import user.*;
   
   public class BaseMonster extends BaseObject
   {
       
      
      public var isattack:Boolean = false;
      
      protected var count:int = 0;
      
      protected var curAttackTarget;
      
      protected var lastAttackTarget;
      
      protected var stopNum:uint = 72;
      
      private var hpSlip:Sprite;
      
      protected var protectedParamsObject:Object;
      
      public var isBoss:Boolean = false;
      
      public var fallList:Array;
      
      protected var backTime:int = 0;
      
      protected var BACK_TIME:int = 72.0;
      
      private var bcount:int;
      
      private var tcount:int;
      
      public var monsterName:String = "";
      
      public function BaseMonster()
      {
         this.protectedParamsObject = {
            "mysee":0,
            "isattback":0,
            "skillCD1":0,
            "skillCD2":0,
            "skillCD3":0,
            "skillCD4":0,
            "exp":0,
            "gxp":0,
            "def":0,
            "probability":0.15,
            "Hp":0,
            "sHp":0,
            "mDef":0,
            "stoneFallRate":0
         };
         this.fallList = [];
         super();
         this.newHpSlip();
         this.curAddEffect = new BaseAddEffect(BaseObject(this));
      }
      
      override public function step() : void
      {
         if(this.isBoss)
         {
            gc.gameInfo.addBossBlood(this.monsterName,100 - Math.round(100 * (this.protectedParamsObject.Hp / this.protectedParamsObject.sHp)));
         }
         this.adjustSpeed();
         super.step();
         this.addcount();
         if(!this.isDead())
         {
            this.judgeAttackHero();
            if(this.checkCanPass())
            {
               this.IntelligenceTime();
            }
         }
         else if(!this.isBoss)
         {
            if(this.curAction != "dead")
            {
               if(this.curAttackTarget)
               {
                  BaseHero(this.curAttackTarget).roleProperies.setExper(this.protectedParamsObject.exp);
               }
               this.curAction = "dead";
            }
         }
         this.drawMonsterHp();
         this.countCD();
         if(this.backTime > 0)
         {
            --this.backTime;
         }
         if(this.isFly)
         {
            if(Math.abs(this.speed.y) > 8)
            {
               this.speed.y *= 0.8;
            }
         }
         if(this.curAttackTarget)
         {
            if(BaseHero(this.curAttackTarget).isDead())
            {
               this.curAttackTarget = null;
            }
         }
      }
      
      protected function IntelligenceTime() : void
      {
         if(this.bcount-- <= 0)
         {
            this.myIntelligence();
         }
      }
      
      protected function checkCanPass() : Boolean
      {
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:Number = NaN;
         var _loc1_:Boolean = true;
         var _loc2_:Array = gc.pWorld.getNoContinueArray();
         var _loc3_:uint = _loc2_.length;
         while(_loc3_-- > 0)
         {
            _loc6_ = _loc2_[_loc3_];
            if(Math.abs(this.x - _loc6_.x) <= 30)
            {
               _loc1_ = false;
            }
         }
         var _loc4_:Array;
         var _loc5_:uint = (_loc4_ = gc.pWorld.getMarkArray()).length;
         while(_loc5_-- > 0)
         {
            _loc7_ = _loc4_[_loc5_];
            _loc8_ = this.y - this.height / 2;
            if(!this.isattack || !_loc1_)
            {
               if(_loc8_ > _loc7_.y - _loc7_.height / 2 && _loc8_ < _loc7_.y + _loc7_.height / 2)
               {
                  if(Math.abs(this.x - _loc7_.x) <= 30)
                  {
                     this.bcount = 24;
                     if(Math.abs(this.x - _loc7_.x) <= 20)
                     {
                        return true;
                     }
                     if(this.isRight)
                     {
                        this.turnLeft();
                     }
                     else if(this.isLeft)
                     {
                        this.turnRight();
                     }
                     if(this.curAttackTarget)
                     {
                        this.lastAttackTarget = this.curAttackTarget;
                        this.curAttackTarget = null;
                     }
                     return false;
                  }
               }
            }
         }
         return true;
      }
      
      protected function assignTarget() : Boolean
      {
         if(this.curAttackTarget == null)
         {
            if(this.lastAttackTarget != null)
            {
               if(Math.abs(this.y - this.lastAttackTarget.y) <= Math.abs(this.height - this.lastAttackTarget.height))
               {
                  this.curAttackTarget = this.lastAttackTarget;
                  return true;
               }
            }
         }
         return false;
      }
      
      protected function countCD() : void
      {
         if(this.protectedParamsObject.skillCD1-- <= 0)
         {
            this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
            this.protectedParamsObject.skillCD1 = 0;
         }
         if(this.protectedParamsObject.skillCD2-- <= 0)
         {
            this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
            this.protectedParamsObject.skillCD2 = 0;
         }
         if(this.protectedParamsObject.skillCD3-- <= 0)
         {
            this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
            this.protectedParamsObject.skillCD3 = 0;
         }
         if(this.protectedParamsObject.skillCD4-- <= 0)
         {
            this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
            this.protectedParamsObject.skillCD4 = 0;
         }
      }
      
      protected function adjustSpeed() : void
      {
         if(!this.isCanMoveWhenAttack())
         {
            if(Math.abs(this.speed.x) > this.horizenSpeed)
            {
               this.speed.x *= 0.8;
               if(Math.abs(this.speed.x) < this.horizenSpeed)
               {
                  this.speed.x = this.speed.x > 0 ? Number(this.horizenSpeed) : Number(-this.horizenSpeed);
               }
            }
         }
      }
      
      protected function judgeAttackHero() : *
      {
         if(gc.hero1)
         {
            gc.hero1.beAttack(this);
         }
         if(gc.hero2)
         {
            gc.hero2.beAttack(this);
         }
      }
      
      protected function myIntelligence() : void
      {
         if(!(this.curAddEffect && this.curAddEffect.curDebuff(BaseAddEffect.STUN)))
         {
            if(this.curAttackTarget == null)
            {
               this.normalWalk();
               this.selectTarget();
            }
            else if(BaseHero(this.curAttackTarget).isDead())
            {
               this.curAttackTarget = null;
            }
            else
            {
               this.hasAttackTarget();
            }
         }
      }
      
      protected function hasAttackTarget() : void
      {
         if(this.curAttackTarget.isDead())
         {
            this.curAttackTarget = null;
            return;
         }
         if(this.curAttackTarget)
         {
            if(!this.isFly && this.isInSky())
            {
            }
            if(this.backTime > 0)
            {
               if(this.speed.x > 0)
               {
                  this.turnRight();
               }
               else
               {
                  this.turnLeft();
               }
               if(this.y <= 150)
               {
                  this.speed.y = 0;
               }
               else
               {
                  this.speed.y = -3;
               }
            }
            else if(Math.abs(this.y - this.curAttackTarget.y) <= this.attackRange * 2)
            {
               if(this.followHero())
               {
                  this.followTarget();
               }
               else
               {
                  if(this.count % 36 == 0)
                  {
                     if(this.randomNum(this.protectedParamsObject.isattback))
                     {
                        this.attackTarget();
                        this.setThisBackTime();
                     }
                     else
                     {
                        this.stopMove();
                     }
                  }
                  if(this.isFly)
                  {
                     this.speed.y = 0;
                  }
               }
            }
            else
            {
               this.normalWalk();
            }
         }
      }
      
      protected function followHero() : Boolean
      {
         return Math.abs(this.x - this.curAttackTarget.x) > this.attackRange;
      }
      
      protected function setThisBackTime() : void
      {
      }
      
      protected function attackTarget() : void
      {
         this.newAttackId();
         this.curAction = "hit1";
         this.lastHit = "hit1";
         if(this.x > this.curAttackTarget.x)
         {
            AUtils.flipHorizontal(this,1);
         }
         else
         {
            AUtils.flipHorizontal(this,-1);
         }
      }
      
      protected function releSkill1() : void
      {
      }
      
      protected function releSkill2() : void
      {
      }
      
      protected function releSkill3() : void
      {
      }
      
      protected function releSkill4() : void
      {
      }
      
      protected function followTarget() : void
      {
         if(this.curAttackTarget)
         {
            if(this.x > this.curAttackTarget.x)
            {
               this.moveLeft();
            }
            else if(this.x < this.curAttackTarget.x)
            {
               this.moveRight();
            }
         }
      }
      
      protected function selectTarget() : void
      {
         if(this.assignTarget())
         {
            return;
         }
         if(gc.hero1 && !gc.hero1.isDead())
         {
            if(Math.abs(this.y - this.gc.hero1.y) <= this.attackRange)
            {
               if(Math.abs(this.x - this.gc.hero1.x) < this.protectedParamsObject.mysee)
               {
                  this.curAttackTarget = gc.hero1;
                  return;
               }
            }
         }
         if(gc.hero2 && !gc.hero2.isDead())
         {
            if(Math.abs(this.y - this.gc.hero2.y) <= this.attackRange)
            {
               if(Math.abs(this.x - this.gc.hero2.x) < this.protectedParamsObject.mysee)
               {
                  this.curAttackTarget = gc.hero2;
                  return;
               }
            }
         }
      }
      
      public function beAttack(param1:BaseHero) : void
      {
         var m:int = 0;
         var bb:BaseBullet = null;
         var obj:Object = null;
         var hurt:int = 0;
         var basehurt:int = 0;
         var isCrit:Boolean = false;
         var lastint:int = 0;
         var equip:MyEquipObj = null;
         var bloodRate:Number = NaN;
         var stunRate:Number = NaN;
         var _target:BaseHero = param1;
         if(_target.body)
         {
            if(_target.body.stick)
            {
               m = 0;
               while(m < this.magicBulletArray.length)
               {
                  bb = this.magicBulletArray[m] as BaseBullet;
                  if(bb.isCanBeAttack)
                  {
                     if(bb.hitTestObject(_target.body.stick))
                     {
                        bb.setDisable();
                        TweenMax.to(bb,1,{
                           "alpha":0,
                           "onCompleteParams":[bb],
                           "onComplete":function(param1:*):*
                           {
                              param1.destroy();
                           }
                        });
                     }
                  }
                  m++;
               }
            }
         }
         if(this.beAttackIdArray.indexOf(_target.getAttackId()) != -1)
         {
            return;
         }
         if(this.isBoss && this.curAction == "dead")
         {
            return;
         }
         if(gc.protectedPerproty.getProperty(this,"isYourFather"))
         {
            return;
         }
         if(_target.body && this.colipse)
         {
            if(_target.body.stick)
            {
               if(!this.colipse.hitTestObject(_target.body.stick))
               {
                  return;
               }
               if(HitTest.complexHitTestObject(this.colipse,_target.body.stick))
               {
                  ++User.batterNum;
                  this.isattack = true;
                  if(!(_target is Role2Shadow))
                  {
                     this.curAttackTarget = _target;
                  }
                  else
                  {
                     this.curAttackTarget = Role2Shadow(_target).source;
                  }
                  if(_target is Role1)
                  {
                     SoundManager.play("BeattackByRole1");
                  }
                  else if(_target is Role2 || _target is Role2Shadow)
                  {
                     SoundManager.play("BeattackByRole2");
                  }
                  this.drawMonsterHp();
                  this.showHpSlip();
                  obj = _target.attackBackInfoDict[_target.curAction];
                  hurt = _target.getRealPower(_target.lastHit);
                  basehurt = _target.getRealPower(_target.lastHit,false);
                  isCrit = false;
                  if(hurt / basehurt > 1.9)
                  {
                     isCrit = true;
                  }
                  lastint = this.getRealHurt(hurt,obj);
                  if(!(this is Monster70 || this is Monster71))
                  {
                     if(obj && obj.attackKind == "physics")
                     {
                        bloodRate = BaseHero(_target).roleProperies.getproperiesObj().eatblood;
                        if(bloodRate > 0.01)
                        {
                           BaseHero(_target).cureHp(lastint * bloodRate);
                        }
                     }
                     if(obj)
                     {
                        if(_target is Role3 && (obj.attackKind == "physics" || obj.attackKind == "magic" && _target.curAction == "hit6"))
                        {
                           equip = _target.getPlayer().getCurEquipByType("zbwq");
                           if(equip)
                           {
                              if(equip.fillName == "ssc" || equip.fillName == "jcdp")
                              {
                                 stunRate = BaseHero(_target).roleProperies.getproperiesObj().deephit;
                                 if(Math.random() < stunRate)
                                 {
                                    this.addStunEffect();
                                 }
                              }
                           }
                        }
                     }
                  }
                  this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
                  this.protectedParamsObject.Hp -= lastint;
                  if(this is Monster38)
                  {
                     if(_target.getCurAddEffect(BaseAddEffect.DEADLINK))
                     {
                        _target.reduceHp(lastint);
                     }
                  }
                  if(this is Monster74 || this is Monster76)
                  {
                     _target.reduceHp(lastint);
                  }
                  if(obj)
                  {
                     this.beAttackBack(_target,obj.attackBackSpeed[0],obj.attackBackSpeed[1]);
                     if(obj.addEffect)
                     {
                        this.addCurAddEffect(obj.addEffect);
                     }
                  }
                  if(this.isDead())
                  {
                     if(this.curAction != "dead")
                     {
                        if(BaseHero(this.curAttackTarget))
                        {
                           BaseHero(this.curAttackTarget).roleProperies.setExper(this.protectedParamsObject.exp);
                        }
                        this.curAction = "dead";
                        this.gotoAndStop("dead");
                     }
                  }
                  else if(this.curAction == "hurt")
                  {
                     if(this.body)
                     {
                        this.body.gotoAndPlay(1);
                     }
                  }
                  else
                  {
                     this.curAction = "hurt";
                     this.gotoAndStop("hurt");
                  }
                  this.beAttackIdArray.push(_target.getAttackId());
                  gc.eventManger.dispatchEvent(new CommonEvent("MonsterIsBeat",[lastint,this.curAttackTarget]));
                  this.addMonHurtMc(lastint,isCrit);
                  this.addBeAttackEffect(_target);
               }
            }
         }
      }
      
      private function addStunEffect() : void
      {
         this.curAddEffect.add([{
            "name":"stun",
            "time":24 * 2
         }]);
      }
      
      override protected function addBeAttackEffect(param1:BaseObject) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:String = null;
         var _loc4_:MovieClip = null;
         var _loc5_:ColorMatrix = null;
         if(this.colipse)
         {
            _loc2_ = Math.random();
            if(_loc2_ > 0.5)
            {
               _loc3_ = "MonsterBeHurt1";
            }
            else
            {
               _loc3_ = "MonsterBeHurt2";
            }
            _loc4_ = AUtils.getNewObj(_loc3_);
            _loc5_ = new ColorMatrix();
            if(param1 is Role2)
            {
               _loc5_.adjustColor(0,0,0,160);
            }
            _loc4_.filters = [new ColorMatrixFilter(_loc5_)];
            _loc4_.x = this.colipse.x;
            _loc4_.y = this.colipse.y;
            this.addChild(_loc4_);
         }
      }
      
      override public function getHurtByPig8(param1:int) : void
      {
         param1 *= 2;
         this.reduceHp(param1);
         this.addMonHurtMc(param1,false);
      }
      
      public function destroy() : void
      {
         var temp:BaseMonster = null;
         var bb:BaseBullet = null;
         this.curAddEffect.destroy();
         this.curAddEffect = null;
         temp = this;
         TweenMax.to(temp,1,{
            "alpha":0,
            "onComplete":function():*
            {
               removeFromStage(temp);
            }
         });
         var idx:int = gc.pWorld.monsterArray.indexOf(this);
         if(idx != -1)
         {
            gc.pWorld.monsterArray.splice(idx,1);
         }
         var i:int = 0;
         while(i < this.magicBulletArray.length)
         {
            bb = this.magicBulletArray[0] as BaseBullet;
            bb.destroy();
         }
         this.magicBulletArray = [];
         this.curAttackTarget = null;
         this.lastAttackTarget = null;
         gc.protectedPerproty.removeProperty(this);
      }
      
      private function removeFromStage(param1:BaseMonster) : void
      {
         if(parent)
         {
            parent.removeChild(param1);
         }
      }
      
      override protected function checkOver() : void
      {
         if(this.y >= 1500)
         {
            this.protectedParamsObject.Hp = -1;
            this.destroy();
         }
      }
      
      override public function beMagicAttack(param1:*, param2:BaseObject, param3:Boolean = false) : Boolean
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Boolean = false;
         var _loc8_:int = 0;
         var _loc9_:Number = NaN;
         if(this.isBoss && this.curAction == "dead")
         {
            return false;
         }
         if(gc.protectedPerproty.getProperty(this,"isYourFather"))
         {
            return false;
         }
         if(param3 || this.colipse && AUtils.testIntersects(this.colipse,param1,gc.gameSence) && HitTest.complexHitTestObject(this.colipse,param1))
         {
            ++User.batterNum;
            if(!(param2 is Role2Shadow))
            {
               this.curAttackTarget = param2;
            }
            else
            {
               this.curAttackTarget = Role2Shadow(param2).source;
            }
            if(_loc4_ = param2.attackBackInfoDict[param1.curAction])
            {
               this.beAttackBack(param1,_loc4_.attackBackSpeed[0],_loc4_.attackBackSpeed[1]);
               if(_loc4_.addEffect)
               {
                  this.addCurAddEffect(_loc4_.addEffect);
               }
            }
            this.drawMonsterHp();
            this.isattack = true;
            this.showHpSlip();
            _loc7_ = false;
            if(param2 is Role2Shadow)
            {
               _loc5_ = param2.getRealPower(param2.curAction);
            }
            else
            {
               _loc5_ = param2.getRealPower(param1.curAction);
            }
            if(param2 is Role2Shadow)
            {
               _loc6_ = param2.getRealPower(param2.curAction,false);
            }
            else
            {
               _loc6_ = param2.getRealPower(param1.curAction,false);
            }
            if(_loc5_ / _loc6_ >= 1.9)
            {
               _loc7_ = true;
            }
            if(param2 is Role1)
            {
               SoundManager.play("BeattackByRole1");
            }
            else if(param2 is Role2 || param2 is Role2Shadow)
            {
               SoundManager.play("BeattackByRole2");
            }
            _loc8_ = this.getRealHurt(_loc5_,_loc4_);
            this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
            this.protectedParamsObject.Hp -= _loc8_;
            if(!(this is Monster70 || this is Monster71))
            {
               if(_loc4_ && _loc4_.attackKind == "physics")
               {
                  if(param2 is BaseHero)
                  {
                     if((_loc9_ = BaseHero(param2).roleProperies.getproperiesObj().eatblood) > 0.01)
                     {
                        BaseHero(param2).cureHp(_loc8_ * _loc9_);
                     }
                  }
               }
            }
            if(param2 is BaseHero)
            {
               if(this is Monster38)
               {
                  if(BaseHero(param2).getCurAddEffect(BaseAddEffect.DEADLINK))
                  {
                     BaseHero(param2).reduceHp(_loc8_);
                  }
               }
               if(this is Monster74 || this is Monster76)
               {
                  BaseHero(param2).reduceHp(_loc8_);
               }
            }
            gc.eventManger.dispatchEvent(new CommonEvent("MonsterIsBeat",[_loc5_,this.curAttackTarget]));
            if(param2 is Role2Shadow)
            {
               this.addMonHurtMc(_loc8_,false);
            }
            else
            {
               this.addMonHurtMc(_loc8_,false);
            }
            if(this.isDead())
            {
               if(this.curAction != "dead")
               {
                  this.curAction = "dead";
                  this.gotoAndStop("dead");
                  if(BaseHero(this.curAttackTarget))
                  {
                     BaseHero(this.curAttackTarget).roleProperies.setExper(this.protectedParamsObject.exp);
                  }
               }
            }
            else if(this.curAction == "hurt")
            {
               if(this.body)
               {
                  this.body.gotoAndPlay(1);
               }
            }
            else
            {
               this.curAction = "hurt";
               this.gotoAndStop("hurt");
            }
            this.addBeAttackEffect(param2);
            return true;
         }
         return false;
      }
      
      protected function getRealHurt(param1:int, param2:Object) : int
      {
         var _loc3_:int = 0;
         if(param2)
         {
            if(param2.attackKind == "physics")
            {
               if(param1 > this.protectedParamsObject.def)
               {
                  _loc3_ = param1 - this.protectedParamsObject.def;
               }
               else
               {
                  _loc3_ = 1;
               }
            }
            else if(param2.attackKind == "magic")
            {
               if(this.protectedParamsObject.mDef)
               {
                  _loc3_ = param1 * (1 - this.protectedParamsObject.mDef);
               }
               else
               {
                  _loc3_ = param1;
               }
            }
         }
         else
         {
            _loc3_ = 1;
         }
         return _loc3_;
      }
      
      override public function reduceHp(param1:int) : void
      {
         this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
         this.protectedParamsObject.Hp -= param1;
         if(this.isDead())
         {
            if(this.curAction != "dead")
            {
               this.curAction = "dead";
               this.gotoAndStop("dead");
               if(this.curAttackTarget)
               {
                  BaseHero(this.curAttackTarget).roleProperies.setExper(this.protectedParamsObject.exp);
               }
            }
         }
      }
      
      public function mirrorReduceHp(param1:int) : void
      {
         this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
         this.protectedParamsObject.Hp -= param1;
      }
      
      public function setFullHp() : void
      {
         this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
         this.protectedParamsObject.Hp = this.protectedParamsObject.sHp;
      }
      
      public function getFullHp() : int
      {
         return this.protectedParamsObject.sHp;
      }
      
      override public function isDead() : Boolean
      {
         return this.protectedParamsObject.Hp <= 0;
      }
      
      public function fallMoonCake() : void
      {
         var _loc1_:FallEquipObj = null;
         var _loc2_:Point = null;
         var _loc3_:int = 0;
         if(this.isBoss)
         {
            _loc1_ = new FallEquipObj({
               "name":"xyb",
               "bigtype":"dj"
            });
            _loc2_ = gc.gameSence.localToGlobal(new Point(this.x,0));
            _loc3_ = 0;
            if(_loc2_.x > 930)
            {
               _loc3_ = -150;
            }
            else if(_loc2_.x < 10)
            {
               _loc3_ = 150;
            }
            _loc1_.x = this.x + _loc3_;
            _loc1_.y = this.y - 100;
            this.gc.gameSence.addChild(_loc1_);
            this.gc.otherList.push(_loc1_);
         }
      }
      
      public function dropStone() : void
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         if(this.isBoss)
         {
            _loc1_ = false;
            if(gc.hero1)
            {
               _loc2_ = gc.hero1.roleProperies.getLevel();
            }
            if(gc.hero2)
            {
               _loc2_ = Math.min(_loc2_,gc.hero2.roleProperies.getLevel());
            }
            if(gc.curStage == 1 && gc.curLevel == 1)
            {
               if(_loc2_ <= 4)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 1 && gc.curLevel == 2)
            {
               if(_loc2_ <= 7)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 1 && gc.curLevel == 3)
            {
               if(_loc2_ <= 10)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 2 && gc.curLevel == 1)
            {
               if(_loc2_ <= 13)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 2 && gc.curLevel == 2)
            {
               if(_loc2_ <= 16)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 2 && gc.curLevel == 3)
            {
               if(_loc2_ <= 19)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 3 && gc.curLevel == 1)
            {
               if(_loc2_ <= 22)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 3 && gc.curLevel == 2)
            {
               if(_loc2_ <= 25)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 3 && gc.curLevel == 3)
            {
               if(_loc2_ <= 28)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 4 && gc.curLevel == 1)
            {
               _loc1_ = true;
            }
            else if(gc.curStage == 5 && gc.curLevel == 1)
            {
               if(_loc2_ < 28)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 6 && gc.curLevel == 1)
            {
               if(_loc2_ < 28)
               {
                  _loc1_ = true;
               }
            }
            else if(gc.curStage == 7 && gc.curLevel == 1)
            {
               _loc1_ = true;
            }
            else if(gc.curStage == 11 && gc.curLevel == 1)
            {
               _loc1_ = true;
            }
         }
         if(_loc1_)
         {
            this.fallStone();
         }
      }
      
      public function dropAura() : void
      {
         var _loc1_:BaseAura = null;
         var _loc4_:Number = NaN;
         this.addMedicine();
         this.fallEquip();
         this.dropStone();
         if(!this.curAttackTarget)
         {
            return;
         }
         var _loc2_:int = 6 + Math.floor(Math.random() * 5);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_ = new auraRed(this,this.curAttackTarget);
            _loc1_.x = this.x + (Math.random() - 0.5) * 10;
            _loc1_.y = this.y + (Math.random() - 0.5) * 10;
            _loc1_.setPower(this.protectedParamsObject.gxp);
            gc.gameSence.addChild(_loc1_);
            gc.pWorld.getAuraArray().push(_loc1_);
            _loc3_++;
         }
         _loc4_ = Math.random();
         _loc2_ = 0;
         if(_loc4_ < 0.04)
         {
            _loc2_ = 3;
         }
         else if(_loc4_ < 0.08)
         {
            _loc2_ = 2;
         }
         else if(_loc4_ < 0.12)
         {
            _loc2_ = 1;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_ = new auraGreen(this,this.curAttackTarget);
            _loc1_.x = this.x + (Math.random() - 0.5) * 20;
            _loc1_.y = this.y + (Math.random() - 0.5) * 20;
            gc.gameSence.addChild(_loc1_);
            gc.pWorld.getAuraArray().push(_loc1_);
            _loc3_++;
         }
         _loc4_ = Math.random();
         _loc2_ = 0;
         if(_loc4_ < 0.04)
         {
            _loc2_ = 6;
         }
         else if(_loc4_ < 0.08)
         {
            _loc2_ = 4;
         }
         else if(_loc4_ < 0.12)
         {
            _loc2_ = 2;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_ = new auraBlue(this,this.curAttackTarget);
            _loc1_.x = this.x + (Math.random() - 0.5) * 30;
            _loc1_.y = this.y + (Math.random() - 0.5) * 30;
            gc.gameSence.addChild(_loc1_);
            gc.pWorld.getAuraArray().push(_loc1_);
            _loc3_++;
         }
         _loc4_ = Math.random();
         _loc2_ = 0;
         if(_loc4_ < 0.04)
         {
            _loc2_ = 6;
         }
         else if(_loc4_ < 0.08)
         {
            _loc2_ = 4;
         }
         else if(_loc4_ < 0.12)
         {
            _loc2_ = 2;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_ = new auraWhile(this,this.curAttackTarget);
            _loc1_.x = this.x + (Math.random() - 0.5) * 40;
            _loc1_.y = this.y + (Math.random() - 0.5) * 40;
            gc.gameSence.addChild(_loc1_);
            gc.pWorld.getAuraArray().push(_loc1_);
            _loc3_++;
         }
      }
      
      protected function addcount() : void
      {
         if(this.count++ > 240)
         {
            this.count = 0;
         }
      }
      
      protected function randomNum(param1:uint) : Boolean
      {
         var _loc2_:Number = param1 / 100;
         if(Math.random() > _loc2_)
         {
            return false;
         }
         return true;
      }
      
      protected function moveRorL(param1:uint) : *
      {
         if(this.randomNum(param1))
         {
            this.moveLeft();
         }
         else
         {
            this.moveRight();
         }
         this.curAction = "walk";
      }
      
      protected function normalWalk() : void
      {
         var _loc1_:uint = 50;
         if(this.count == 12)
         {
            if(this.parent.localToGlobal(new Point(this.x,this.y)).x - gc.gameInfo.pointmc.x < -400)
            {
               _loc1_ = 0;
            }
            else if(this.parent.localToGlobal(new Point(this.x,this.y)).x - gc.gameInfo.pointmc.x > 400)
            {
               _loc1_ = 100;
            }
            this.moveRorL(_loc1_);
            if(this.randomNum(50))
            {
               this.stopNum = 72;
            }
            else
            {
               this.stopNum = 96;
            }
         }
         this.waitamonent();
      }
      
      protected function waitamonent() : void
      {
         if(this.count >= this.stopNum)
         {
            if(this.randomNum(50))
            {
               this.stopMove();
            }
            if(this.count >= this.stopNum + Math.random() * 30)
            {
               this.count = 0;
            }
         }
      }
      
      protected function drawMonsterHp() : void
      {
         this.hpSlip.graphics.clear();
         this.hpSlip.alpha = 1;
         var _loc1_:Number = this.protectedParamsObject.Hp / this.protectedParamsObject.sHp;
         _loc1_ = _loc1_ < 0 ? Number(0) : Number(_loc1_);
         if(this.protectedParamsObject.Hp >= 0)
         {
            this.hpSlip.graphics.lineStyle(1.2,0);
            this.hpSlip.graphics.drawRect(0,5,50,5);
            this.hpSlip.graphics.beginFill(16711680);
            if(this.transform.matrix.a == 1)
            {
               this.hpSlip.graphics.drawRect(0,5,50 * _loc1_,5);
            }
            else if(this.transform.matrix.a == -1)
            {
               this.hpSlip.graphics.drawRect(50 - 50 * _loc1_,5,50 * _loc1_,5);
            }
            this.hpSlip.graphics.endFill();
         }
      }
      
      protected function removedHpSlip() : void
      {
         this.hpSlip.visible = false;
      }
      
      protected function showHpSlip() : void
      {
         this.hpSlip.visible = true;
         TweenMax.to(this.hpSlip,2,{
            "alpha":0,
            "onComplete":this.removedHpSlip
         });
      }
      
      protected function newHpSlip() : void
      {
         this.hpSlip = new Sprite();
         this.hpSlip.x = -23;
         this.hpSlip.y = -this.height / 2 - 10;
         this.hpSlip.visible = false;
         addChild(this.hpSlip);
      }
      
      public function addMonHurtMc(param1:int, param2:Boolean, param3:Boolean = false) : *
      {
         var _loc4_:ANumber = new ANumber();
         this.gc.gameSence.addChild(_loc4_);
         if(param3)
         {
            _loc4_.aNumImage("hurtnum",param1,this.x - 20,this.y - this.height / 2,20);
         }
         else if(param2)
         {
            _loc4_.aNumImage("bnum",param1,this.x - 20,this.y - this.height / 2,16);
         }
         else
         {
            _loc4_.aNumImage("hurtnum",param1,this.x - 20,this.y - this.height / 2,20);
         }
      }
      
      public function judgeAlive(param1:BaseHero) : *
      {
         param1.roleProperies.setExper(this.protectedParamsObject.exp);
      }
      
      public function fallEquip() : void
      {
         var _loc5_:FallEquipObj = null;
         var _loc6_:Point = null;
         var _loc7_:int = 0;
         var _loc8_:uint = 0;
         var _names:Array = null;
         var _ni:int = 0;
         var _eq:* = undefined;
         var _loc1_:Number = this.protectedParamsObject.probability;
         if(gc.isYourFather)
         {
            _loc1_ = 1;
         }
         if(gc.dropRateCount > 0)
         {
            _loc1_ *= 2;
         }
         if(gc.moonCakeLuckyCount > 0)
         {
            _loc1_ *= 1.5;
         }
         _loc1_ *= 3;
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         var _loc4_:Number = 0;
         if(gc.hero1)
         {
            _loc3_ = gc.hero1.getPlayer().getCurFashionEquipFallThingProbability();
         }
         if(gc.hero2)
         {
            _loc4_ = gc.hero2.getPlayer().getCurFashionEquipFallThingProbability();
         }
         _loc2_ = Math.max(_loc3_,_loc4_);
         _loc1_ *= 1 + _loc2_;
         if(this.fallList == null || this.fallList.length == 0)
         {
            this.fallList = [];
            _names = ["tsyj","tsyp","tsgl","lcld","lczh","xhxh","dslj","lcgy","zzyj","mzyj","gzyj"];
            _ni = 0;
            while(_ni < _names.length)
            {
               _eq = this.gc.allEquip.findByName(_names[_ni]);
               if(_eq != null)
               {
                  this.fallList.push(_eq);
               }
               _ni++;
            }
         }
         if(this is Monster77)
         {
            if(this.isBoss || Math.random() < _loc1_)
            {
               _loc5_ = new FallEquipObj({
                  "name":"gzyj",
                  "bigtype":"dj"
               });
               _loc6_ = gc.gameSence.localToGlobal(new Point(this.x,0));
               _loc7_ = 0;
               if(_loc6_.x > 930)
               {
                  _loc7_ = -150;
               }
               else if(_loc6_.x < 10)
               {
                  _loc7_ = 150;
               }
               _loc5_.x = this.x + _loc7_ + (Math.random() - 0.5) * 20;
               _loc5_.y = this.y - 100;
               this.gc.gameSence.addChild(_loc5_);
               this.gc.otherList.push(_loc5_);
            }
            return;
         }
         if(this.isBoss || Math.random() <= _loc1_)
         {
            _loc8_ = Math.round(Math.random() * (this.fallList.length - 1));
            if(this.fallList[_loc8_] || this.fallList[_loc8_] != undefined)
            {
               _loc5_ = new FallEquipObj(this.fallList[_loc8_]);
               _loc6_ = gc.gameSence.localToGlobal(new Point(this.x,0));
               _loc7_ = 0;
               if(_loc6_.x > 930)
               {
                  _loc7_ = -150;
               }
               else if(_loc6_.x < 10)
               {
                  _loc7_ = 150;
               }
               _loc5_.x = this.x + _loc7_ + (Math.random() - 0.5) * 20;
               _loc5_.y = this.y - 100;
               this.gc.gameSence.addChild(_loc5_);
               this.gc.otherList.push(_loc5_);
            }
         }
      }
      
      public function fallStone() : void
      {
         var _loc5_:FallEquipObj = null;
         var _loc6_:Point = null;
         var _loc7_:int = 0;
         var _loc1_:Number = 0;
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         if(gc.hero1)
         {
            _loc2_ = gc.hero1.getPlayer().getCurFashionEquipFallThingProbability();
         }
         if(gc.hero2)
         {
            _loc3_ = gc.hero2.getPlayer().getCurFashionEquipFallThingProbability();
         }
         _loc1_ = Math.max(_loc2_,_loc3_);
         var _loc4_:Number = (_loc4_ = this.protectedParamsObject.stoneFallRate) * (1 + _loc1_);
         if(gc.dropRateCount > 0)
         {
            _loc4_ *= 2;
         }
         if(gc.moonCakeLuckyCount > 0)
         {
            _loc4_ *= 1.5;
         }
         if(Math.random() <= _loc4_)
         {
            _loc5_ = new FallEquipObj({
               "name":"wpqhs1",
               "bigtype":"dj"
            });
            _loc6_ = gc.gameSence.localToGlobal(new Point(this.x,0));
            _loc7_ = 0;
            if(_loc6_.x > 930)
            {
               _loc7_ = -150;
            }
            else if(_loc6_.x < 10)
            {
               _loc7_ = 150;
            }
            _loc5_.x = this.x + _loc7_;
            _loc5_.y = this.y - 100;
            this.gc.gameSence.addChild(_loc5_);
            this.gc.otherList.push(_loc5_);
         }
      }
      
      public function addMedicine() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:Number = NaN;
         if(Math.random() >= 0.5)
         {
            _loc2_ = Math.random();
            if(_loc2_ <= 0.1)
            {
               if(_loc2_ <= 0.05)
               {
                  if(Math.random() >= 0.5)
                  {
                     _loc1_ = new SmallHP();
                     _loc1_.x = this.x;
                     _loc1_.y = this.y - _loc1_.height;
                  }
                  else
                  {
                     _loc1_ = new BigHP();
                     _loc1_.x = this.x;
                     _loc1_.y = this.y - _loc1_.height;
                  }
               }
               else
               {
                  _loc1_ = new SmallHP();
                  _loc1_.x = this.x;
                  _loc1_.y = this.y - _loc1_.height;
               }
            }
         }
         else if(Math.random() <= 0.1)
         {
            _loc1_ = new SmallMP();
            _loc1_.x = this.x;
            _loc1_.y = this.y - _loc1_.height;
         }
         if(_loc1_ != null)
         {
            this.gc.gameSence.addChild(_loc1_);
            this.gc.otherList.push(_loc1_);
         }
      }
      
      public function faceToTarget() : void
      {
         if(this.curAttackTarget)
         {
            if(this.x < this.curAttackTarget.x)
            {
               this.turnRight();
            }
            else
            {
               this.turnLeft();
            }
         }
      }
      
      public function setCurattackTarget(param1:BaseObject) : void
      {
         this.curAttackTarget = param1;
      }
      
      public function cureHp(param1:int) : void
      {
         if(!this.isDead())
         {
            this.protectedParamsObject = AUtils.clone(this.protectedParamsObject);
            this.protectedParamsObject.Hp += param1;
         }
         this.addCureMc(param1);
      }
      
      public function getHp() : int
      {
         return this.protectedParamsObject.Hp;
      }
      
      public function getSHp() : int
      {
         return this.protectedParamsObject.sHp;
      }
      
      public function getCurAttackTarget() : BaseHero
      {
         return this.curAttackTarget;
      }
      
      override public function getRealPower(param1:String, param2:Boolean = true) : int
      {
         var _loc3_:Object = this.attackBackInfoDict[param1];
         if(_loc3_)
         {
            return _loc3_.power;
         }
         return 0;
      }
      
      override public function isWalkOrRun() : Boolean
      {
         return this.curAction == "walk" || this.curAction == "run";
      }
      
      override public function isNormalHit() : Boolean
      {
         return true;
      }
   }
}
