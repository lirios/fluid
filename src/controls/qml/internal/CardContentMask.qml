// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick

QtObject {
    id: root
    objectName: "cardContentMask"

    required property Item target
    required property Item surface
    required property vector4d clampedShape
    // Qt Control moves its background without notifying its x/y properties.
    required property point layoutInsets
    readonly property point offset: _offset
    readonly property vector2d xBasis: _xBasis
    readonly property vector2d yBasis: _yBasis
    readonly property bool mappingValid: _mappingValid && root.target !== null
        && root.surface !== null && root.target === _mappedTarget && root.surface === _mappedSurface
        && root.target.width > 0 && root.target.height > 0
        && root.surface.width > 0 && root.surface.height > 0
    property point _offset: Qt.point(0, 0)
    property vector2d _xBasis: Qt.vector2d(0, 0)
    property vector2d _yBasis: Qt.vector2d(0, 0)
    property Item _mappedTarget: null
    property Item _mappedSurface: null
    property bool _mappingValid: false

    function refreshOffset() {
        root._mappingValid = false;
        root._offset = Qt.point(0, 0);
        root._xBasis = Qt.vector2d(0, 0);
        root._yBasis = Qt.vector2d(0, 0);
        root._mappedTarget = root.target;
        root._mappedSurface = root.surface;
        if (!root.target || !root.surface)
            return;
        if (!Number.isFinite(root.target.x) || !Number.isFinite(root.target.y)
            || !Number.isFinite(root.surface.x) || !Number.isFinite(root.surface.y)
            || !Number.isFinite(root.target.width) || !Number.isFinite(root.target.height)
            || !Number.isFinite(root.surface.width) || !Number.isFinite(root.surface.height)
            || root.target.width <= 0 || root.target.height <= 0
            || root.surface.width <= 0 || root.surface.height <= 0
            || !Number.isFinite(root.target.scale) || !Number.isFinite(root.surface.scale)
            || root.target.scale === 0 || root.surface.scale === 0
            || !Number.isFinite(root.target.rotation) || !Number.isFinite(root.surface.rotation)
            || !Number.isFinite(root.layoutInsets.x) || !Number.isFinite(root.layoutInsets.y))
            return;

        // The texture origin and both axes share the surface's coordinate system.
        const origin = root.target.mapToItem(root.surface, 0, 0);
        const horizontal = root.target.mapToItem(root.surface, root.target.width, 0);
        const vertical = root.target.mapToItem(root.surface, 0, root.target.height);
        if (!Number.isFinite(origin.x) || !Number.isFinite(origin.y)
            || !Number.isFinite(horizontal.x) || !Number.isFinite(horizontal.y)
            || !Number.isFinite(vertical.x) || !Number.isFinite(vertical.y))
            return;
        const xBasis = Qt.vector2d(horizontal.x - origin.x, horizontal.y - origin.y);
        const yBasis = Qt.vector2d(vertical.x - origin.x, vertical.y - origin.y);
        const determinant = xBasis.x * yBasis.y - xBasis.y * yBasis.x;
        if (!Number.isFinite(determinant) || determinant === 0)
            return;
        root._offset = origin;
        root._xBasis = xBasis;
        root._yBasis = yBasis;
        root._mappingValid = true;
    }

    // Inset notifications precede Control's silent background repositioning.
    // Coalesce changes and map after the native layout update has completed.
    function scheduleOffsetRefresh() { Qt.callLater(root.refreshOffset); }
    onTargetChanged: scheduleOffsetRefresh()
    onSurfaceChanged: scheduleOffsetRefresh()
    onLayoutInsetsChanged: scheduleOffsetRefresh()
    Component.onCompleted: scheduleOffsetRefresh()

    property Connections targetGeometry: Connections {
        target: root.target
        function onXChanged() { root.scheduleOffsetRefresh(); }
        function onYChanged() { root.scheduleOffsetRefresh(); }
        function onWidthChanged() { root.scheduleOffsetRefresh(); }
        function onHeightChanged() { root.scheduleOffsetRefresh(); }
        function onParentChanged() { root.scheduleOffsetRefresh(); }
        function onRotationChanged() { root.scheduleOffsetRefresh(); }
        function onScaleChanged() { root.scheduleOffsetRefresh(); }
        function onTransformOriginChanged() { root.scheduleOffsetRefresh(); }
    }
    property Connections surfaceGeometry: Connections {
        target: root.surface
        function onXChanged() { root.scheduleOffsetRefresh(); }
        function onYChanged() { root.scheduleOffsetRefresh(); }
        function onWidthChanged() { root.scheduleOffsetRefresh(); }
        function onHeightChanged() { root.scheduleOffsetRefresh(); }
        function onParentChanged() { root.scheduleOffsetRefresh(); }
        function onRotationChanged() { root.scheduleOffsetRefresh(); }
        function onScaleChanged() { root.scheduleOffsetRefresh(); }
        function onTransformOriginChanged() { root.scheduleOffsetRefresh(); }
    }

    property Binding layerBinding: Binding {
        target: root.target
        property: "layer.enabled"
        value: true
        when: root.target !== null && root.surface !== null
        restoreMode: Binding.RestoreBindingOrValue
    }
    property Binding effectBinding: Binding {
        target: root.target
        property: "layer.effect"
        value: root.maskEffect
        when: root.target !== null && root.surface !== null
        restoreMode: Binding.RestoreBindingOrValue
    }
    property Component maskEffect: Component {
        ShaderEffect {
            property var source
            property real in_mappingValid: root.mappingValid ? 1 : 0
            property vector2d in_surfaceSize: Qt.vector2d(root.surface ? root.surface.width : 0,
                                                         root.surface ? root.surface.height : 0)
            property vector2d in_offset: Qt.vector2d(root.offset.x, root.offset.y)
            property vector2d in_xBasis: root.xBasis
            property vector2d in_yBasis: root.yBasis
            property vector4d in_corners: root.clampedShape
            vertexShader: "qrc:/Fluid/assets/shaders/default.vert.qsb"
            fragmentShader: "qrc:/Fluid/assets/shaders/cardmask.frag.qsb"
        }
    }
}
