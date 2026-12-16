bool androidSurfaceFfiIsAttached() => false;

int androidSurfaceFfiCreate(int width, int height) => -1;

int androidSurfaceFfiLastWindowPtr() => 0;

void androidSurfaceFfiDispose(int textureId, {required bool immediate}) {}

void androidSurfaceFfiTrimPool() {}
