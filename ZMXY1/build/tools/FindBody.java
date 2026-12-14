/*
 * Uses the FFDec / JPEXS Free Flash Decompiler API.
 * Source: https://github.com/jindrapetrik/jpexs-decompiler (GPL-3.0).
 * See THIRD_PARTY_NOTICES.md and LICENSES/FFDEC-GPL-3.0.txt.
 */
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import java.io.FileInputStream;

public final class FindBody {
    public static void main(String[] args) throws Exception {
        SWF swf = new SWF(new FileInputStream(args[0]), false);
        int n = 0;
        for (ABCContainerTag tag : swf.getAbcList()) {
            ABC abc = tag.getABC();
            int body = abc.findMethodBodyByName("base.BaseMonster", "fallEquip");
            System.out.println("abc[" + n + "] bodies=" + abc.bodies.size()
                    + " methodInfos=" + abc.method_info.size()
                    + " fallEquipBody=" + body);
            n++;
        }
        swf.clearAllCache();
    }
}
