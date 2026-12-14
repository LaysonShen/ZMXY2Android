/*
 * Uses the FFDec / JPEXS Free Flash Decompiler API.
 * Source: https://github.com/jindrapetrik/jpexs-decompiler (GPL-3.0).
 * See THIRD_PARTY_NOTICES.md and LICENSES/FFDEC-GPL-3.0.txt.
 */
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.abc.types.MethodBody;
import com.jpexs.decompiler.flash.abc.types.MethodInfo;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import java.io.FileInputStream;

public final class InspectBody {
    public static void main(String[] args) throws Exception {
        SWF swf = new SWF(new FileInputStream(args[0]), false);
        for (ABCContainerTag tag : swf.getAbcList()) {
            ABC abc = tag.getABC();
            int bodyIdx = abc.findMethodBodyByName("base.BaseMonster", "fallEquip");
            MethodBody body = abc.bodies.get(bodyIdx);
            MethodInfo info = abc.method_info.get(body.method_info);
            System.out.println("body=" + bodyIdx + " method=" + body.method_info
                    + " name=" + info.name_index + " flags=" + info.flags
                    + " maxstack=" + body.max_stack + " localcount=" + body.max_regs
                    + " traits=" + (body.traits == null || body.traits.traits == null ? "null" : body.traits.traits.size()));
            if (body.traits != null && body.traits.traits != null) {
                for (int i = 0; i < body.traits.traits.size(); i++) {
                    System.out.println("  trait " + i + " " + body.traits.traits.get(i).getClass().getSimpleName());
                }
            }
        }
        swf.clearAllCache();
    }
}
