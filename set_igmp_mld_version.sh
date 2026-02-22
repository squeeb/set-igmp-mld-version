#!/usr/bin/env bash

DEFAULT_IGMP=0
DEFAULT_MLD=0
ALL_INTERFACES=(all default $(ip addr show | awk '/^[0-9]+:/ { iface=substr($2, 1, length($2)-1) } /inet6?/ { print iface }' | sort -u))

usage() {
  echo "Usage: $(basename $0) <get|version|reset> [interface...]"
  echo ""
  echo "  get           Show current IGMP and MLD version settings for all detected interfaces"
  echo "  version       Set IGMP version (2 or 3). MLD version is derived automatically"
  echo "                (IGMPv3 → MLDv2, IGMPv2 → MLDv1, IGMPv1 → MLD kernel default)"
  echo "                Note: selecting IGMPv1 will return MLD to its kernel default (force_mld_version=0)"
  echo "  reset         Reset all to kernel defaults (force_igmp_version=0, force_mld_version=0)"
  echo "  interface     Optional: one or more interfaces to target (default: all detected)"
  echo ""
  echo "Detected interfaces: ${ALL_INTERFACES[@]}"
  echo ""
  echo "Examples:"
  echo "  $(basename $0) get"
  echo "  $(basename $0) 3"
  echo "  $(basename $0) 3 eth0 eth1"
  echo "  $(basename $0) reset ens4"
  echo "  $(basename $0) reset"
}

get_versions() {
  local interfaces=("$@")
  printf "%-12s %-20s %-20s\n" "Interface" "force_igmp_version" "force_mld_version"
  printf "%-12s %-20s %-20s\n" "---------" "------------------" "-----------------"
  for iface in "${interfaces[@]}"; do
    igmp=$(sysctl -n net.ipv4.conf.${iface}.force_igmp_version 2>/dev/null)
    mld=$(sysctl -n net.ipv6.conf.${iface}.force_mld_version 2>/dev/null)
    printf "%-12s %-20s %-20s\n" "$iface" "${igmp:-n/a}" "${mld:-n/a}"
  done
}

if [ -z "$1" ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
  usage
  exit 0
fi

if [ "$1" = "get" ]; then
  shift
  if [ $# -gt 0 ]; then
    get_versions "$@"
  else
    get_versions "${ALL_INTERFACES[@]}"
  fi
  exit 0
fi

if [ "$1" = "reset" ]; then
  ver_igmp=$DEFAULT_IGMP
  ver_mld=$DEFAULT_MLD
else
  ver_igmp=$1
  ver_mld=$(( ver_igmp > 1 ? ver_igmp - 1 : 0 ))
fi

shift
if [ $# -gt 0 ]; then
  INTERFACES=("$@")
else
  INTERFACES=("${ALL_INTERFACES[@]}")
fi

for iface in "${INTERFACES[@]}"; do
  sudo sysctl -w net.ipv4.conf.${iface}.force_igmp_version=$ver_igmp
  sudo sysctl -w net.ipv6.conf.${iface}.force_mld_version=$ver_mld
done
