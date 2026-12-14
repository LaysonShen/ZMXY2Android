package export.pack
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import my.MyEquipObj;

   public class AttributeCon extends Sprite
   {
      private static const PANEL_WIDTH:Number = 340;
      private static const TEXT_WIDTH:Number = 300;

      private var attributeObj:MyEquipObj;
      private var bg:Sprite;
      private var info:Sprite;
      private var rowY:Number = 0;
      private var isGongxun:Boolean;

      public function AttributeCon(param1:MyEquipObj, param2:Boolean)
      {
         super();
         this.bg = new Sprite();
         this.info = new Sprite();
         this.mouseEnabled = false;
         this.mouseChildren = false;
         this.isGongxun = param2;
         this.attributeObj = param1;
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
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

      private function drawInfo() : void
      {
         this.addChild(this.info);
         this.info.x = 18;
         this.info.y = 10;
         this.info.mouseEnabled = false;
         this.info.mouseChildren = false;

         this.addText(this.attributeObj.ename,this.toColor(this.attributeObj.color),16,true,this.rowY,28);
         this.rowY += 29;

         this.addPair("品质",this.attributeObj.quality,this.toColor(this.attributeObj.color));
         var typeText:String = String(this.attributeObj.etype == null ? "" : this.attributeObj.etype);
         if(this.attributeObj.user != null && this.attributeObj.user != "")
         {
            typeText += " · " + this.attributeObj.user;
         }
         this.addPair("类型",typeText,0xFFFFFF);

         this.drawAttributes();
         this.drawInstruction();
         this.drawValue();
      }

      private function drawAttributes() : void
      {
         if(this.attributeObj.ehp != 0)
         {
            this.addPair("生命",this.attributeObj.ehp,0xF4B63A);
         }
         if(this.attributeObj.emp != 0)
         {
            this.addPair("魔法",this.attributeObj.emp,0xF4B63A);
         }
         if(this.attributeObj.eatt != 0)
         {
            this.addPair("攻击力",this.attributeObj.eatt,0xF4B63A);
         }
         if(this.attributeObj.edef != 0)
         {
            this.addPair("防御力",this.attributeObj.edef,0xF4B63A);
         }
         if(this.attributeObj.ecrit != 0)
         {
            this.addPair("暴击率",Math.round(this.attributeObj.ecrit * 100) + "%",0xF4B63A);
         }
         if(this.attributeObj.emiss != 0)
         {
            this.addPair("闪避率",Math.round(this.attributeObj.emiss * 100) + "%",0xF4B63A);
         }
         if(this.attributeObj.eahp != 0)
         {
            this.addPair("回血",this.attributeObj.eahp,0xF4B63A);
         }
         if(this.attributeObj.eamp != 0)
         {
            this.addPair("回魔",this.attributeObj.eamp,0xF4B63A);
         }
      }

      private function drawInstruction() : void
      {
         var intro:String = this.getInstruction();
         if(intro == "")
         {
            return;
         }
         this.addText("介绍：",0xFFFFFF,16,true,this.rowY,28);
         this.rowY += 25;
         this.addWrappedText(intro,0xFFFFFF,14,this.rowY);
      }

      private function getInstruction() : String
      {
         var intro:String = this.attributeObj.instruction;
         if(intro == null)
         {
            intro = "";
         }
         if(intro == "" && this.attributeObj.aStrengthen != null)
         {
            if(this.attributeObj.aStrengthen.description != undefined)
            {
               intro = String(this.attributeObj.aStrengthen.description);
            }
            else if(this.attributeObj.aStrengthen.instruction != undefined)
            {
               intro = String(this.attributeObj.aStrengthen.instruction);
            }
         }
         return intro;
      }

      private function drawValue() : void
      {
         if(this.isGongxun)
         {
            this.addPair("兑换",String(this.attributeObj.gongxun) + " 战功",0xF4B63A);
         }
         else
         {
            this.addPair("价值",String(this.attributeObj.value) + " 灵魂",0xF4B63A);
         }
      }

      private function addPair(param1:String, param2:*, param3:uint) : void
      {
         var valueText:String = param2 == null ? "" : String(param2);
         this.addText(param1 + "：" + valueText,param3,16,true,this.rowY,28);
         this.rowY += 25;
      }

      private function addText(param1:String, param2:uint, param3:int, param4:Boolean, param5:Number, param6:Number) : TextField
      {
         var format:TextFormat = new TextFormat();
         format.font = "_sans";
         format.color = param2;
         format.size = param3;
         format.bold = param4;

         var field:TextField = new TextField();
         field.selectable = false;
         field.mouseEnabled = false;
         field.embedFonts = false;
         field.wordWrap = false;
         field.multiline = false;
         field.autoSize = "none";
         field.width = TEXT_WIDTH;
         field.height = param6;
         field.x = 0;
         field.y = param5;
         field.text = param1 == null ? "" : param1;
         field.setTextFormat(format);
         this.info.addChild(field);
         return field;
      }

      private function addWrappedText(param1:String, param2:uint, param3:int, param4:Number) : void
      {
         var format:TextFormat = new TextFormat();
         format.font = "_sans";
         format.color = param2;
         format.size = param3;
         format.bold = true;

         var field:TextField = new TextField();
         field.selectable = false;
         field.mouseEnabled = false;
         field.embedFonts = false;
         field.wordWrap = true;
         field.multiline = true;
         field.autoSize = "none";
         field.width = TEXT_WIDTH;
         field.height = 28;
         field.x = 0;
         field.y = param4;
         field.text = param1 == null ? "" : param1;
         field.setTextFormat(format);
         var lineCount:int = Math.max(1,Math.ceil(field.text.length / 20));
         field.height = lineCount * 22 + 8;
         this.info.addChild(field);
         this.rowY += field.height + 4;
      }

      private function toColor(param1:*) : uint
      {
         if(param1 is Number || param1 is uint)
         {
            return uint(param1);
         }
         var text:String = String(param1 == null ? "0xFFFFFF" : param1);
         if(text.indexOf("0x") == 0 || text.indexOf("0X") == 0)
         {
            text = text.substr(2);
         }
         var parsed:Number = parseInt(text,16);
         return isNaN(parsed) ? 0xFFFFFF : uint(parsed);
      }

      private function drawbg() : void
      {
         this.addChild(this.bg);
         this.bg.mouseEnabled = false;
         this.bg.graphics.lineStyle(1,0xFFFFFF);
         this.bg.graphics.beginFill(0,0.78);
         this.bg.graphics.drawRoundRect(0,0,PANEL_WIDTH,this.rowY + 18,5,5);
         this.bg.graphics.endFill();
      }
   }
}
