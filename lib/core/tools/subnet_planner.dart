/// Subnet planning: split a network into equal or VLSM subnets (module 13).
library;

import 'network_calculator.dart' show formatIpv4, parseIpv4;

const int _maxPlannedSubnets = 4096;

class PlannedSubnet {
  const PlannedSubnet({
    required this.network,
    required this.prefix,
    required this.usableHosts,
  });

  final String network;
  final int prefix;
  final int usableHosts;

  @override
  String toString() => '$network/$prefix';
}

int? _parseBase(String base, int prefix) {
  if (prefix < 0 || prefix > 32) return null;

  final parts = base.trim().split('/');
  if (parts.length > 2) return null;
  final address = parseIpv4(parts.first);
  if (!address.isValid) return null;

  final parsedPrefix = parts.length == 2 ? int.tryParse(parts[1]) : prefix;
  if (parsedPrefix == null ||
      parsedPrefix < 0 ||
      parsedPrefix > 32 ||
      parsedPrefix != prefix) {
    return null;
  }

  final mask = _maskForPrefix(prefix);
  return address.address! & mask;
}

int _maskForPrefix(int prefix) =>
    prefix == 0 ? 0 : (0xFFFFFFFF << (32 - prefix)) & 0xFFFFFFFF;

int _usableHosts(int prefix) {
  if (prefix == 32) return 1;
  if (prefix == 31) return 2;
  return (1 << (32 - prefix)) - 2;
}

/// Splits a base IPv4 network into [count] equal CIDR subnets.
///
/// The count must be a power of two, the optional CIDR in [base] must match
/// [prefix], and at most 4096 subnets are generated to avoid blocking the UI.
/// Returns null for invalid or impossible input.
List<PlannedSubnet>? splitIntoEqualSubnets(
  String base,
  int prefix,
  int count,
) {
  final network = _parseBase(base, prefix);
  if (network == null ||
      count < 1 ||
      count > _maxPlannedSubnets ||
      (count & (count - 1)) != 0) {
    return null;
  }

  var extraBits = 0;
  for (var remaining = count; remaining > 1; remaining >>= 1) {
    extraBits++;
  }
  final newPrefix = prefix + extraBits;
  if (newPrefix > 32) return null;

  final step = 1 << (32 - newPrefix);
  final usable = _usableHosts(newPrefix);
  return List.generate(count, (index) {
    return PlannedSubnet(
      network: formatIpv4(network + index * step),
      prefix: newPrefix,
      usableHosts: usable,
    );
  });
}

/// VLSM: allocates subnets for required host counts (largest first).
///
/// Returns null if any request is invalid or cannot fit inside the base
/// network. At most 4096 subnets are accepted to keep planning responsive.
List<PlannedSubnet>? allocateVlsm(
  String base,
  int prefix,
  List<int> hostCounts,
) {
  final network = _parseBase(base, prefix);
  if (network == null ||
      hostCounts.isEmpty ||
      hostCounts.length > _maxPlannedSubnets ||
      hostCounts.any((hosts) => hosts <= 0)) {
    return null;
  }

  final sorted = [...hostCounts]..sort((a, b) => b.compareTo(a));
  final networkEnd = network | (~_maskForPrefix(prefix) & 0xFFFFFFFF);
  var current = network;
  final result = <PlannedSubnet>[];

  for (final hosts in sorted) {
    final subnetPrefix = _prefixForHosts(hosts);
    if (subnetPrefix == null || subnetPrefix < prefix) return null;

    final size = 1 << (32 - subnetPrefix);
    final subnetEnd = current + size - 1;
    if (subnetEnd > networkEnd) return null;

    result.add(PlannedSubnet(
      network: formatIpv4(current),
      prefix: subnetPrefix,
      usableHosts: _usableHosts(subnetPrefix),
    ));
    current += size;
  }

  return result;
}

int? _prefixForHosts(int hosts) {
  for (var prefix = 32; prefix >= 0; prefix--) {
    if (_usableHosts(prefix) >= hosts) return prefix;
  }
  return null;
}

/// Basic IPv6 validation (groups of 1–4 hex digits, "::" at most once).
bool isValidIpv6(String input) {
  final trimmed = input.trim();
  if (!trimmed.contains(':')) return false;
  if (trimmed.countMatches('::') > 1) return false;
  final parts = trimmed.split(':');
  if (parts.length > 9) return false;
  var nonEmpty = 0;
  for (final part in parts) {
    if (part.isEmpty) continue;
    nonEmpty++;
    if (part.length > 4 || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(part)) {
      return false;
    }
  }
  if (nonEmpty == 0) return false;
  final hasCompression = trimmed.contains('::');
  if (hasCompression) return nonEmpty <= 7;
  return nonEmpty == 8;
}

extension _CountExtension on String {
  int countMatches(String pattern) {
    return split(pattern).length - 1;
  }
}
