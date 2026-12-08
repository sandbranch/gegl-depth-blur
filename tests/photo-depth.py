#!/usr/bin/env python3
# A real photo for the filter, with a simple depth map painted for it the
# way a GIMP user would: the photo (tests/images, a straight avenue seen
# down its middle) scaled to 800 pixels across, and as its depth map a
# radial gradient around the vanishing point, black (far) there and
# white (near) towards the edges. For a straight street, its ground,
# walls and rows of trees seen from the middle, the distance of a point
# from the vanishing point in the picture is proportional to 1 / depth,
# which is what the blur of a lens goes with; the gradient is wider than
# high because the trees and houses stand further to the sides than the
# camera is above the ground. It is an approximation: the sky, the
# people and the tree trunks get the depth of the street around them.
#
#   tests/photo-depth.py <photo> <folder>   writes photo.png and depth.png
#
# Copyright 2026 David
# SPDX-License-Identifier: GPL-3.0-or-later
import sys

import numpy as np
from PIL import Image

# the vanishing point, as a fraction of the width and the height (measured
# on the photo: where the kerbs and the rows of trees meet)
VP = (0.49, 0.467)
# 1 (white, near) at this distance from it, in widths; horizontal
# distances count this much less than vertical ones
NEAR = 0.42
ASPECT = 1.6

src, folder = sys.argv[1], sys.argv[2]
im = Image.open(src).convert('RGB')
W = 800
H = round(im.height * W / im.width)
im.resize((W, H), Image.LANCZOS).save(folder + '/photo.png')
y, x = np.mgrid[0:H, 0:W].astype(np.float64)
r = np.hypot((x - VP[0] * W) / ASPECT, y - VP[1] * H) / W
depth = np.clip(r / NEAR, 0, 1)
Image.fromarray(np.round(depth * 255).astype(np.uint8), 'L').save(folder + '/depth.png')
