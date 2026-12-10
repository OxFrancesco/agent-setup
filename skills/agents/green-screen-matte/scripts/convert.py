import sys
import torch
import coremltools as ct

# usage: convert.py <rvm repo> <rvm_resnet50.pth> <width> <height> <out.mlpackage>
repo, weights, W, H, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
# RVM's recommended ratios: 0.25 for 1080p, 0.125 for 4K. The internal low-res pass should stay near 256-512 px.
RATIO = 0.125 if max(W, H) > 2560 else 0.25 if max(W, H) > 1280 else 0.4

sys.path.insert(0, repo)
from model import MattingNetwork  # noqa: E402

net = MattingNetwork("resnet50").eval()
net.load_state_dict(torch.load(weights, map_location="cpu"))

with torch.no_grad():
    _, _, *rec0 = net(torch.zeros(1, 3, H, W), downsample_ratio=RATIO)
shapes = [tuple(r.shape) for r in rec0]
print(f"{W}x{H} ratio {RATIO}, recurrent state shapes {shapes}")


class Wrapper(torch.nn.Module):
    # Fixed downsample ratio, 0-255 image outputs so CoreML can return pixel buffers directly.
    def __init__(self, m):
        super().__init__()
        self.m = m

    def forward(self, src, r1i, r2i, r3i, r4i):
        fgr, pha, r1, r2, r3, r4 = self.m(src, r1i, r2i, r3i, r4i, RATIO)
        return fgr * 255, pha * 255, r1, r2, r3, r4


ex = (torch.rand(1, 3, H, W), *[torch.zeros(s) for s in shapes])
traced = torch.jit.trace(Wrapper(net).eval(), ex)
ml = ct.convert(
    traced,
    inputs=[ct.ImageType(name="src", shape=(1, 3, H, W), scale=1 / 255, color_layout=ct.colorlayout.RGB)]
    + [ct.TensorType(name=f"r{i + 1}i", shape=s) for i, s in enumerate(shapes)],
    outputs=[ct.ImageType(name="fgr", color_layout=ct.colorlayout.RGB),
             ct.ImageType(name="pha", color_layout=ct.colorlayout.GRAYSCALE)]
    + [ct.TensorType(name=f"r{i + 1}o") for i in range(4)],
    compute_precision=ct.precision.FLOAT16,
    minimum_deployment_target=ct.target.macOS14,
)
ml.save(out)
print("saved", out)
