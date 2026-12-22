# What a sync does

For when a sync refuses, replaces, or leaves something you did not expect. One problem anywhere writes nothing; the line names every one.

- **Matched by name.** A node is its parent's child of that `Name`, in order among siblings of one name, and has to be of the same kind (effect id or class). A mismatch on an instance the file made is replaced; on any other it is a problem.
- **Renaming a node** makes a new instance and removes the old one. Renaming or moving the root takes the old tree out in the same step.
- **Work no file made is not overwritten.** A node that matches such an instance takes it over only when nothing on it would change. Otherwise the file is refused, saying how many names differ: pull that instance first, or set `"adopt": true` on the node to take it over, everything under it included, with all that the file leaves out reset. To add beside it, use a kept node.
- **Removed:** an instance this file made and no longer declares is taken out (an undo puts it back). **Unlisted:** an instance under the root that no file or another file made is left alone and listed.
- **Each file keeps to its own.** An instance another file made is never matched or removed; the refusal names its owner. A kept node may reach it. One whose file was deleted or renamed is taken by whichever file's node matches it; if none does, it stays and the line names it as `left`.
- **Deleting a file changes nothing in Studio.** Remove its tree there.
- **What a file cannot spell is left as it is** (a texture made in this session, a reference outside the file), and the pull's `note` says so.
- **`values` a node's class corrects** (a Part's Size of 0 becomes 0.001) sync with a notice.
- Instances a file made carry the attributes `VFXForgeFile` and `VFXForgeOwner`; attribute names starting with `VFXForge` or `RBX` are refused in a file.

## Running the place

While Studio runs the place, a sync pauses, and starting one or pulling answers `busy`. When the run stops every file is applied again, so the files win over what the run changed.

## Whose sync

A sync belongs to the agent that started it. Another agent's `stop` or `pull` is refused `other_agent`, and starting one replaces the running one, so ask before you do. The user sees it in the plugin and may stop it, which takes your `local_sync` back; `effect_sync` with no input says whether it still runs.

A pull of an instance another file built is refused `other_file`, naming it: pull its root with `file` set to that file.
