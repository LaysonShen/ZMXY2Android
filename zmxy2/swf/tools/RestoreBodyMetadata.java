import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.abc.types.MethodBody;
import com.jpexs.decompiler.flash.abc.types.MethodInfo;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import com.jpexs.decompiler.flash.tags.Tag;
import java.io.FileInputStream;
import java.io.FileOutputStream;

public final class RestoreBodyMetadata {
    public static void main(String[] args) throws Exception {
        String cls = args[0];
        String method = args[1];
        SWF source = new SWF(new FileInputStream(args[2]), false);
        SWF target = new SWF(new FileInputStream(args[3]), false);
        ABC sourceAbc = firstAbc(source);
        ABC targetAbc = firstAbc(target);
        int sourceIndex = sourceAbc.findMethodBodyByName(cls, method);
        int targetIndex = targetAbc.findMethodBodyByName(cls, method);
        if (sourceIndex < 0 || targetIndex < 0) throw new IllegalStateException("body not found");
        MethodBody sourceBody = sourceAbc.bodies.get(sourceIndex);
        MethodBody targetBody = targetAbc.bodies.get(targetIndex);
        MethodInfo sourceInfo = sourceAbc.method_info.get(sourceBody.method_info);
        MethodInfo targetInfo = targetAbc.method_info.get(targetBody.method_info);

        targetInfo.name_index = sourceInfo.name_index;
        targetInfo.flags = sourceInfo.flags;
        targetInfo.ret_type = sourceInfo.ret_type;
        targetInfo.param_types = sourceInfo.param_types;
        targetInfo.optional = sourceInfo.optional;
        targetInfo.paramNames = sourceInfo.paramNames;
        targetBody.traits = sourceBody.traits;
        for (ABCContainerTag tag : targetAbc.getAbcTags()) {
            if (tag instanceof Tag) ((Tag) tag).setModified(true);
        }
        if (targetAbc.parentTag instanceof Tag) ((Tag) targetAbc.parentTag).setModified(true);
        target.setModified(true);
        target.saveTo(new FileOutputStream(args[4]));
        System.out.println("restored " + cls + "." + method + " sourceBody=" + sourceIndex + " targetBody=" + targetIndex
            + " name=" + targetAbc.method_info.get(targetBody.method_info).name_index
            + " flags=" + targetAbc.method_info.get(targetBody.method_info).flags
            + " traits=" + targetBody.traits.traits.size()
            + " exceptions=" + (targetBody.exceptions == null ? -1 : targetBody.exceptions.length));
        target.clearAllCache();
        source.clearAllCache();
    }

    private static ABC firstAbc(SWF swf) {
        for (ABCContainerTag tag : swf.getAbcList()) return tag.getABC();
        throw new IllegalStateException("No ABC found");
    }
}
