#!/bin/bash

# Copyright 2024 Authors of spidernet-io
# SPDX-License-Identifier: Apache-2.0

set -x
set -o xtrace
set -o errexit
set -o pipefail
set -o nounset

echo "build perftest ${ENV_VERSION_PERFTEST}"

# required by perftest
# Mellanox OFED (latest)
rm -rf /etc/yum.repos.d/* && \
    curl -o /etc/yum.repos.d/CentOS-Base.repo http://mirrors.aliyun.com/repo/Centos-7.repo && \
    sed -i -e '/mirrors.cloud.aliyuncs.com/d' -e '/mirrors.aliyuncs.com/d' /etc/yum.repos.d/CentOS-Base.repo && \
    curl -o /etc/yum.repos.d/mellanox_mlnx_ofed.repo "${ENV_DOWNLOAD_OFED_DEB_SOURCE}" && \
    rpm --import https://www.mellanox.com/downloads/ofed/RPM-GPG-KEY-Mellanox && \
    yum clean all && yum makecache && \
    yum install -y --setopt=tsflags=nodocs wget libibverbs-devel librdmacm-devel libibumad-devel pciutils-devel libpci-devel automake libtool make

cd /tmp && \
    wget --no-check-certificate "https://github.com/linux-rdma/perftest/archive/refs/tags/${ENV_VERSION_PERFTEST}.tar.gz" && \
    tar xzvf "${ENV_VERSION_PERFTEST}.tar.gz" && \
    cd "perftest-${ENV_VERSION_PERFTEST}" && \
    ./autogen.sh && \
    CUDA_H_PATH=$(find /usr/local -name "cuda.h") && \
    ./configure CUDA_H_PATH="${CUDA_H_PATH}" -prefix=/buildperftest && \
    make && make install
    
rm -rf /tmp/* || true