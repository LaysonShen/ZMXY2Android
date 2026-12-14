package export.pack
{
   import config.*;
   import flash.geom.Point;
   import flash.display.Sprite;
   import flash.events.*;
   import flash.utils.Timer;
   import my.MyEquipObj;
   
   public class ShowObj extends Sprite
   {
       
      
      private var tubiao;
      
      private var myEquipObj:MyEquipObj;
      
      private var mianban:AttributeCon;
      
      private var isGongxun:Boolean;
      
      private var gc:Config;
      
      private var pressTimer:Timer;
      
      private var longPressed:Boolean = false;

      private static var activePanel:AttributeCon;
      
      public function ShowObj(param1:*, param2:Boolean)
      {
         super();
         this.isGongxun = param2;
         this.gc = Config.getInstance();
         this.name = "curzb";
         this.myEquipObj = param1;
         this.tubiao = AUtils.getImageObj(this.myEquipObj.fillName);
         addChild(this.tubiao);
         this.buttonMode = true;
         this.pressTimer = new Timer(500,1);
         this.pressTimer.addEventListener(TimerEvent.TIMER,this.onLongPress);
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
      }
      
      private function added(param1:*) : void
      {
         this.addEventListener(MouseEvent.ROLL_OVER,this.showattribute);
         this.addEventListener(MouseEvent.MOUSE_DOWN,this.onPressDown);
         this.addEventListener(MouseEvent.MOUSE_UP,this.onPressUp);
         this.addEventListener(MouseEvent.CLICK,this.onClick);
      }
      
      private function removed(param1:*) : void
      {
         this.removeEventListener(MouseEvent.ROLL_OVER,this.showattribute);
         this.removeEventListener(MouseEvent.MOUSE_DOWN,this.onPressDown);
         this.removeEventListener(MouseEvent.MOUSE_UP,this.onPressUp);
         this.removeEventListener(MouseEvent.CLICK,this.onClick);
         this.pressTimer.stop();
         this.pulbiremoved();
      }
      
      private function onPressDown(param1:MouseEvent) : void
      {
         this.longPressed = false;
         this.pressTimer.reset();
         this.pressTimer.start();
      }
      
      private function onPressUp(param1:MouseEvent) : void
      {
         this.pressTimer.stop();
      }
      
      private function onLongPress(param1:TimerEvent) : void
      {
         this.pressTimer.stop();
         this.longPressed = true;
         this.pulbiremoved();
         closeActivePanel();
         if(this.parent)
         {
            dispatchEvent(new Event("zmxyLongPress",true));
         }
      }
      
      private function onClick(param1:MouseEvent) : void
      {
         if(!this.longPressed)
         {
            this.showattribute(param1);
         }
      }
      
      private function showattribute(param1:*) : void
      {
         this.pulbiremoved();
         closeActivePanel();
         this.mianban = new AttributeCon(this.myEquipObj,this.isGongxun);
         var bp:BackPack = this.getBackPack();
         if(bp != null)
         {
            closeAttributePanels(bp);
            var p:Point = this.localToGlobal(new Point(25,30));
            p = bp.globalToLocal(p);
            this.mianban.x = p.x + 370 > 940 ? p.x - 390 : p.x;
            if(this.mianban.x < 10)
            {
               this.mianban.x = 10;
            }
            this.mianban.y = p.y;
            bp.addChild(this.mianban);
            activePanel = this.mianban;
         }
         else
         {
            this.mianban.x = 25;
            this.mianban.y = 30;
            addChild(this.mianban);
         }
      }
      
      private function removeattribute(param1:*) : void
      {
         this.pulbiremoved();
      }
      
      public function pulbiremoved() : void
      {
         if(this.mianban)
         {
            if(this.mianban.parent)
            {
               this.mianban.parent.removeChild(this.mianban);
            }
            if(activePanel == this.mianban)
            {
               activePanel = null;
            }
            this.mianban = null;
         }
      }

      private static function closeActivePanel() : void
      {
         if(activePanel && activePanel.parent)
         {
            activePanel.parent.removeChild(activePanel);
         }
         activePanel = null;
      }

      private static function closeAttributePanels(param1:BackPack) : void
      {
         var _loc2_:int = param1.numChildren - 1;
         while(_loc2_ >= 0)
         {
            if(param1.getChildAt(_loc2_) is AttributeCon)
            {
               param1.removeChildAt(_loc2_);
            }
            _loc2_--;
         }
         activePanel = null;
      }

      private function getBackPack() : BackPack
      {
         var _loc1_:* = this.parent;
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
      
      public function getMyEquipObj() : MyEquipObj
      {
         return this.myEquipObj;
      }

      public function isLongPressed() : Boolean
      {
         return this.longPressed;
      }
      
      public function getmianban() : AttributeCon
      {
         return this.mianban;
      }
   }
}
