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
import com.jpexs.decompiler.flash.tags.Tag;
import java.io.FileInputStream;
import java.io.FileOutputStream;

public final class RestoreFallEquipBody {
    public static void main(String[] args) throws Exception {
        SWF source = new SWF(new FileInputStream(args[0]), false);
        SWF target = new SWF(new FileInputStream(args[1]), false);
        ABC sourceAbc = firstAbc(source);
        ABC targetAbc = firstAbc(target);
        int bodyIndex = sourceAbc.findMethodBodyByName("base.BaseMonster", "fallEquip");
        MethodBody sourceBody = sourceAbc.bodies.get(bodyIndex);
        MethodBody targetBody = targetAbc.bodies.get(bodyIndex);
        MethodInfo sourceInfo = sourceAbc.method_info.get(sourceBody.method_info);
        MethodInfo targetInfo = targetAbc.method_info.get(targetBody.method_info);

        targetInfo.name_index = sourceInfo.name_index;
        targetInfo.flags = sourceInfo.flags;
        targetInfo.ret_type = sourceInfo.ret_type;
        targetInfo.param_types = sourceInfo.param_types;
        targetInfo.optional = sourceInfo.optional;
        targetInfo.paramNames = sourceInfo.paramNames;
        targetBody.traits = sourceBody.traits;
        targetBody.exceptions = sourceBody.exceptions;
        for (ABCContainerTag tag : targetAbc.getAbcTags()) {
            if (tag instanceof Tag) {
                ((Tag) tag).setModified(true);
            }
        }
        if (targetAbc.parentTag instanceof Tag) {
            ((Tag) targetAbc.parentTag).setModified(true);
        }
        System.out.println("before save target name=" + targetAbc.method_info.get(bodyIndex).name_index
                + " flags=" + targetAbc.method_info.get(bodyIndex).flags
                + " traits=" + targetBody.traits.traits.size());
        target.setModified(true);

        target.saveTo(new FileOutputStream(args[2]));
        target.clearAllCache();
        source.clearAllCache();
    }

    private static ABC firstAbc(SWF swf) {
        for (ABCContainerTag tag : swf.getAbcList()) {
            return tag.getABC();
        }
        throw new IllegalStateException("No ABC found");
    }
}
