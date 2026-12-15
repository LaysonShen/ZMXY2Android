package export.pack
{
   import config.*;
   import flash.display.*;
   import flash.events.*;
   import flash.filters.*;
   import flash.text.*;
   import my.MyEquipObj;
   
   public class AttributeCon extends Sprite
   {
      
      private var attributeObj:MyEquipObj;
      
      private var bg:Sprite;
      
      private var info:Sprite;
      
      private var i:uint = 0;
      
      private var bigw:uint = 0;
      
      private var localEquip:MyEquipObj;
      
      private var gc:Config;
      
      public function AttributeCon(param1:MyEquipObj)
      {
         this.bg = new Sprite();
         this.info = new Sprite();
         super();
         this.gc = Config.getInstance();
         this.attributeObj = param1;
         this.localEquip = this.gc.allEquip.findByName(this.attributeObj.fillName);
         this.mouseEnabled = false;
         this.mouseChildren = false;
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
      }
      
      private function added(param1:Event) : void
      {
         this.drawInfo();
         this.drawbg();
         if(this.getChildIndex(this.bg) > this.getChildIndex(this.info))
         {
            this.swapChildren(this.bg,this.info);
         }
      }
      
      private function removed(param1:Event) : void
      {
      }
      
      private function drawInfo() : void
      {
         this.addChild(this.info);
         this.info.x = 15;
         this.info.y = 10;
         var _loc1_:TextFormat = new TextFormat();
         var _loc2_:TextField = new TextField();
         _loc1_.color = this.attributeObj.color;
         _loc1_.size = 16;
         _loc1_.font = "_sans";
         _loc1_.bold = true;
         _loc2_.embedFonts = false;
         _loc2_.mouseEnabled = false;
         if(this.attributeObj.getStrengthValue() == 0)
         {
            _loc2_.text = this.localEquip.ename;
         }
         else
         {
            _loc2_.text = this.localEquip.ename + "(+" + this.attributeObj.getStrengthValue() + ")";
         }
         _loc2_.setTextFormat(_loc1_);
         _loc2_.height = 25;
         _loc2_.width = _loc2_.textWidth + 10;
         ++this.i;
         if(this.attributeObj.quality != "")
         {
            this.drawpz("品质",this.attributeObj.color,this.attributeObj.quality);
         }
         if(this.attributeObj.user != "")
         {
            this.drawpz("类型",16777215,this.attributeObj.etype + "·" + this.attributeObj.user);
         }
         else
         {
            this.drawpz("类型",16777215,this.attributeObj.etype);
         }
         if(this.attributeObj.getELevel() != 0)
         {
            this.drawpz("等级",16777215,"Lv." + this.attributeObj.getELevel());
         }
         if(this.attributeObj.getEUpdata() != 0)
         {
            this.drawpz("成长率",16777215,this.attributeObj.getEUpdata() + "");
         }
         if(this.attributeObj.getWX() != "")
         {
            this.drawpz("五行",16777215,this.attributeObj.getWX());
         }
         this.drawAttribute();
         this.drawInstruction();
         this.drawValue();
         this.info.addChild(_loc2_);
      }
      
      private function drawpz(param1:String, param2:*, param3:String) : void
      {
         var _loc4_:TextFormat = new TextFormat();
         var _loc5_:TextField = new TextField();
         _loc4_.color = 0;
         _loc4_.size = 16;
         _loc4_.font = "_sans";
         _loc4_.bold = true;
         _loc5_.embedFonts = false;
         _loc5_.mouseEnabled = false;
         _loc5_.filters = [this.GlowEffect()];
         _loc5_.text = param1;
         _loc5_.setTextFormat(_loc4_);
         _loc5_.y = this.i * 25;
         _loc5_.height = 25;
         _loc5_.width = _loc5_.textWidth + 10;
         if(this.bigw < _loc5_.width)
         {
            this.bigw = _loc5_.width;
         }
         this.info.addChild(_loc5_);
         var _loc6_:Sprite;
         (_loc6_ = new Sprite()).x = _loc5_.x + _loc5_.width - 4;
         _loc6_.y = _loc5_.y + _loc5_.height - 6;
         _loc6_.graphics.lineStyle(2,16777215);
         _loc6_.graphics.lineGradientStyle(GradientType.LINEAR,[16777215,16777215],[1,0],[120,255]);
         _loc6_.graphics.moveTo(0,0);
         _loc6_.graphics.lineTo(80,0);
         this.info.addChild(_loc6_);
         var _loc7_:TextFormat = new TextFormat();
         var _loc8_:TextField = new TextField();
         _loc7_.color = param2;
         _loc7_.size = 16;
         _loc7_.font = "_sans";
         _loc7_.bold = true;
         _loc8_.embedFonts = false;
         _loc8_.mouseEnabled = false;
         _loc8_.text = "  " + param3;
         _loc8_.setTextFormat(_loc7_);
         _loc8_.x = _loc5_.x + _loc5_.width;
         _loc8_.y = _loc5_.y - 1;
         _loc8_.height = 25;
         _loc8_.width = _loc8_.textWidth + 10;
         if(this.bigw < _loc8_.width)
         {
            this.bigw = _loc8_.width;
         }
         this.info.addChild(_loc8_);
         ++this.i;
      }
      
      private function drawAttribute() : void
      {
         if(this.attributeObj.fillName != "t" && this.attributeObj.fillName != "c" && this.attributeObj.fillName != "ch")
         {
            if(int(this.attributeObj.ehp) != 0)
            {
               this.drawSimpleAttribute("生命:",int(this.attributeObj.ehp),this.attributeObj.strengthObj.shp);
            }
            if(int(this.attributeObj.emp) != 0)
            {
               this.drawSimpleAttribute("魔法:",int(this.attributeObj.emp),this.attributeObj.strengthObj.smp);
            }
            if(int(this.attributeObj.eatt) != 0)
            {
               this.drawSimpleAttribute("攻击:",int(this.attributeObj.eatt),this.attributeObj.strengthObj.satk);
            }
            if(int(this.attributeObj.edef) != 0)
            {
               this.drawSimpleAttribute("防御:",int(this.attributeObj.edef),this.attributeObj.strengthObj.sdef);
            }
            if(int(this.attributeObj.ecrit * 100) != 0 || int(this.attributeObj.strengthObj.scrit * 100) != 0)
            {
               this.drawSimpleAttribute("暴击:",AUtils.changeNumber(this.attributeObj.ecrit * 100,2) + "%",this.attributeObj.strengthObj.scrit * 100);
            }
            if(int(this.attributeObj.emiss * 100) != 0 || int(this.attributeObj.strengthObj.smiss * 100) != 0)
            {
               this.drawSimpleAttribute("闪避:",AUtils.changeNumber(this.attributeObj.emiss * 100,2) + "%",this.attributeObj.strengthObj.smiss * 100);
            }
            if(int(this.attributeObj.eahp) != 0 || int(this.attributeObj.strengthObj.sehp) != 0)
            {
               this.drawSimpleAttribute("回血:",int(this.attributeObj.eahp),this.attributeObj.strengthObj.sehp);
            }
            if(int(this.attributeObj.eamp) != 0 || int(this.attributeObj.strengthObj.semp) != 0)
            {
               this.drawSimpleAttribute("回魔:",int(this.attributeObj.eamp),this.attributeObj.strengthObj.semp);
            }
            if(int(this.attributeObj.eatblood * 100) != 0)
            {
               this.drawSimpleAttribute("吸血:",AUtils.changeNumber(this.attributeObj.eatblood * 100,2) + "%",this.attributeObj.strengthObj.sebol * 100);
            }
            if(int(this.attributeObj.magicdef * 100) != 0)
            {
               this.drawSimpleAttribute("魔抗:",AUtils.changeNumber(this.attributeObj.magicdef * 100,2) + "%",this.attributeObj.strengthObj.smdef * 100);
            }
            if(int(this.attributeObj.deephit * 100) != 0)
            {
               this.drawSimpleAttribute("重击:",AUtils.changeNumber(this.attributeObj.deephit * 100,2) + "%",this.attributeObj.strengthObj.sdhit * 100);
            }
         }
      }
      
      private function drawSimpleAttribute(param1:String, param2:*, param3:int = 0, param4:uint = 0) : void
      {
         var _loc5_:TextFormat;
         (_loc5_ = new TextFormat()).color = 16750899;
         _loc5_.size = 16;
         _loc5_.font = "_sans";
         _loc5_.bold = true;
         var _loc6_:TextField = new TextField();
         _loc6_.embedFonts = false;
         _loc6_.mouseEnabled = false;
         if(param3 == 0)
         {
            _loc6_.text = param1 + " " + param2;
         }
         else if(param3 > 0)
         {
            _loc6_.text = param1 + " " + param2 + "(+" + param3 + ")";
         }
         else
         {
            _loc6_.text = param1 + " " + param2 + "(" + param3 + ")";
         }
         _loc6_.setTextFormat(_loc5_);
         _loc6_.y = this.i * 25;
         _loc6_.height = 25;
         _loc6_.width = _loc6_.textWidth + 12;
         this.info.addChild(_loc6_);
         ++this.i;
      }
      
      private function drawInstruction() : void
      {
         if(this.attributeObj.instruction == null || String(this.attributeObj.instruction).length == 0)
         {
            return;
         }
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = 16777215;
         _loc1_.size = 14;
         _loc1_.font = "_sans";
         _loc1_.bold = true;
         var _loc2_:TextField = new TextField();
         _loc2_.embedFonts = false;
         _loc2_.mouseEnabled = false;
         _loc2_.wordWrap = true;
         _loc2_.multiline = true;
         _loc2_.width = 300;
         _loc2_.text = this.localEquip.instruction;
         _loc2_.setTextFormat(_loc1_);
         _loc2_.y = this.i * 25;
         _loc2_.height = _loc2_.textHeight + 12;
         this.info.addChild(_loc2_);
         var _loc3_:uint = Math.ceil(_loc2_.height / 25);
         this.i += _loc3_;
      }
      
      private function drawValue() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = 16750899;
         _loc1_.size = 14;
         _loc1_.font = "_sans";
         _loc1_.bold = true;
         var _loc2_:TextField = new TextField();
         _loc2_.embedFonts = false;
         _loc2_.mouseEnabled = false;
         _loc2_.text = "价值 : " + int(this.attributeObj.value) + " 灵魂";
         _loc2_.setTextFormat(_loc1_);
         _loc2_.y = this.i * 25;
         _loc2_.height = _loc2_.textHeight + 10;
         _loc2_.width = 300;
         this.info.addChild(_loc2_);
      }
      
      private function drawbg() : void
      {
         this.addChild(this.bg);
         this.bg.graphics.lineStyle(1,16777215);
         this.bg.graphics.beginFill(0,0.88);
         this.bg.graphics.drawRoundRect(0,0,340,Math.max(86,this.info.height + 22),6,6);
         this.bg.graphics.endFill();
      }
      
      private function GlowEffect() : GlowFilter
      {
         return new GlowFilter(16777215,1,2,2,3,BitmapFilterQuality.HIGH,false,false);
      }
   }
}
