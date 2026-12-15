import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import java.io.FileInputStream;

public final class FindBody {
    public static void main(String[] args) throws Exception {
        String cls = args[0];
        String method = args[1];
        SWF swf = new SWF(new FileInputStream(args[2]), false);
        int n = 0;
        for (ABCContainerTag tag : swf.getAbcList()) {
            ABC abc = tag.getABC();
            int body = abc.findMethodBodyByName(cls, method);
            System.out.println("abc[" + n + "] bodies=" + abc.bodies.size() + " " + cls + "." + method + "Body=" + body);
            n++;
        }
        swf.clearAllCache();
    }
}
