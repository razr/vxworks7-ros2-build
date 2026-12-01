ARG UBUNTU_IMAGE=ubuntu:26.04@sha256:d66b366dac61b575bee2aef07e9c26e8070096fbe84a3d4d3eb0da069b5d76db
FROM ${UBUNTU_IMAGE}

ARG ROS_DISTRO=lyrical

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV TZ=Etc/UTC
ENV ROS_DISTRO=${ROS_DISTRO}

RUN dpkg --add-architecture i386 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        autoconf \
        automake \
        bc \
        ca-certificates \
        ccache \
        curl \
        dosfstools \
        file \
        gettext \
        git \
        g++-multilib \
        gtk2-engines-murrine:i386 \
        libacl1-dev \
        libasio-dev \
        libatk-adaptor:i386 \
        libltdl-dev \
        liblttng-ust-dev \
        libstdc++6:i386 \
        libtool \
        libxtst6:i386 \
        mercurial \
        mtools \
        software-properties-common \
        tzdata \
        unzip \
        wget \
        fusefat \
    && add-apt-repository universe \
    && rm -rf /var/lib/apt/lists/*

RUN echo "dash dash/sh boolean false" | debconf-set-selections \
    && dpkg-reconfigure dash \
    && ln -sf /bin/bash /bin/sh

RUN curl -fsSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
        -o /usr/share/keyrings/ros-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo "$UBUNTU_CODENAME") main" \
        > /etc/apt/sources.list.d/ros2.list \
    && apt-get -o Acquire::Retries=5 update \
    && apt-get install -y --no-install-recommends \
        "ros-${ROS_DISTRO}-ros-base" \
        "ros-${ROS_DISTRO}-cyclonedds" \
        ros-dev-tools \
    && mkdir -p /usr/local/lib \
    && cp -a "/opt/ros/${ROS_DISTRO}/lib/x86_64-linux-gnu/libdds"* /usr/local/lib/ \
    && cp -a "/opt/ros/${ROS_DISTRO}/lib/x86_64-linux-gnu/libcyclonedds"* /usr/local/lib/ \
    && cp -a "/opt/ros/${ROS_DISTRO}/lib/x86_64-linux-gnu/libiceoryx_"* /usr/local/lib/ \
    && cp "/opt/ros/${ROS_DISTRO}/bin/idlc" /usr/local/bin/ \
    && ldconfig \
    && rm -rf /var/lib/apt/lists/*

USER ubuntu
WORKDIR /workspaces/vxworks7-ros2-build
