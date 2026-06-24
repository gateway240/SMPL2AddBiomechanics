from setuptools import setup, find_packages

requirements =[
    "chumpy",
    "numpy~=1.23.0",
    "torch",
    "smplx",
    "nimblephysics==0.10.34",
    "tqdm",
    "rtree",
    "pyyaml",
    "trimesh",
    "aitviewer @ git+https://github.com/MarilynKeller/aitviewer-skel.git",
]

setup(
    name="smpl2ab",
    version="0.1",
    description=("Generating input data for [AddBiomechanics](https://addbiomechanics.org/) from SMPL sequences."),
    author="Marilyn Keller",
    author_email="marilyn.keller@tuebingen.mpg.de",
    packages=find_packages(),
    install_requires=requirements,
)

