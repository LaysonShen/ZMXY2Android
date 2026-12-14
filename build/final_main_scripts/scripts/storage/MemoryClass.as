package storage
{
   import base.*;
   import com.hexagonstar.util.debug.*;
   import config.*;
   import flash.display.*;
   import flash.events.*;
   import flash.net.*;
   import flash.text.*;
   import flash.utils.*;
   import my.*;
   import user.*;
   
   public class MemoryClass
   {
       
      
      private var gc:Config;
      
      public var so:SharedObject;

      public var lastSaveOk:Boolean = false;

      public var lastSaveError:String = "";
      
      private var storage1:Object;
      
      private var storage2:Object;
      
      private var storage0:Object;
      
      private var saveIndex:uint;
      
      public function MemoryClass()
      {
         super();
         this.gc = Config.getInstance();
         registerClassAlias("my.MyEquipObj",MyEquipObj);
         registerClassAlias("user.User",User);
         this.so = SharedObject.getLocal("DreamWork_XYCS");
      }
      
      public function getStorage(param1:uint) : void
      {
         var _loc2_:* = this.readSlot(param1);
         if(_loc2_)
         {
            this.lastSaveOk = true;
            if(_loc2_.playNum != undefined)
            {
               this.gc.playNum = uint(_loc2_.playNum);
            }
            this.gc.player1.setSaveObj(_loc2_.player1_obj);
            this.gc.player2.setSaveObj(_loc2_.player2_obj);
            this.gc.curBigLevel = uint(_loc2_.curBigLevel);
            this.gc.curBigStage = uint(_loc2_.curBigStage);
            if(_loc2_.gongxun != undefined)
            {
               this.gc.gongxun = int(_loc2_.gongxun);
            }
            if(_loc2_.cangetDHQF != undefined)
            {
               this.gc.cangetDHQF = Boolean(_loc2_.cangetDHQF);
            }
            else
            {
               this.gc.cangetDHQF = true;
            }
            if(_loc2_.cangetJGZ != undefined)
            {
               this.gc.cangetJGZ = Boolean(_loc2_.cangetJGZ);
            }
            else
            {
               this.gc.cangetJGZ = true;
            }
            if(_loc2_.lastDate != undefined)
            {
               if(_loc2_.lastDate != this.gc.curDate)
               {
                  this.gc.monster24RewardTimes = 0;
                  this.gc.zhuwei_1_times = 0;
                  this.gc.zhuwei_2_times = 0;
                  this.gc.zhuwei_3_times = 0;
               }
               else
               {
                  this.gc.monster24RewardTimes = int(_loc2_.monster24RewardTimes);
                  this.gc.zhuwei_1_times = int(_loc2_.zhuwei_1_times);
                  this.gc.zhuwei_2_times = int(_loc2_.zhuwei_2_times);
                  this.gc.zhuwei_3_times = int(_loc2_.zhuwei_3_times);
               }
            }
            if(this.gc.playNum == 1)
            {
               this.newRole(this.gc.player1.getControlPlayer() + 1,this.gc.player1.roleid);
            }
            if(this.gc.playNum == 2)
            {
               this.newRole(this.gc.player1.getControlPlayer() + 1,this.gc.player1.roleid);
               this.newRole(this.gc.player2.getControlPlayer() + 1,this.gc.player2.roleid);
            }
         }
      }

      private function slotKey(param1:uint) : String
      {
         return "save" + param1;
      }

      private function legacySlot(param1:Object) : int
      {
         if(param1.playNum == 2)
         {
            return 2;
         }
         if(param1.player1_obj && int(param1.player1_obj.roleid) == 2)
         {
            return 0;
         }
         return 1;
      }

      private function parseSave(param1:*) : Object
      {
         if(param1 == null || param1 == "")
         {
            return null;
         }
         if(typeof param1 == "string")
         {
            try
            {
               return JSON.parse(param1);
            }
            catch(e:*)
            {
               this.lastSaveError = String(e);
               return null;
            }
         }
         return param1 as Object;
      }

      private function readSlot(param1:uint) : Object
      {
         var _loc2_:* = this["storage" + param1];
         if(_loc2_ != null)
         {
            return _loc2_;
         }
         _loc2_ = this.parseSave(this.so.data[this.slotKey(param1)]);
         if(_loc2_ == null)
         {
            var _loc3_:Object = this.parseSave(this.so.data.saveData);
            if(_loc3_ != null && this.legacySlot(_loc3_) == param1)
            {
               _loc2_ = _loc3_;
            }
         }
         if(_loc2_ != null)
         {
            this["storage" + param1] = _loc2_;
         }
         return _loc2_;
      }
      
      private function newRole(param1:int, param2:int) : void
      {
         this.gc["hero" + param1] = AUtils.getNewObj("export.hero.Role" + param2) as BaseHero;
         this.gc["hero" + param1].x = 300;
         this.gc["hero" + param1].y = 100;
         this.gc["hero" + param1].name = param1 + "";
         this.gc["hero" + param1].setPlayer(this.gc["player" + param1]);
         this.gc["hero" + param1].roleProperies.setinitExper(User(this.gc["player" + param1]).protectedObject.curExp);
         this.gc["hero" + param1].roleProperies.setinitLevel(User(this.gc["player" + param1]).protectedObject.curLevel);
      }
      
      public function storageValue(param1:uint, param2:*) : void
      {
         this["storage" + param1] = param2;
         Debug.trace("storage   " + param1 + "\n            " + this["storage" + param1]);
         Debug.trace("data:" + param2);
      }
      
      public function judgeSave() : Boolean
      {
         if(this.gc.playNum == 1)
         {
            return this.readSlot(1) != null || this.readSlot(0) != null;
         }
         else if(this.gc.playNum == 2)
         {
            return this.readSlot(2) != null;
         }
         return this.readSlot(0) != null || this.readSlot(1) != null || this.readSlot(2) != null;
      }
      
      public function searchSave(param1:uint) : Boolean
      {
         return this.readSlot(param1) != null;
      }
      
      private function setSaveIndex() : void
      {
         if(this.gc.playNum == 1)
         {
            if(this.gc.hero1.roleName == "孙悟空")
            {
               this.saveIndex = uint(1);
            }
            else if(this.gc.hero1.roleName == "唐僧")
            {
               this.saveIndex = uint(0);
            }
         }
         else
         {
            this.saveIndex = uint(2);
         }
      }
      
      public function setStorage() : void
      {
         this.lastSaveOk = false;
         this.lastSaveError = "";
         this.setSaveIndex();
         if(this.saveIndex == 1)
         {
            this.storage1 = {};
         }
         else if(this.saveIndex == 2)
         {
            this.storage2 = {};
         }
         else if(this.saveIndex == 0)
         {
            this.storage0 = {};
         }
         this["storage" + this.saveIndex].player1_obj = this.gc.player1.getSaveObj();
         this["storage" + this.saveIndex].player2_obj = this.gc.player2.getSaveObj();
         this["storage" + this.saveIndex].curBigStage = this.gc.curBigStage;
         this["storage" + this.saveIndex].curBigLevel = this.gc.curBigLevel;
         this["storage" + this.saveIndex].gongxun = this.gc.gongxun;
         this["storage" + this.saveIndex].lastDate = this.gc.curDate;
         this["storage" + this.saveIndex].cangetDHQF = this.gc.cangetDHQF;
         this["storage" + this.saveIndex].cangetJGZ = this.gc.cangetJGZ;
         this["storage" + this.saveIndex].monster24RewardTimes = this.gc.monster24RewardTimes;
         this["storage" + this.saveIndex].zhuwei_1_times = this.gc.zhuwei_1_times;
         this["storage" + this.saveIndex].zhuwei_2_times = this.gc.zhuwei_2_times;
         this["storage" + this.saveIndex].zhuwei_3_times = this.gc.zhuwei_3_times;
         this["storage" + this.saveIndex].playNum = this.gc.playNum;
         var _loc2_:String = JSON.stringify(this["storage" + this.saveIndex]);
         try
         {
            this.so.data[this.slotKey(this.saveIndex)] = _loc2_;
            this.so.data.saveData = _loc2_;
            this.so.flush();
            this.lastSaveOk = true;
            Debug.trace("offline save ok, len=" + _loc2_.length);
         }
         catch(e:*)
         {
            this.lastSaveError = String(e);
            Debug.trace("offline save failed:" + e);
         }
      }
   }
}
