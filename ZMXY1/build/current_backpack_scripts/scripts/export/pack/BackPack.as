package export.pack
{
   import base.*;
   import config.*;
   import export.hero.*;
   import flash.display.*;
   import flash.events.*;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import my.*;
   import user.*;
   
   public class BackPack extends Sprite
   {
       
      
      private var gc:Config;
      
      private var gzSprite:Sprite;

      private var sellButton:Sprite;

      private var sellMenu:Sprite;
      
      public var btn_dj:SimpleButton;
      
      public var btn_zb:SimpleButton;
      
      public var btn_close:SimpleButton;
      
      public var mc_exp:MovieClip;
      
      public var txt_name:TextField;
      
      public var txt_hp:TextField;
      
      public var txt_mp:TextField;
      
      public var txt_att:TextField;
      
      public var txt_def:TextField;
      
      public var txt_baoji:TextField;
      
      public var txt_sb:TextField;
      
      public var txt_hx:TextField;
      
      public var txt_hl:TextField;
      
      public var txt_lh:TextField;
      
      public var txt_zg:TextField;
      
      public var txt_exp:TextField;
      
      public var zbwq:Sprite;
      
      public var zbsp:Sprite;
      
      public var zbfj:Sprite;
      
      public var zbfb:Sprite;
      
      public var levelmc:MovieClip;
      
      public var personmc:MovieClip;
      
      private var packNum:uint = 1;
      
      private var hero:BaseHero;
      
      private var player:User;
      
      public function BackPack()
      {
         super();
         this.gc = Config.getInstance();
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
      }
      
      public function setpack(param1:uint) : void
      {
         this.packNum = param1;
         this.hero = this.gc["hero" + this.packNum] as BaseHero;
         this.player = this.gc["player" + this.packNum] as User;
      }
      
      private function refreshZhangong(param1:Event) : void
      {
         this.txt_zg.text = this.gc.gongxun + "";
      }
      
      public function setInfoTxt() : void
      {
         this.personmc.gotoAndStop(this.hero.roleName);
         this.levelmc.gotoAndStop(this.hero.roleProperies.getLevel());
         this.mc_exp.gotoAndStop(Math.round(30 * this.hero.roleProperies.getExper() / this.hero.roleProperies.getExp()));
         if(this.gc.logInfo && this.gc.logInfo.name)
         {
            this.txt_name.text = this.gc.logInfo.name;
         }
         else
         {
            this.txt_name.text = this.hero.roleName;
         }
         this.txt_hp.text = this.hero.roleProperies.getHHP() + " / " + this.hero.roleProperies.getSHHP();
         this.txt_mp.text = this.hero.roleProperies.getMMP() + " / " + this.hero.roleProperies.getSMMP();
         this.txt_exp.text = this.hero.roleProperies.getExper() + " / " + this.hero.roleProperies.getExp();
         if(this.hero.roleProperies.baselowerpower != this.hero.roleProperies.baseuppower)
         {
            this.txt_att.text = this.hero.roleProperies.baselowerpower + this.hero.roleProperies.baseadd * (this.hero.roleProperies.getLevel() - 1) + this.hero.roleProperies.getaddPower() + "~" + (this.hero.roleProperies.baseuppower + this.hero.roleProperies.baseadd * (this.hero.roleProperies.getLevel() - 1) + this.hero.roleProperies.getaddPower());
         }
         else
         {
            this.txt_att.text = this.hero.roleProperies.baselowerpower + this.hero.roleProperies.baseadd * (this.hero.roleProperies.getLevel() - 1) + this.hero.roleProperies.getaddPower() + "";
         }
         this.txt_baoji.text = Math.round(this.hero.roleProperies.getCrit() * 100) + " %";
         this.txt_def.text = this.hero.roleProperies.getDefense() + "";
         this.txt_sb.text = Math.round(this.hero.roleProperies.getMiss() * 100) + " %";
         this.txt_hx.text = this.hero.roleProperies.getHx() + "";
         this.txt_hl.text = this.hero.roleProperies.getHl() + "";
         this.txt_lh.text = this.hero.getPlayer().protectedObject.lhValue + "";
         this.refreshZhangong(null);
         AUtils.checkLoadOK(this.personmc,this.updateRoleShow);
      }
      
      private function updateRoleShow() : void
      {
         if(this.hero is Role1)
         {
            this.changeWKShowEquip();
         }
         else if(this.hero is Role2)
         {
            this.changeTSShowEquip();
         }
      }
      
      private function added(param1:Event) : void
      {
         this.mc_exp.stop();
         this.curequip();
         this.setInfoTxt();
         this.btn_dj.addEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_zb.addEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_close.addEventListener(MouseEvent.CLICK,this.close);
         this.createSellCombo();
         this.btn_zb.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
         MainGame.getInstance().stopGame();
         this.gc.eventManger.addEventListener("refreshZhangong",this.refreshZhangong);
      }
      
      private function removed(param1:Event) : void
      {
         this.btn_dj.removeEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_zb.removeEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_close.removeEventListener(MouseEvent.CLICK,this.close);
         if(this.sellButton)
         {
            this.sellButton.removeEventListener(MouseEvent.CLICK,this.toggleSellMenu);
            if(this.sellButton.parent)
            {
               this.sellButton.parent.removeChild(this.sellButton);
            }
            this.sellButton = null;
         }
         if(this.sellMenu)
         {
            if(this.sellMenu.parent)
            {
               this.sellMenu.parent.removeChild(this.sellMenu);
            }
            this.sellMenu = null;
         }
         this.gc.eventManger.removeEventListener("refreshZhangong",this.refreshZhangong);
      }
      
      private function selectType(param1:MouseEvent) : void
      {
         this.closeSellMenu();
         if(this.gzSprite && contains(this.gzSprite))
         {
            this.removeChild(this.gzSprite);
            this.gzSprite = null;
         }
         this.gzSprite = new Sprite();
         this.gzSprite.x = 484.3;
         this.gzSprite.y = 120.35;
         this.addChildAt(this.gzSprite,this.numChildren - 6);
         switch(param1.currentTarget.name)
         {
            case "btn_dj":
               this.drawgz(this.gc.sdList,true);
               break;
            case "btn_zb":
               this.drawgz(this.player.zblist,false);
         }
         this.bringSellUiToFront();
      }

      private function createSellCombo() : void
      {
         var format:TextFormat;
         var label:TextField;
         if(this.sellButton != null)
         {
            return;
         }
         this.sellButton = new Sprite();
         this.sellButton.name = "oneKeySellCombo";
         this.sellButton.buttonMode = true;
         this.sellButton.mouseChildren = false;
         this.sellButton.graphics.lineStyle(1,0xD8B35A);
         this.sellButton.graphics.beginFill(0x5A2020,0.96);
         this.sellButton.graphics.drawRoundRect(0,0,132,34,5,5);
         this.sellButton.graphics.endFill();
         format = new TextFormat();
         format.font = "_sans";
         format.color = 0xFFF0B0;
         format.size = 15;
         format.bold = true;
         format.align = "center";
         label = new TextField();
         label.selectable = false;
         label.mouseEnabled = false;
         label.embedFonts = false;
         label.width = 132;
         label.height = 28;
         label.y = 5;
         label.text = "一键出售";
         label.setTextFormat(format);
         this.sellButton.addChild(label);
         this.sellButton.graphics.lineStyle(1,0xD8B35A);
         this.sellButton.graphics.beginFill(0xD8B35A,1);
         this.sellButton.graphics.moveTo(113,14);
         this.sellButton.graphics.lineTo(123,14);
         this.sellButton.graphics.lineTo(118,20);
         this.sellButton.graphics.lineTo(113,14);
         this.sellButton.graphics.endFill();
         this.sellButton.x = 748;
         this.sellButton.y = 520;
         this.sellButton.addEventListener(MouseEvent.CLICK,this.toggleSellMenu);
         this.addChild(this.sellButton);
      }

      private function createSellMenu() : void
      {
         var qualities:Array = ["粗糙","普通","优秀","精良"];
         var colors:Array = [0xCCCCCC,0xFFFFFF,0x66FF66,0x66A8FF];
         var rowHeight:uint = 28;
         var row:Sprite = null;
         var format:TextFormat = null;
         var label:TextField = null;
         var i:uint = 0;
         this.sellMenu = new Sprite();
         this.sellMenu.name = "oneKeySellMenu";
         this.sellMenu.graphics.lineStyle(1,0xD8B35A);
         this.sellMenu.graphics.beginFill(0x241414,0.98);
         this.sellMenu.graphics.drawRect(0,0,132,rowHeight * qualities.length);
         this.sellMenu.graphics.endFill();
         while(i < qualities.length)
         {
            row = new Sprite();
            row.name = "sellQuality:" + qualities[i];
            row.buttonMode = true;
            row.mouseChildren = false;
            row.graphics.beginFill(i % 2 == 0 ? 0x3A2020 : 0x2E1818,0.98);
            row.graphics.drawRect(1,1,130,rowHeight - 2);
            row.graphics.endFill();
            row.y = i * rowHeight;
            format = new TextFormat();
            format.font = "_sans";
            format.color = colors[i];
            format.size = 14;
            format.bold = true;
            format.align = "center";
            label = new TextField();
            label.selectable = false;
            label.mouseEnabled = false;
            label.embedFonts = false;
            label.width = 132;
            label.height = 22;
            label.y = 4;
            label.text = qualities[i];
            label.setTextFormat(format);
            row.addChild(label);
            row.addEventListener(MouseEvent.CLICK,this.sellQualitySelected);
            this.sellMenu.addChild(row);
            i++;
         }
         this.sellMenu.x = 748;
         this.sellMenu.y = 520 - rowHeight * qualities.length - 2;
         this.addChild(this.sellMenu);
         this.bringSellUiToFront();
      }

      private function toggleSellMenu(param1:MouseEvent) : void
      {
         if(this.sellMenu)
         {
            this.closeSellMenu();
            return;
         }
         this.createSellMenu();
      }

      private function closeSellMenu() : void
      {
         if(this.sellMenu)
         {
            if(this.sellMenu.parent)
            {
               this.sellMenu.parent.removeChild(this.sellMenu);
            }
            this.sellMenu = null;
         }
      }

      private function bringSellUiToFront() : void
      {
         if(this.sellMenu && this.sellMenu.parent == this)
         {
            this.setChildIndex(this.sellMenu,this.numChildren - 1);
         }
         if(this.sellButton && this.sellButton.parent == this)
         {
            this.setChildIndex(this.sellButton,this.numChildren - 1);
         }
      }

      private function sellQualitySelected(param1:MouseEvent) : void
      {
         var prefix:String = "sellQuality:";
         var fullName:String = String(param1.currentTarget.name);
         var quality:String = "";
         if(fullName.indexOf(prefix) == 0)
         {
            quality = fullName.substr(prefix.length);
         }
         this.closeSellMenu();
         if(quality != "")
         {
            this.sellByQuality(quality);
         }
      }

      private function sellByQuality(param1:String) : void
      {
         var targetQuality:String = this.normalizeQuality(param1);
         var count:uint = 0;
         var total:uint = 0;
         var owner:User = this.hero != null ? this.hero.getPlayer() : this.player;
         var i:int = owner.zblist.length - 1;
         var item:* = null;
         var itemValue:uint = 0;
         while(i >= 0)
         {
            item = owner.zblist[i];
            if(item is MyEquipObj && this.normalizeQuality(MyEquipObj(item).quality) == targetQuality)
            {
               itemValue = uint(MyEquipObj(item).value);
               if(itemValue == 0)
               {
                  itemValue = this.qualitySoulValue(MyEquipObj(item).quality);
               }
               total += itemValue;
               owner.zblist.splice(i,1);
               count++;
            }
            i--;
         }
         if(count == 0)
         {
            this.gc.showFloatTip("没有可出售的" + targetQuality + "装备");
            return;
         }
         owner.protectedObject = AUtils.clone(owner.protectedObject);
         var currentSoul:Number = Number(owner.protectedObject.lhValue);
         var currentScore:Number = Number(owner.protectedObject.myscore);
         if(isNaN(currentSoul))
         {
            currentSoul = 0;
         }
         if(isNaN(currentScore))
         {
            currentScore = 0;
         }
         owner.protectedObject.lhValue = currentSoul + total;
         owner.protectedObject.myscore = currentScore + total;
         this.player = owner;
         this.btn_zb.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
         this.setInfoTxt();
         this.gc.showFloatTip("已出售 " + count + " 件，获得 " + total + " 灵魂");
      }

      private function normalizeQuality(param1:String) : String
      {
         return String(param1).split(" ").join("");
      }

      private function qualitySoulValue(param1:String) : uint
      {
         var value:String = this.normalizeQuality(param1);
         if(value == "优秀")
         {
            return 40;
         }
         if(value == "精良")
         {
            return 80;
         }
         if(value == "普通")
         {
            return 20;
         }
         return 10;
      }
      
      private function close(param1:*) : void
      {
         MainGame.getInstance().continueGame();
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function drawgz(param1:Array, param2:Boolean) : void
      {
         var _loc3_:PackThings = null;
         var _loc6_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         while(_loc5_ < 5)
         {
            _loc6_ = 0;
            while(_loc6_ < 5)
            {
               _loc3_ = AUtils.getNewObj("export.pack.PackThings") as PackThings;
               _loc3_.x = _loc6_ * (_loc3_.width + 7);
               _loc3_.y = _loc5_ * (_loc3_.height + 7);
               this.gzSprite.addChildAt(_loc3_,0);
               trace("list[t]:" + param1[_loc4_]);
               if(param1[_loc4_])
               {
                  _loc3_.setObj(param1[_loc4_],this.packNum,param2);
                  _loc4_++;
               }
               _loc6_++;
            }
            _loc5_++;
         }
      }
      
      public function equip(param1:String, param2:MyEquipObj) : *
      {
         var _loc3_:ShowObj = null;
         var _loc4_:int = 0;
         var slot:Sprite = this[param1] as Sprite;
         if(!slot || !param2 || !this.hero || !this.player)
         {
            this.gc.showFloatTip("无法装备该物品");
            return;
         }
         if(slot.getChildByName("curzb") != null)
         {
            _loc3_ = slot.getChildByName("curzb");
            slot.removeChild(_loc3_);
            this.hero.roleProperies.removeEquip(_loc3_.getMyEquipObj());
            _loc4_ = this.player.curarray.indexOf(_loc3_.getMyEquipObj());
            if(_loc4_ != -1)
            {
               this.player.curarray.splice(_loc4_,1);
               this.player.zblist.push(_loc3_.getMyEquipObj());
            }
            _loc3_ = null;
            this.btn_zb.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
         }
         this.player.curarray.push(param2);
         this.hero.roleProperies.addEquip(param2);
         this.curequip();
         this.hero.changeEquip(this.player.getEquipNum());
         this.setInfoTxt();
      }
      
      private function changeWKShowEquip() : void
      {
         var _loc1_:Object = this.player.getEquipNum();
         this.personmc["body"]["weapon1"].gotoAndStop(_loc1_.zbwq);
         this.personmc["body"]["cloth1"].gotoAndStop(_loc1_.zbfj);
         this.personmc["body"]["cloth2"].gotoAndStop(_loc1_.zbfj);
         this.personmc["body"]["cloth3"].gotoAndStop(_loc1_.zbfj);
         this.personmc["body"]["cloth4"].gotoAndStop(_loc1_.zbfj);
      }
      
      private function changeTSShowEquip() : void
      {
         var _loc1_:Object = this.player.getEquipNum();
         this.personmc["body"]["weapon1"].gotoAndStop(_loc1_.zbwq);
         this.personmc["body"]["cloth"].gotoAndStop(_loc1_.zbfj);
         this.personmc["body"]["head"].gotoAndStop(_loc1_.zbfj);
      }
      
      private function curequip() : void
      {
         var _loc2_:ShowObj = null;
         var _loc1_:uint = this.player.curarray.length;
         while(_loc1_-- > 0)
         {
            _loc2_ = new ShowObj(this.player.curarray[_loc1_],false);
            _loc2_.y = -2;
            if(this[this.player.curarray[_loc1_].type].numChildren <= 1)
            {
               this[this.player.curarray[_loc1_].type].addChild(_loc2_);
            }
         }
      }
   }
}
