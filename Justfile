just := just_executable()
image_name := "localhost/slimfin"
default_tag := "latest"

build:
    podman build -t slimfin:latest .

bootc *ARGS="bootc":
    podman run \
        --rm --privileged --pid=host \
        -it \
        -v /sys/fs/selinux:/sys/fs/selinux \
        -v /var/lib/containers:/var/lib/containers \
        -v /dev:/dev \
        -v .:/data:Z \
        --security-opt label=type:unconfined_t \
        slimfin:latest bootc {{ARGS}}

rootful-load-image $target_image=image_name $tag=default_tag:
    #!/usr/bin/bash
    set -eou pipefail

    # Check if already running as root or under sudo
    if [[ -n "${SUDO_USER:-}" || "${UID}" -eq "0" ]]; then
        echo "Already root or running under sudo, no need to load image from user podman."
        exit 0
    fi

    # Try to resolve the image tag using podman inspect
    set +e
    resolved_tag=$(podman inspect -t image "${target_image}:${tag}" | jq -r '.[].RepoTags.[0]')
    return_code=$?
    if [[ $return_code -ne 0 ]]; then
        return
    fi
    set -e

    USER_IMG_ID=$(podman images --filter reference="${target_image}:${tag}" --format "'{{ '{{.ID}}' }}'")

    # If the image is found, load it into rootful podman
    ID=$(sudo podman images --filter reference="${target_image}:${tag}" --format "'{{ '{{.ID}}' }}'")
    if [[ "$ID" != "$USER_IMG_ID" ]]; then
        # If the image ID is not found or different from user, copy the image from user podman to root podman
        COPYTMP=$(mktemp -p "${PWD}" -d -t _build_podman_scp.XXXXXXXXXX)
        sudo TMPDIR=${COPYTMP} podman image scp ${UID}@localhost::"${target_image}:${tag}" root@localhost::"${target_image}:${tag}"
        rm -rf "${COPYTMP}"
    fi

rechunk $target_image=image_name $tag=default_tag:
    #!/usr/bin/env bash
    {{ just }} rootful-load-image $target_image $tag
    sudo podman run --rm -it \
        --privileged \
        -v /var/lib/containers:/var/lib/containers \
        -v .:/var/tmp \
        -v .:/tmp \
        --entrypoint /usr/libexec/bootc-base-imagectl $target_image:$tag rechunk \
        $target_image:$tag \
        $target_image:$tag

disk-image:
    #!/usr/bin/env bash
    # {{ just }} rootful-load-image localhost/slimfin latest
    if [ ! -e ./bootable.img ] ; then
        fallocate -l 20G bootable.img
    fi
    sudo {{ just }} bootc install to-disk --wipe --via-loopback /data/bootable.img --filesystem btrfs

