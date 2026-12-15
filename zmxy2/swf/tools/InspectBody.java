import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.abc.types.ABCException;
import com.jpexs.decompiler.flash.abc.types.MethodBody;
import com.jpexs.decompiler.flash.abc.types.MethodInfo;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import java.io.FileInputStream;

public final class InspectBody {
    public static void main(String[] args) throws Exception {
        String cls = args[0];
        String method = args[1];
        SWF swf = new SWF(new FileInputStream(args[2]), false);
        for (ABCContainerTag tag : swf.getAbcList()) {
            ABC abc = tag.getABC();
            int idx = abc.findMethodBodyByName(cls, method);
            if (idx < 0) continue;
            MethodBody b = abc.bodies.get(idx);
            MethodInfo info = abc.method_info.get(b.method_info);
            System.out.println("body=" + idx + " method=" + b.method_info + " name=" + info.name_index
                + " flags=" + info.flags + " maxstack=" + b.max_stack + " maxregs=" + b.max_regs
                + " initScope=" + b.init_scope_depth + " maxScope=" + b.max_scope_depth
                + " traits=" + (b.traits == null || b.traits.traits == null ? "null" : b.traits.traits.size())
                + " exceptions=" + (b.exceptions == null ? -1 : b.exceptions.length));
            if (b.exceptions != null) {
                for (int i = 0; i < b.exceptions.length; i++) {
                    ABCException ex = b.exceptions[i];
                    System.out.println("  ex[" + i + "] start=" + ex.start + " end=" + ex.end + " target=" + ex.target + " type=" + ex.type_index + " name=" + ex.name_index);
                }
            }
        }
        swf.clearAllCache();
    }
}
