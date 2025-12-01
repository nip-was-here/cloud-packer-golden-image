# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2025 nip
d-i debian-installer/locale string en_US.UTF-8
d-i keyboard-configuration/xkb-keymap select us

d-i netcfg/choose_interface select auto
d-i netcfg/get_hostname string debian
d-i netcfg/get_domain string local

d-i mirror/country string manual
d-i mirror/http/hostname string deb.debian.org
d-i mirror/http/directory string /debian
d-i mirror/http/proxy string

d-i passwd/root-login boolean false
d-i passwd/user-fullname string deb
d-i passwd/username string deb
d-i passwd/user-password password d3b1@n
d-i passwd/user-password-again password d3b1@n

d-i clock-setup/utc boolean true
d-i time/zone string UTC
d-i clock-setup/ntp boolean true

 d-i partman/early_command string DISK=$(min_disk_size=1000000000 && for disk_i in $(list-devices disk) ; do d_size=$(blockdev --getsize64 ${disk_i}) ; if [ "${d_size}" -ge "${min_disk_size}" ] ; then disk_overwrite=0 ; if [ -z "${res_disk_size}" ] ; then disk_overwrite=1 ; else if [ "${d_size}" -lt "${res_disk_size}" ] ; then disk_overwrite=1 ; fi ; fi ; if [ "${disk_overwrite}" -eq "1" ] ; then res_disk=${disk_i} && res_disk_size=${d_size} ; fi ; fi ; done ; echo -n ${res_disk} && unset res_disk && unset res_disk_size) && \
   echo "${DISK}" && \
   debconf-set partman-auto/disk "${DISK}" && \
   debconf-set grub-installer/bootdev "${DISK}"
d-i partman-auto/method string regular

d-i partman-efi/non_efi_system boolean true

d-i partman-basicfilesystems/no_swap boolean false
d-i partman-basicfilesystems/choose_label string gpt
d-i partman-basicfilesystems/default_label string gpt
d-i partman-partitioning/choose_label string gpt
d-i partman-partitioning/default_label string gpt
d-i partman/choose_label string gpt
d-i partman/default_label string gpt

d-i partman-auto/method string regular
d-i partman/confirm boolean true
d-i partman/confirm_nooverwrite boolean true
d-i partman-auto/confirm boolean true
d-i partman-lvm/device_remove_lvm boolean false
d-i partman-md/device_remove_md boolean false

d-i partman-auto/expert_recipe string                         \
      deb ::                                                  \
              1 1 1 free                                      \
                      $gptonly{ }                             \
                      $primary{ }                             \
                      $bios_boot{ }                           \
                      method{ biosgrub }                      \
              .                                               \
              1000 1000 -1 ext4                               \
                      $primary { }                            \
                      $bootable{ }                            \
                      method{ format } format{ }              \
                      use_filesystem{ } filesystem{ ext4 }    \
                      mountpoint{ / }                         \
              .                                               \
d-i partman-auto/choose_recipe select deb
d-i partman-partitioning/confirm_write_new_label boolean true
d-i partman/choose_partition select finish
d-i partman/confirm_nooverwrite boolean true

d-i apt-setup/non-free-firmware boolean true
d-i apt-setup/non-free boolean true
d-i apt-setup/contrib boolean true
d-i apt-setup/disable-cdrom-entries boolean true
d-i apt-setup/use_mirror boolean true
tasksel tasksel/first multiselect ssh-server
d-i pkgsel/include string qemu-guest-agent sudo python3 git
d-i pkgsel/upgrade select full-upgrade
popularity-contest popularity-contest/participate boolean false

d-i grub-installer/only_debian boolean true
d-i grub-installer/with_other_os boolean false

d-i finish-install/reboot_in_progress note

d-i preseed/late_command string \
  in-target /bin/sh -c "echo '%staff ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/staff"; \
  in-target /bin/sh -c "groupadd -g 999 staff"; \
  in-target /bin/sh -c "usermod -aG staff deb"; \
  in-target /bin/sh -c "apt autoremove --purge && apt clean"
