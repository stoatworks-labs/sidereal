// SPDX-License-Identifier: MIT
// The crosscheck's native build of the plugin class has no Resolume preset
// folder to write into, so it links this in place of source/ArenaPresets.cpp:
// installBundled does nothing here.
#include "ArenaPresets.h"
namespace stoatworks { namespace arena_presets { void installBundled( LogFn ) {} } }
