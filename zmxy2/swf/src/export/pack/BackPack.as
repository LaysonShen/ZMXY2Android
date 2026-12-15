package export.pack
{
   import base.*;
   import config.*;
   import event.CommonEvent;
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
      
      public var btn_rw:SimpleButton;
      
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
      
      public var zbsz:Sprite;
      
      public var zbcb:Sprite;
      
      public var levelmc:MovieClip;
      
      public var personmc:MovieClip;
      
      private var packNum:uint = 1;
      
      private var which:uint = 1;
      
      private var hero:BaseHero;
      
      private var player:User;
      
      public function BackPack()
      {
         super();
         this.gc = Config.getInstance();
         this.addEventListener(Event.ADDED_TO_STAGE,this.added,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removed,false,0,true);
         this.txt_name.selectable = false;
         this.txt_hp.selectable = false;
         this.txt_mp.selectable = false;
         this.txt_att.selectable = false;
         this.txt_def.selectable = false;
         this.txt_baoji.selectable = false;
         this.txt_sb.selectable = false;
         this.txt_hx.selectable = false;
         this.txt_hl.selectable = false;
         this.txt_lh.selectable = false;
         this.txt_zg.selectable = false;
         this.txt_exp.selectable = false;
      }
      
      public function getUser() : User
      {
         return this.player;
      }
      
      public function setpack(param1:uint) : void
      {
         this.packNum = param1;
         this.hero = this.gc["hero" + this.packNum] as BaseHero;
         this.player = this.gc["player" + this.packNum] as User;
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
         this.txt_att.text = String(this.hero.roleProperies.getPower());
         this.txt_baoji.text = Math.round(this.hero.roleProperies.getCrit() * 100) + " %";
         this.txt_def.text = Math.round(this.hero.roleProperies.getDefense()) + "";
         this.txt_sb.text = Math.round(this.hero.roleProperies.getMiss() * 100) + " %";
         this.txt_hx.text = this.hero.roleProperies.getHx() + "";
         this.txt_hl.text = this.hero.roleProperies.getHl() + "";
         this.txt_lh.text = int(this.hero.getPlayer().protectedObject.lhValue) + "";
         this.txt_zg.text = this.gc.gongxun + "";
      }
      
      private function added(param1:Event) : void
      {
         trace("backpack--added");
         this.mc_exp.stop();
         this.curequip();
         this.setInfoTxt();
         this.btn_rw.addEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_dj.addEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_zb.addEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_close.addEventListener(MouseEvent.CLICK,this.close);
         this.createSellCombo();
         this.btn_zb.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
         this.zbsz.addEventListener(MouseEvent.CLICK,this.szClick);
         this.zbcb.addEventListener(MouseEvent.CLICK,this.cbClick);
         this.gc.eventManger.addEventListener("STRENGTHSUTRAOVER",this.strengthSutraOver);
         this.gc.eventManger.addEventListener("ISNOTENOUGH",this.isNotEnough);
         this.gc.eventManger.addEventListener("REFRESHBACKPACK",this.refreshBackPack);
         MainGame.getInstance().stopGame();
      }
      
      private function removed(param1:Event) : void
      {
         this.closeSellMenu();
         if(this.sellButton != null)
         {
            this.sellButton.removeEventListener(MouseEvent.CLICK,this.toggleSellMenu);
            if(this.sellButton.parent)
            {
               this.sellButton.parent.removeChild(this.sellButton);
            }
            this.sellButton = null;
         }
         this.btn_rw.removeEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_dj.removeEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_zb.removeEventListener(MouseEvent.CLICK,this.selectType);
         this.btn_close.removeEventListener(MouseEvent.CLICK,this.close);
         this.zbsz.removeEventListener(MouseEvent.CLICK,this.szClick);
         this.zbcb.removeEventListener(MouseEvent.CLICK,this.cbClick);
         this.gc.eventManger.removeEventListener("STRENGTHSUTRAOVER",this.strengthSutraOver);
         this.gc.eventManger.removeEventListener("ISNOTENOUGH",this.isNotEnough);
         this.gc.eventManger.removeEventListener("REFRESHBACKPACK",this.refreshBackPack);
         this.hero = null;
         this.player = null;
      }
      
      private function isNotEnough(param1:CommonEvent) : void
      {
         this.gc.ts.setTxt("数量不够");
         this.addChild(this.gc.ts);
      }
      
      private function refreshBackPack(param1:CommonEvent) : void
      {
         if(this.gzSprite && contains(this.gzSprite))
         {
            this.removeChild(this.gzSprite);
            this.gzSprite = null;
         }
         this.gzSprite = new Sprite();
         this.gzSprite.x = 484.3;
         this.gzSprite.y = 120.35;
         this.addChildAt(this.gzSprite,this.numChildren - 8);
         if(this.which == 3)
         {
            this.drawgz(this.player.rwlist);
         }
         else if(this.which == 2)
         {
            this.drawgz(this.player.djlist);
         }
         else if(this.which == 1)
         {
            this.drawgz(this.player.zblist);
         }
         this.bringSellUiToFront();
      }
      
      private function strengthSutraOver(param1:CommonEvent) : void
      {
         if(param1.data == 1)
         {
            this.gc.ts.setTxt("五毒兽技能强化成功");
         }
         else if(param1.data == -1)
         {
            this.gc.ts.setTxt("您没有装备五毒兽");
         }
         else if(param1.data == 2)
         {
            this.gc.ts.setTxt("五毒兽技能已经强化");
         }
         this.addChild(this.gc.ts);
      }
      
      private function szClick(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc2_:ShowObj = this.zbsz.getChildByName("curzb") as ShowObj;
         if(_loc2_)
         {
            this.zbsz.removeChild(_loc2_);
            this.player.rwlist.push(_loc2_.getMyEquipObj());
            _loc3_ = this.player.curarray.indexOf(_loc2_.getMyEquipObj());
            this.player.curarray.splice(_loc3_,1);
            _loc2_ = null;
            if(this.which == 1)
            {
               this.btn_zb.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            }
            else if(this.which == 2)
            {
               this.btn_dj.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            }
            else if(this.which == 3)
            {
               this.btn_rw.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            }
            this.hero.changeEquip(this.player.getEquipNum());
         }
      }
      
      private function cbClick(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc2_:ShowObj = this.zbcb.getChildByName("curzb") as ShowObj;
         if(_loc2_)
         {
            this.zbcb.removeChild(_loc2_);
            this.player.rwlist.push(_loc2_.getMyEquipObj());
            _loc3_ = this.player.curarray.indexOf(_loc2_.getMyEquipObj());
            this.player.curarray.splice(_loc3_,1);
            this.hero.roleProperies.removeEquip(_loc2_.getMyEquipObj());
            _loc2_ = null;
            if(this.which == 1)
            {
               this.btn_zb.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            }
            else if(this.which == 2)
            {
               this.btn_dj.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            }
            else if(this.which == 3)
            {
               this.btn_rw.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            }
            this.hero.changeEquip(this.player.getEquipNum());
            this.setInfoTxt();
         }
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
         this.addChildAt(this.gzSprite,this.numChildren - 8);
         switch(param1.currentTarget.name)
         {
            case "btn_rw":
               this.which = 3;
               this.drawgz(this.player.rwlist);
               break;
            case "btn_dj":
               this.which = 2;
               this.drawgz(this.player.djlist);
               break;
            case "btn_zb":
               this.which = 1;
               this.drawgz(this.player.zblist);
         }
         this.bringSellUiToFront();
      }
      
      private function createSellCombo() : void
      {
         var format:TextFormat = null;
         var label:TextField = null;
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
         this.sellButton.graphics.drawRoundRect(0,0,130,32,5,5);
         this.sellButton.graphics.endFill();
         format = new TextFormat();
         format.font = "_sans";
         format.color = 0xFFF0B0;
         format.size = 14;
         format.bold = true;
         format.align = "center";
         label = new TextField();
         label.selectable = false;
         label.mouseEnabled = false;
         label.embedFonts = false;
         label.width = 130;
         label.height = 26;
         label.y = 5;
         label.text = "一键出售";
         label.setTextFormat(format);
         this.sellButton.addChild(label);
         this.sellButton.graphics.lineStyle(1,0xD8B35A);
         this.sellButton.graphics.beginFill(0xD8B35A,1);
         this.sellButton.graphics.moveTo(110,12);
         this.sellButton.graphics.lineTo(120,12);
         this.sellButton.graphics.lineTo(115,18);
         this.sellButton.graphics.lineTo(110,12);
         this.sellButton.graphics.endFill();
         this.sellButton.x = 636;
         this.sellButton.y = 48;
         this.sellButton.addEventListener(MouseEvent.CLICK,this.toggleSellMenu);
         this.addChild(this.sellButton);
      }
      
      private function createSellMenu() : void
      {
         var qualities:Array = ["粗糙","普通","优秀"];
         var colors:Array = [0xCCCCCC,0xFFFFFF,0x66FF66];
         var rowHeight:uint = 28;
         var row:Sprite = null;
         var format:TextFormat = null;
         var label:TextField = null;
         var i:uint = 0;
         this.sellMenu = new Sprite();
         this.sellMenu.name = "oneKeySellMenu";
         this.sellMenu.graphics.lineStyle(1,0xD8B35A);
         this.sellMenu.graphics.beginFill(0x241414,0.98);
         this.sellMenu.graphics.drawRect(0,0,130,rowHeight * qualities.length);
         this.sellMenu.graphics.endFill();
         while(i < qualities.length)
         {
            row = new Sprite();
            row.name = "sellQuality:" + qualities[i];
            row.buttonMode = true;
            row.mouseChildren = false;
            row.graphics.beginFill(i % 2 == 0 ? 0x3A2020 : 0x2E1818,0.98);
            row.graphics.drawRect(1,1,128,rowHeight - 2);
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
            label.width = 130;
            label.height = 22;
            label.y = 4;
            label.text = qualities[i];
            label.setTextFormat(format);
            row.addChild(label);
            row.addEventListener(MouseEvent.CLICK,this.sellQualitySelected);
            this.sellMenu.addChild(row);
            i++;
         }
         this.sellMenu.x = 636;
         this.sellMenu.y = 82;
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
         var total:Number = 0;
         var owner:User = this.hero != null ? this.hero.getPlayer() : this.player;
         if(owner == null || owner.zblist == null)
         {
            return;
         }
         var i:int = owner.zblist.length - 1;
         var item:* = null;
         var itemValue:Number = 0;
         while(i >= 0)
         {
            item = owner.zblist[i];
            if(item is MyEquipObj && this.normalizeQuality(item.quality) == targetQuality && (!owner.curarray || owner.curarray.indexOf(item) < 0))
            {
               itemValue = Number(item.value);
               if(isNaN(itemValue) || itemValue <= 0)
               {
                  itemValue = this.fallbackQualityValue(targetQuality);
               }
               total += itemValue;
               owner.zblist.splice(i,1);
               count++;
            }
            i--;
         }
         if(count == 0)
         {
            this.gc.ts.setTxt("没有可出售的" + targetQuality + "装备");
            this.addChild(this.gc.ts);
            this.bringSellUiToFront();
            return;
         }
         owner.protectedObject = AUtils.clone(owner.protectedObject);
         var currentSoul:Number = Number(owner.protectedObject.lhValue);
         if(isNaN(currentSoul))
         {
            currentSoul = 0;
         }
         var currentScore:Number = Number(owner.protectedObject.myscore);
         if(isNaN(currentScore))
         {
            currentScore = 0;
         }
         owner.protectedObject.lhValue = currentSoul + total;
         owner.protectedObject.myscore = currentScore + total;
         this.player = owner;
         this.refreshBackPack(null);
         this.setInfoTxt();
         this.gc.ts.setTxt("已出售 " + count + " 件，获得 " + total + " 灵魂");
         this.addChild(this.gc.ts);
         this.bringSellUiToFront();
      }
      
      private function normalizeQuality(param1:String) : String
      {
         return String(param1).split(" ").join("");
      }
      
      private function fallbackQualityValue(param1:String) : Number
      {
         var value:String = this.normalizeQuality(param1);
         if(value == "优秀")
         {
            return 40;
         }
         if(value == "普通")
         {
            return 20;
         }
         return 10;
      }
            private function close(param1:*) : void
      {
         this.closeSellMenu();
         MainGame.getInstance().continueGame();
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function drawgz(param1:Array) : void
      {
         var _loc2_:PackThings = null;
         var _loc5_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         while(_loc4_ < 5)
         {
            _loc5_ = 0;
            while(_loc5_ < 5)
            {
               _loc2_ = AUtils.getNewObj("export.pack.PackThings") as PackThings;
               _loc2_.x = _loc5_ * (_loc2_.width + 7);
               _loc2_.y = _loc4_ * (_loc2_.height + 7);
               this.gzSprite.addChildAt(_loc2_,0);
               if(param1[_loc3_])
               {
                  _loc2_.setObj(param1[_loc3_],this.packNum,this.which);
                  _loc3_++;
               }
               _loc5_++;
            }
            _loc4_++;
         }
      }
      
      private function refreshSutra(param1:CommonEvent) : void
      {
         var _loc2_:ShowObj = null;
         if(this.zbfb.getChildByName("curzb") != null)
         {
            _loc2_ = this.zbfb.getChildByName("curzb") as ShowObj;
            _loc2_.setMyEquipObj(param1.data as MyEquipObj);
         }
      }
      
      public function equip(param1:String, param2:MyEquipObj) : *
      {
         var _loc3_:ShowObj = null;
         var _loc4_:int = 0;
         if(this[param1].getChildByName("curzb") != null)
         {
            _loc3_ = this[param1].getChildByName("curzb");
            this[param1].removeChild(_loc3_);
            this.hero.roleProperies.removeEquip(_loc3_.getMyEquipObj());
            _loc4_ = this.player.curarray.indexOf(_loc3_.getMyEquipObj());
            this.player.curarray.splice(_loc4_,1);
            if(_loc3_.getMyEquipObj().type == "zbsz" || _loc3_.getMyEquipObj().type == "zbcb")
            {
               this.player.rwlist.push(_loc3_.getMyEquipObj());
            }
            else
            {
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
      
      private function curequip() : void
      {
         var _loc2_:ShowObj = null;
         var _loc1_:uint = this.player.curarray.length;
         while(_loc1_-- > 0)
         {
            _loc2_ = new ShowObj(this.player.curarray[_loc1_]);
            _loc2_.y = -2;
            if(this[this.player.curarray[_loc1_].type].numChildren <= 1)
            {
               this[this.player.curarray[_loc1_].type].addChild(_loc2_);
            }
         }
      }
   }
}
