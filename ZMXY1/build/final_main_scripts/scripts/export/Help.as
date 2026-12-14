package export
{
   import flash.display.Shape;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class Help extends Sprite
   {
       
      
      public var btnback:SimpleButton;
      
      public function Help()
      {
         super();
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
      }
      
      private function added(param1:*) : void
      {
         var _zmxi:int = 0;
         var _zmxs:* = undefined;
         var _zmxr:* = undefined;
         var _zmxsh:Shape = null;
         var _zmxyArr:Array = new Array();
         _zmxyArr.push(this.btnback);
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
         this.btnback.addEventListener(MouseEvent.CLICK,this.backClick);
      }
      
      private function removed(param1:*) : void
      {
         this.btnback.removeEventListener(MouseEvent.CLICK,this.backClick);
      }
      
      private function backClick(param1:*) : void
      {
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
   }
}
