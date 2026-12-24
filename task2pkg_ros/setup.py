# SPDX-FileCopyrightText: 2026 Toranosuke Hijiya
# SPDX-License-Identifier: BSD-3-Clause
from setuptools import find_packages, setup

package_name = 'task2pkg'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['test']),
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='Toranosuke Hijiya',
    maintainer_email='s25C1087MN@chibatech.ac.jp',
    description='Package for practice',
    license='BSD-3-Clause',
    extras_require={
        'test': [
            'pytest',
        ],
    },
    entry_points={
        'console_scripts': [
        'check_server = task2pkg.check_server:main',
        'check_client = task2pkg.check_client:main',
        ],
    },
)
