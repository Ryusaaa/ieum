import math

import pytest

from voxel_engine.camera import CameraAngles, OrthographicCamera, scene_center

UNIT_CUBE = {(0, 0, 0): "solid"}
CANVAS_SIZE = 1000
RENDER_EXTENT = 800


def camera_for(scene: dict, yaw: float, pitch: float) -> OrthographicCamera:
    return OrthographicCamera(scene, CameraAngles(yaw, pitch), CANVAS_SIZE, RENDER_EXTENT)


def test_scene_center_is_middle_of_bounding_box() -> None:
    scene = {(0, 0, 0): "a", (3, 1, 5): "a"}
    assert scene_center(scene) == (2.0, 1.0, 3.0)


def test_front_view_projects_axes_without_rotation() -> None:
    camera = camera_for(UNIT_CUBE, 0, 0)
    screen_x, screen_up, depth = camera.project((1.5, 0.5, 0.5))
    assert (screen_x, screen_up, depth) == pytest.approx((1.0, 0.0, 0.0))
    assert camera.project((0.5, 0.5, 1.5)) == pytest.approx((0.0, 1.0, 0.0))


def test_scene_center_maps_to_canvas_center() -> None:
    camera = camera_for({(0, 0, 0): "a", (4, 2, 6): "a"}, 18, 16)
    center = camera.to_pixel(camera.center)
    assert center[0] == pytest.approx(CANVAS_SIZE / 2, abs=RENDER_EXTENT / 2)
    assert center[1] == pytest.approx(CANVAS_SIZE / 2, abs=RENDER_EXTENT / 2)


def test_projected_scene_fills_render_extent() -> None:
    camera = camera_for(UNIT_CUBE, 0, 0)
    left, top = camera.to_pixel((0, 0, 1))
    right, bottom = camera.to_pixel((1, 0, 0))
    assert right - left == pytest.approx(RENDER_EXTENT)
    assert bottom - top == pytest.approx(RENDER_EXTENT)


def test_yaw_rotates_normals_around_vertical_axis() -> None:
    camera = camera_for(UNIT_CUBE, 90, 0)
    assert camera.rotate_normal((1, 0, 0)) == pytest.approx((0.0, 1.0, 0.0))
    assert camera.rotate_normal((0, 0, 1)) == pytest.approx((0.0, 0.0, 1.0))


def test_front_face_is_visible_and_back_face_is_culled() -> None:
    camera = camera_for(UNIT_CUBE, 18, 16)
    assert camera.faces_viewer((0, -1, 0), 1e-6)
    assert not camera.faces_viewer((0, 1, 0), 1e-6)
    assert camera.faces_viewer((0, 0, 1), 1e-6)


def test_pitch_is_stored_in_radians() -> None:
    assert camera_for(UNIT_CUBE, 0, 30).pitch == pytest.approx(math.pi / 6)
