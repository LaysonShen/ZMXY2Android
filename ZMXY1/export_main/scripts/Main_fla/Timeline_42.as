package Main_fla
{
   import export.*;
   import flash.accessibility.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.media.*;
   import flash.net.*;
   import flash.net.drm.*;
   import flash.system.*;
   import flash.text.*;
   import flash.text.ime.*;
   import flash.ui.*;
   import flash.utils.*;
   
   public dynamic class Timeline_42 extends MovieClip
   {
       
      
      public function Timeline_42()
      {
         super();
         addFrameScript(519,this.frame520);
      }
      
      function frame520() : *
      {
         if(this.parent)
         {
            CueMovieClip(this.parent).gotoNext();
         }
      }
   }
}
