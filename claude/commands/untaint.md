---
description: Clear this session's network taint (handled by the net-taint hook)
disable-model-invocation: true
---
The net-taint UserPromptSubmit hook should have intercepted /untaint before it reached you, so it isn't installed or didn't fire. Tell the user that in one line, and suggest typing `untaint` as a plain prompt instead. Don't touch the taint markers yourself.
