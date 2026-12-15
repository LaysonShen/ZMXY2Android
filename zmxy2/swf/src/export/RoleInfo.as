package export
{
   import base.*;
   import config.*;
   import event.*;
   import export.hero.*;
   import export.pack.*;
   import export.setmenu.*;
   import export.strength.*;
   import flash.display.*;
   import flash.events.*;
   import flash.text.TextField;
   
   public class RoleInfo extends Sprite
   {
       
      
      public var txthp:TextField;
      
      public var txtmp:TextField;
      
      public var txtexp:TextField;
      
      public var txtlevel:TextField;
      
      public var hpline:MovieClip;
      
      public var mpline:MovieClip;
      
      public var expline:MovieClip;
      
      public var wsmc:MovieClip;
      
      public var shows:MovieClip;
      
      public var bg:Sprite;
      
      public var head:MovieClip;
      
      public var zi:Sprite;
      
      public var skill1:MovieClip;
      
      public var skill2:MovieClip;
      
      public var skill3:MovieClip;
      
      public var skill4:MovieClip;
      
      public var skill5:MovieClip;
      
      public var btn_bb:SimpleButton;
      
      public var btn_set:SimpleButton;
      
      public var btn_study:SimpleButton;
      
      public var btn_fb:SimpleButton;
      
      private var rn:uint;
      
      private var gc:Config;
      
      private var hero:BaseHero;
      
      var count:int;
      
      var r1skillbtn:Array;
      
      var r2skillbtn:Array;
      
      var r3skillbtn:Array;
      
      var sayInfo:SayInfo;
      
      public function RoleInfo(param1:uint)
      {
         this.r1skillbtn = ["WJ","DDJ","U","I","O","↑1","→→1","4","5","6"];
         this.r2skillbtn = ["长按J","U","I","O","L","长按1","4","5","6","3"];
         this.r3skillbtn = ["U","I","O","WJ","L","4","5","6","↑1","3"];
         super();
         this.gc = Config.getInstance();
         this.rn = param1;
         this.hero = this.gc["hero" + this.rn];
         if(this.rn == 2)
         {
            this.setPos();
         }
         this.setHead();
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
         this.gc.protectedPerproty.addProperty(this,"wsValue",0);
      }
      
      private function setHead() : void
      {
         this.head.gotoAndStop(this.gc["hero" + this.rn].roleName);
      }
      
      private function setPos() : void
      {
         AUtils.flipHorizontal(this.btn_bb,-1);
         AUtils.flipHorizontal(this.btn_study,-1);
         AUtils.flipHorizontal(this.btn_set,-1);
         AUtils.flipHorizontal(this.btn_fb,-1);
         AUtils.flipHorizontal(this.txtexp,-1);
         this.txtexp.x = 180;
         AUtils.flipHorizontal(this.txthp,-1);
         this.txthp.x = 180;
         AUtils.flipHorizontal(this.txtmp,-1);
         this.txtmp.x = 180;
         AUtils.flipHorizontal(this.txtlevel,-1);
         this.txtlevel.x = 15;
         this.bg.x -= 20;
         this.head.x -= 20;
         this.hpline.x -= 20;
         this.mpline.x -= 20;
         this.expline.x -= 20;
         this.zi.x -= 20;
         AUtils.flipHorizontal(this.shows,-1);
         this.shows.x = 110;
         AUtils.flipHorizontal(this.zi,-1);
         this.wsmc.x -= 8;
      }
      
      private function setSkillIcon() : void
      {
         var _loc1_:int = this.hero.getPlayer().isstudyskill.length;
         while(_loc1_-- > 0)
         {
            if(this.hero.getPlayer().isstudyskill[_loc1_] == 1)
            {
               if(this.hero is Role1)
               {
                  this["skill" + (_loc1_ + 1)].gotoAndStop(_loc1_ + 2);
               }
               else if(this.hero is Role2)
               {
                  this["skill" + (_loc1_ + 1)].gotoAndStop(_loc1_ + 7);
               }
               else if(this.hero is Role3)
               {
                  this["skill" + (_loc1_ + 1)].gotoAndStop(_loc1_ + 12);
               }
               this["skill" + (_loc1_ + 1)].addEventListener(MouseEvent.ROLL_OVER,this.showbutton);
               this["skill" + (_loc1_ + 1)].addEventListener(MouseEvent.ROLL_OUT,this.hidebutton);
            }
         }
      }
      
      private function added(param1:*) : void
      {
         trace("roleinfo--added");
         this.btn_bb.addEventListener(MouseEvent.CLICK,this.showBackPack);
         this.btn_set.addEventListener(MouseEvent.CLICK,this.setClick);
         this.btn_study.addEventListener(MouseEvent.CLICK,this.studySkill);
         this.btn_fb.addEventListener(MouseEvent.CLICK,this.fbClick);
         this.gc.eventManger.addEventListener("keyboard_up",this._keyboardUp);
         this.setSkillIcon();
      }
      
      private function removed(param1:*) : void
      {
         this.btn_bb.removeEventListener(MouseEvent.CLICK,this.showBackPack);
         this.btn_set.removeEventListener(MouseEvent.CLICK,this.setClick);
         this.btn_study.removeEventListener(MouseEvent.CLICK,this.studySkill);
         this.btn_fb.removeEventListener(MouseEvent.CLICK,this.fbClick);
         this.skill1.removeEventListener(MouseEvent.MOUSE_OVER,this.showbutton);
         this.skill2.removeEventListener(MouseEvent.MOUSE_OVER,this.showbutton);
         this.skill3.removeEventListener(MouseEvent.MOUSE_OVER,this.showbutton);
         this.skill4.removeEventListener(MouseEvent.MOUSE_OVER,this.showbutton);
         this.skill5.removeEventListener(MouseEvent.MOUSE_OVER,this.showbutton);
         this.skill1.removeEventListener(MouseEvent.MOUSE_OUT,this.hidebutton);
         this.skill2.removeEventListener(MouseEvent.MOUSE_OUT,this.hidebutton);
         this.skill3.removeEventListener(MouseEvent.MOUSE_OUT,this.hidebutton);
         this.skill4.removeEventListener(MouseEvent.MOUSE_OUT,this.hidebutton);
         this.skill5.removeEventListener(MouseEvent.MOUSE_OUT,this.hidebutton);
         this.gc.eventManger.removeEventListener("keyboard_up",this._keyboardUp);
         this.hero = null;
      }
      
      public function step() : void
      {
         if(!this.hero || !this.hero.roleProperies)
         {
            return;
         }
         try
         {
            this.txthp.text = this.hero.roleProperies.getHHP() + "/" + this.hero.roleProperies.getSHHP();
            this.hpline.gotoAndStop(Math.round(100 * (1 - this.hero.roleProperies.getHHP() / this.hero.roleProperies.getSHHP())) + 1);
            this.txtmp.text = this.hero.roleProperies.getMMP() + "/" + this.hero.roleProperies.getSMMP();
            this.mpline.gotoAndStop(Math.round(100 * (1 - this.hero.roleProperies.getMMP() / this.hero.roleProperies.getSMMP())) + 1);
            this.txtexp.text = this.hero.roleProperies.getExper() + "/" + this.hero.roleProperies.getExp();
            this.expline.gotoAndStop(Math.round(100 * (1 - this.hero.roleProperies.getExper() / this.hero.roleProperies.getExp())) + 1);
            this.txtlevel.text = this.hero.roleProperies.getLevel() + "";
            this.lessWs();
            this.wsmc.gotoAndStop(this.gc.protectedPerproty.getProperty(this,"wsValue"));
            if(this.gc.protectedPerproty.getProperty(this,"wsValue") < 100 && this.shows.currentFrame == 2)
            {
               this.shows.gotoAndStop(1);
            }
         }
         catch(e:*)
         {
         }
      }
      
      private function showBackPack(param1:MouseEvent) : void
      {
         if(this.hero.isDead())
         {
            this.gc.ts.setTxt("您的角色已经死亡");
            this.parent.addChild(this.gc.ts);
            return;
         }
         var _loc2_:* = this.parent.getChildByName("BackPack");
         if(_loc2_)
         {
            _loc2_.btn_close.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            return;
         }
         var _loc3_:BackPack = AUtils.getNewObj("export.pack.BackPack") as BackPack;
         _loc3_.name = "BackPack";
         _loc3_.setpack(this.rn);
         this.parent.addChild(_loc3_);
      }
      
      private function setClick(param1:MouseEvent) : void
      {
         var _loc2_:SetMenu = AUtils.getNewObj("export.setmenu.SetMenu") as SetMenu;
         this.parent.addChild(_loc2_);
      }
      
      private function _keyboardUp(param1:CommonEvent) : void
      {
         var _loc2_:* = param1.data;
         if(_loc2_ == 67)
         {
            this.showBackPack(null);
         }
         else if(_loc2_ == 86)
         {
            this.studySkill(null);
         }
         else if(_loc2_ == 66)
         {
            this.fbClick(null);
         }
      }
      
      private function studySkill(param1:MouseEvent) : void
      {
         var _loc2_:* = GMain.getInstance().getMainSence().getChildByName("BuySkill");
         if(_loc2_)
         {
            _loc2_.btnback.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            return;
         }
         this.gc.eventManger.dispatchEvent(new CommonEvent("showBuySkill",{"state":"gameing"}));
      }
      
      private function fbClick(param1:MouseEvent) : void
      {
         var _loc2_:SutraInterface = null;
         if(this.hero.isDead())
         {
            this.gc.ts.setTxt("您的角色已经死亡");
            this.parent.addChild(this.gc.ts);
            return;
         }
         if(this.hero.getPlayer().getCurEquipByType("zbfb") != null)
         {
            _loc2_ = AUtils.getNewObj("export.strength.SutraInterface") as SutraInterface;
            _loc2_.setRole(this.hero);
            this.parent.addChild(_loc2_);
         }
         else
         {
            this.gc.ts.setTxt("您还未装备法宝");
            this.parent.addChild(this.gc.ts);
         }
      }
      
      public function addWs(param1:*) : void
      {
         var _loc2_:int = 0;
         var _loc3_:BaseHero = param1[1] as BaseHero;
         if(!_loc3_)
         {
            return;
         }
         var _loc4_:int = 2;
         if(this.gc.gameMode == 3)
         {
            _loc4_ = 8;
         }
         _loc2_ = Math.round(param1[0] / _loc3_.getRealPower(_loc3_.lastHit) * _loc4_);
         if(_loc2_ == 0)
         {
            _loc2_ = param1[0] / 8;
         }
         if(!_loc3_.isGXP && _loc3_ == this.hero)
         {
            if(this.gc.protectedPerproty.getProperty(this,"wsValue") + _loc2_ <= 100)
            {
               this.gc.protectedPerproty.setProperty(this,"wsValue",this.gc.protectedPerproty.getProperty(this,"wsValue") + _loc2_);
            }
            else
            {
               this.gc.protectedPerproty.setProperty(this,"wsValue",100);
            }
            if(this.isGXPReady())
            {
               this.shows.gotoAndStop(2);
            }
         }
      }
      
      private function lessWs() : void
      {
         var _loc1_:int = 0;
         if(this.gc.protectedPerproty.getProperty(this,"wsValue") >= 100)
         {
            return;
         }
         if(this.count >= 24)
         {
            _loc1_ = int(this.gc.protectedPerproty.getProperty(this,"wsValue"));
            if(_loc1_-- <= 0)
            {
               this.gc.protectedPerproty.setProperty(this,"wsValue",0);
            }
            else
            {
               this.gc.protectedPerproty.setProperty(this,"wsValue",_loc1_);
            }
            this.count = 0;
         }
         ++this.count;
      }
      
      public function addWarriors(param1:*) : void
      {
         if(param1[0] == this.hero)
         {
            if(!this.hero.isDead())
            {
               if(this.hero.roleProperies.getHHP() + param1[1] <= this.hero.roleProperies.getSHHP())
               {
                  this.hero.roleProperies.setHHP(this.hero.roleProperies.getHHP() + param1[1]);
               }
               else
               {
                  this.hero.roleProperies.setHHP(this.hero.roleProperies.getSHHP());
               }
            }
            if(this.hero.roleProperies.getMMP() + param1[2] <= this.hero.roleProperies.getSMMP())
            {
               this.hero.roleProperies.setMMP(this.hero.roleProperies.getMMP() + param1[2]);
            }
            else
            {
               this.hero.roleProperies.setMMP(this.hero.roleProperies.getSMMP());
            }
            this.hero.getPlayer().protectedObject = AUtils.clone(this.hero.getPlayer().protectedObject);
            this.hero.getPlayer().protectedObject.lhValue = this.hero.getPlayer().protectedObject.lhValue + param1[3] + Math.random();
            this.hero.getPlayer().protectedObject.myscore = this.hero.getPlayer().protectedObject.myscore + param1[3] + Math.random();
            if(int(this.gc.protectedPerproty.getProperty(this,"wsValue") + param1[4]) <= 100)
            {
               this.gc.protectedPerproty.setProperty(this,"wsValue",this.gc.protectedPerproty.getProperty(this,"wsValue") + param1[4]);
               if(this.isGXPReady())
               {
                  this.shows.gotoAndStop(2);
               }
            }
         }
      }
      
      public function isGXPReady() : Boolean
      {
         return this.gc.protectedPerproty.getProperty(this,"wsValue") >= 100;
      }
      
      public function isGXPAlive() : Boolean
      {
         return this.gc.protectedPerproty.getProperty(this,"wsValue") > 0;
      }
      
      public function reduceGXP(param1:int) : void
      {
         var _loc2_:int = int(this.gc.protectedPerproty.getProperty(this,"wsValue"));
         this.gc.protectedPerproty.setProperty(this,"wsValue",Object(_loc2_ - param1));
         if(this.gc.protectedPerproty.getProperty(this,"wsValue") < 0)
         {
            this.gc.protectedPerproty.setProperty(this,"wsValue",0);
         }
      }
      
      public function showbutton(param1:MouseEvent) : void
      {
         var _loc2_:int = int(String(param1.currentTarget.name).substr(5,1));
         this.sayInfo = new SayInfo();
         this[param1.currentTarget.name].addChild(this.sayInfo);
         this.sayInfo.y = -20;
         if(this.hero.getPlayer().getControlPlayer() == 0)
         {
            if(this.hero is Role1)
            {
               this.sayInfo.setTxt(this.r1skillbtn[_loc2_ - 1]);
            }
            else if(this.hero is Role2)
            {
               this.sayInfo.setTxt(this.r2skillbtn[_loc2_ - 1]);
            }
            else if(this.hero is Role3)
            {
               this.sayInfo.setTxt(this.r3skillbtn[_loc2_ - 1]);
            }
         }
         else
         {
            AUtils.flipHorizontal(this.sayInfo,-1);
            if(this.hero is Role1)
            {
               this.sayInfo.setTxt(this.r1skillbtn[_loc2_ + 4]);
            }
            else if(this.hero is Role2)
            {
               this.sayInfo.setTxt(this.r2skillbtn[_loc2_ + 4]);
            }
            else if(this.hero is Role3)
            {
               this.sayInfo.setTxt(this.r3skillbtn[_loc2_ + 4]);
            }
         }
      }
      
      public function hidebutton(param1:MouseEvent) : void
      {
         if(this.sayInfo)
         {
            if(MovieClip(this[param1.currentTarget.name]).contains(this.sayInfo))
            {
               MovieClip(this[param1.currentTarget.name]).removeChild(this.sayInfo);
            }
            this.sayInfo = null;
         }
      }
   }
}
