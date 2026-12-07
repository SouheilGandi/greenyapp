from setuptools import setup, find_packages

setup(
    name='greenypy',
    version='0.1.0',
    author='Greeny Solution',
    author_email='TBD',
    description='A package for greeny ai',
    long_description="A package for greeny ai",
    long_description_content_type='text/markdown',
    url='https://github.com/Jenifen/greeny_ai',  #
    packages=find_packages(),
    classifiers=[
        'Programming Language :: Python :: 3'
    ],
    python_requires='>=3.7',
    install_requires=[
        # Add your dependencies here, e.g.:
        # 'requests>=2.25.1',
    ],
)
