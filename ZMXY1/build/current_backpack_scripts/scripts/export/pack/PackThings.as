package export.pack
{
   import config.*;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.*;
   import flash.geom.Point;
   import my.MyEquipObj;
   import user.*;
   
   public class PackThings extends Sprite
   {
       
      
      private var gc:Config;
      
      private var sobj:ShowObj;
      
      private var who:uint;
      
      private var threebtn:Sprite;
      
      private var isGongxun:Boolean;

      private static var activeMenu:PackThings;
      
      public function PackThings()
      {
         super();
         this.gc = Config.getInstance();
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
      }
      
      private function added(param1:*) : void
      {
         this.addEventListener(MouseEvent.CLICK,this.onClick);
      }
      
      private function removed(param1:*) : void
      {
         this.removeEventListener(MouseEvent.CLICK,this.onClick);
         this.removeThreebtn();
      }
      
      private function onClick(param1:*) : void
      {
         if(this.sobj != null && !this.sobj.contains(param1.target as DisplayObject))
         {
            this.sobj.pulbiremoved();
         }
         if(activeMenu && activeMenu != this)
         {
            activeMenu.removeThreebtn();
         }
         if(this.threebtn != null && !this.threebtn.contains(param1.target as DisplayObject) && !(this.sobj && this.sobj.isLongPressed()))
         {
            this.removeThreebtn();
         }
      }
      
      public function setObj(param1:*, param2:uint, param3:Boolean) : void
      {
         this.isGongxun = param3;
         if(param1 != null)
         {
            this.sobj = new ShowObj(param1,param3);
            this.sobj.y = -2;
            this.addChild(this.sobj);
            this.who = param2;
            this.sobj.addEventListener("zmxyLongPress",this.clickHandler);
         }
      }
      
      public function removeSobj() : void
      {
         this.sobj.removeEventListener("zmxyLongPress",this.clickHandler);
         this.removeChild(this.sobj);
         var _loc1_:MyEquipObj = this.sobj.getMyEquipObj();
         var _loc2_:int = this.gc["player" + this.who].zblist.indexOf(_loc1_);
         if(_loc2_ != -1)
         {
            this.gc["player" + this.who].zblist.splice(_loc2_,1);
         }
         _loc1_ = null;
         this.sobj = null;
      }
      
      private function clickHandler(param1:Event) : void
      {
         if(this.sobj && contains(this.sobj))
         {
            if(activeMenu && activeMenu != this)
            {
               activeMenu.removeThreebtn();
            }
            this.removeThreebtn();
            if(this.isGongxun)
            {
               this.threebtn = AUtils.getNewObj("onebtn");
               this.threebtn["bdh"].addEventListener(MouseEvent.CLICK,this.dhClick);
            }
            else
            {
               this.threebtn = AUtils.getNewObj("threebtn");
               this.threebtn["bzb"].addEventListener(MouseEvent.CLICK,this.zbClick);
               this.threebtn["bgy"].addEventListener(MouseEvent.CLICK,this.gyClick);
               this.threebtn["bmd"].addEventListener(MouseEvent.CLICK,this.mdClick);
               if(this.gc.playNum == 1)
               {
                  this.threebtn["bgy"].gotoAndStop(2);
                  this.threebtn["bgy"].removeEventListener(MouseEvent.CLICK,this.gyClick);
               }
               if(this.sobj.getMyEquipObj().user != "")
               {
                  if(this.gc["hero" + this.who].userType != this.sobj.getMyEquipObj().user)
                  {
                     this.threebtn["bzb"].gotoAndStop(2);
                     this.threebtn["bzb"].removeEventListener(MouseEvent.CLICK,this.zbClick);
                  }
               }
            }
            this.addMenu();
            activeMenu = this;
         }
      }
      
      private function dhClick(param1:MouseEvent) : void
      {
         trace("兑换:" + this.sobj);
         var _loc2_:MyEquipObj = this.sobj.getMyEquipObj();
         if(this.gc.gongxun < _loc2_.gongxun)
         {
            this.gc.showFloatTip("战功不足,兑换需要战功 " + _loc2_.gongxun);
            return;
         }
         this.gc.gongxun -= _loc2_.gongxun;
         this.gc["player" + this.who].zblist.push(this.gc.allEquip.findByName(_loc2_.fillName));
         this.gc.eventManger.dispatchEvent(new Event("refreshZhangong"));
         this.gc.showFloatTip("兑换成功！");
         this.removeThreebtn();
      }
      
      private function zbClick(param1:MouseEvent) : *
      {
         this.usezb();
         this.removeThreebtn();
      }
      
      private function gyClick(param1:MouseEvent) : *
      {
         if(this.who == 1)
         {
            this.gc.player2.zblist.push(this.sobj.getMyEquipObj());
         }
         else if(this.who == 2)
         {
            this.gc.player1.zblist.push(this.sobj.getMyEquipObj());
         }
         this.removeThreebtn();
         this.removeSobj();
      }
      
      private function mdClick(param1:MouseEvent) : *
      {
         if(this.parent.parent is BackPack)
         {
            User(this.gc["player" + this.who]).protectedObject = AUtils.clone(User(this.gc["player" + this.who]).protectedObject);
            User(this.gc["player" + this.who]).protectedObject.lhValue = User(this.gc["player" + this.who]).protectedObject.lhValue + this.sobj.getMyEquipObj().value;
            User(this.gc["player" + this.who]).protectedObject.myscore = User(this.gc["player" + this.who]).protectedObject.myscore + this.sobj.getMyEquipObj().value;
            BackPack(this.parent.parent).setInfoTxt();
         }
         this.removeThreebtn();
         this.removeSobj();
      }
      
      public function removeThreebtn() : void
      {
         if(this.threebtn)
         {
            if(this.isGongxun)
            {
               this.threebtn["bdh"].removeEventListener(MouseEvent.CLICK,this.dhClick);
            }
            else
            {
               this.threebtn["bzb"].removeEventListener(MouseEvent.CLICK,this.zbClick);
               this.threebtn["bgy"].removeEventListener(MouseEvent.CLICK,this.gyClick);
               this.threebtn["bmd"].removeEventListener(MouseEvent.CLICK,this.mdClick);
            }
            if(this.threebtn.parent)
            {
               this.threebtn.parent.removeChild(this.threebtn);
            }
            this.threebtn = null;
         }
         if(activeMenu == this)
         {
            activeMenu = null;
         }
      }

      private function addMenu() : void
      {
         var bp:BackPack = this.getBackPack();
         if(bp != null)
         {
            var p:Point = this.localToGlobal(new Point(25,25));
            p = bp.globalToLocal(p);
            this.threebtn.x = p.x + 170 > 940 ? p.x - 190 : p.x;
            if(this.threebtn.x < 10)
            {
               this.threebtn.x = 10;
            }
            this.threebtn.y = p.y;
            bp.addChild(this.threebtn);
         }
         else
         {
            this.threebtn.x = 25;
            this.threebtn.y = 25;
            this.addChild(this.threebtn);
         }
      }
      
      private function usezb() : void
      {
         var _loc1_:MyEquipObj = null;
         var _loc2_:BackPack = this.getBackPack();
         if(_loc2_ && this.sobj)
         {
            _loc1_ = this.sobj.getMyEquipObj();
            this.removeSobj();
            _loc2_.equip(_loc1_.type,_loc1_);
         }
      }
      
      private function getBackPack() : BackPack
      {
         var _loc1_:* = this;
         while(_loc1_)
         {
            if(_loc1_ is BackPack)
            {
               return _loc1_ as BackPack;
            }
            _loc1_ = _loc1_.parent;
         }
         return null;
      }
   }
}
