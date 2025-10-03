FROM ubuntu:latest

SHELL ["/bin/bash", "-c"]

# Update package lists and install vim, wget, and sudo
RUN apt-get update && \
    apt-get install -y \
    vim \
    git \
    wget \
    sudo && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Create neklab user with password and add to sudo group
RUN useradd -m neklab && \
    echo "neklab:neklab" | chpasswd && \
    adduser neklab sudo && \
    echo "neklab ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/neklab
# Set default user to neklab
USER neklab
# Install Miniconda
WORKDIR /home/neklab
RUN wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh && \
    bash miniconda.sh -b -p /home/neklab/miniconda && \
    rm miniconda.sh

# Add conda to PATH and initialize for bash
ENV PATH="/home/neklab/miniconda/bin:${PATH}"
RUN conda init bash && \
    echo "conda activate base" >> ~/.bashrc && \
    echo "export PATH=/home/neklab/Nek5000/bin:${PATH}" >> ~/.bashrc
# Set working directory
# Clone neklab repository
RUN git clone https://github.com/nekStab/neklab /home/neklab/neklab && \
    chown -R neklab:neklab /home/neklab/neklab && \
    cd /home/neklab/neklab && \
    git checkout e507010ee4b3477e68e15c0be792989b727f8572
    # git checkout main

# Install required packages using conda
RUN conda tos accept  && \
    conda init --all
# SHELL ["conda", "run", "-n", "neklab_env", "/bin/bash", "-c"]

ENV OMP_NUM_THREADS=6
RUN \
    echo SOURCING BASHRC && \
    source /home/neklab/.bashrc && \
    echo DONE SOURCING BASHRC && \
    conda install numpy scipy fpm matplotlib toml gfortran mpi4py openmpi blas gfortran gcc=14.2.0 -c conda-forge --yes 

    # conda activate neklab_env && \
RUN cd /home/neklab/neklab && \
    export SHELL=/bin/bash && \
    yes | ./Nek5000_setup.sh > neklab_setup.log 2>&1

RUN cd /home/neklab/neklab && \
    export SHELL=/bin/bash && \
    source /home/neklab/.bashrc && \
    yes | ./LightKrylov_setup.sh > LightKrylov_setup.log 2>&1

# RUN \
#     echo SOURCING BASHRC && \
#     source /home/neklab/.bashrc && \
#     echo DONE SOURCING BASHRC && \
#     conda install mpi4py blas gfortran gcc=14.2.0 --yes
    # # echo "echo ACTIVATING CONDA" >> /home/neklab/.bashrc && \
    # echo "conda activate neklab_env" >> /home/neklab/.bashrc && \

# RUN echo "export PATH=/home/neklab/Nek5000/bin:${PATH}" >> /home/neklab/.bashrc

# Set working directory to the startup folder
RUN mkdir -p /home/neklab/work
WORKDIR /home/neklab/work
        
# Default command
CMD ["/bin/bash"]