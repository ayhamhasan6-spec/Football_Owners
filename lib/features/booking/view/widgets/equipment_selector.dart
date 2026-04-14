import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../equipment/model/equipment_model.dart';

class EquipmentSelector extends StatefulWidget {
  // ✅ Accept RxList directly so Obx inside can track changes
  final RxList<Map<String, dynamic>> availableEquipment;
  final RxList<BookingEquipment> selectedEquipment;
  final Function(List<BookingEquipment>) onSelectionChanged;
  final RxBool isLoading;

  const EquipmentSelector({
    super.key,
    required this.availableEquipment,
    required this.selectedEquipment,
    required this.onSelectionChanged,
    required this.isLoading,
  });

  @override
  State<EquipmentSelector> createState() => _EquipmentSelectorState();
}

class _EquipmentSelectorState extends State<EquipmentSelector> {
  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color deepSpace = Color(0xFF050508);
  static const Color glassWhite = Colors.white;

  void _toggleEquipment(Map<String, dynamic> eq) {
    HapticFeedback.lightImpact();

    final existingIndex = widget.selectedEquipment.indexWhere(
      (e) => e.id == eq['id'],
    );

    if (existingIndex >= 0) {
      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList.removeAt(existingIndex);
      widget.onSelectionChanged(newList);
    } else {
      final maxQty =
          (eq['quantity'] is int)
              ? eq['quantity']
              : int.tryParse(eq['quantity'].toString()) ?? 1;

      final price =
          (eq['price'] is num)
              ? (eq['price'] as num).toDouble()
              : double.tryParse(eq['price'].toString()) ?? 0.0;

      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList.add(
        BookingEquipment(
          id: eq['id'].toString(),
          name: eq['name'].toString(),
          image: eq['image']?.toString(),
          price: price,
          maxQuantity: maxQty,
        ),
      );
      widget.onSelectionChanged(newList);
    }
  }

  void _updateQuantity(BookingEquipment eq, int newQuantity) {
    HapticFeedback.lightImpact();

    if (newQuantity <= 0) {
      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList.removeWhere((e) => e.id == eq.id);
      widget.onSelectionChanged(newList);
      return;
    }

    final index = widget.selectedEquipment.indexWhere((e) => e.id == eq.id);
    if (index >= 0) {
      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList[index].quantity = newQuantity.clamp(1, eq.maxQuantity);
      widget.onSelectionChanged(newList);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Single Obx wraps everything — reacts to isLoading, availableEquipment,
    //    and selectedEquipment changes without any improper use
    return Obx(() {
      if (widget.isLoading.value) {
        return _buildLoadingState();
      }

      if (widget.availableEquipment.isEmpty) {
        return _buildEmptyState();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(),
          const SizedBox(height: 12),
          ...widget.availableEquipment.map((eq) => _buildEquipmentCard(eq)),
        ],
      ).animate().fadeIn(duration: 400.ms);
    });
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glassWhite.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(color: neonCyan, strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text(
            'loading_equipment'.tr,
            style: TextStyle(color: glassWhite.withOpacity(0.6), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glassWhite.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: glassWhite.withOpacity(0.3),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'no_equipment_available'.tr,
              style: TextStyle(
                color: glassWhite.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    final selectedCount = widget.selectedEquipment.fold<int>(
      0,
      (sum, e) => sum + e.quantity,
    );

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: neonCyan.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.sports_handball, color: neonCyan, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'equipment'.tr.toUpperCase(),
            style: TextStyle(
              color: glassWhite.withOpacity(0.6),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ),
        if (selectedCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: neonGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: neonGreen.withOpacity(0.5)),
            ),
            child: Text(
              '$selectedCount ${'items'.tr}',
              style: TextStyle(
                color: neonGreen,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEquipmentCard(Map<String, dynamic> eq) {
    final isSelected = widget.selectedEquipment.any((e) => e.id == eq['id']);
    final selectedItem =
        isSelected
            ? widget.selectedEquipment.firstWhere((e) => e.id == eq['id'])
            : null;

    final maxQty =
        (eq['quantity'] is int)
            ? eq['quantity']
            : int.tryParse(eq['quantity'].toString()) ?? 1;

    return GestureDetector(
      onTap: () => _toggleEquipment(eq),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? LinearGradient(
                    colors: [
                      neonCyan.withOpacity(0.2),
                      neonGreen.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : null,
          color: isSelected ? null : glassWhite.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected
                    ? neonCyan.withOpacity(0.5)
                    : glassWhite.withOpacity(0.1),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: neonCyan.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: -2,
                    ),
                  ]
                  : null,
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  eq['image'] != null
                      ? Image.network(
                        eq['image'].toString().trim(),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholder(),
                      )
                      : _buildPlaceholder(),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eq['name']?.toString() ?? 'Unknown',
                    style: const TextStyle(
                      color: glassWhite,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (eq['description'] != null &&
                      eq['description'].toString().isNotEmpty)
                    Text(
                      eq['description'].toString(),
                      style: TextStyle(
                        color: glassWhite.withOpacity(0.5),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.attach_money_rounded,
                        color: neonGreen,
                        size: 14,
                      ),
                      Text(
                        '${eq['price']}',
                        style: const TextStyle(
                          color: neonGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.inventory_2_outlined,
                        color: glassWhite.withOpacity(0.4),
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${'available'.tr}: $maxQty',
                        style: TextStyle(
                          color: glassWhite.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Selection indicator or quantity control
            if (isSelected && selectedItem != null)
              _buildQuantityControl(selectedItem)
            else
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: glassWhite.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: glassWhite.withOpacity(0.2)),
                ),
                child: Icon(
                  Icons.add,
                  color: glassWhite.withOpacity(0.5),
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.sports_soccer,
        color: glassWhite.withOpacity(0.3),
        size: 24,
      ),
    );
  }

  Widget _buildQuantityControl(BookingEquipment eq) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: neonCyan.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: neonCyan.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _updateQuantity(eq, eq.quantity - 1),
            child: Container(
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.remove, color: neonCyan, size: 16),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${eq.quantity}',
              style: const TextStyle(
                color: glassWhite,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          GestureDetector(
            onTap:
                eq.quantity < eq.maxQuantity
                    ? () => _updateQuantity(eq, eq.quantity + 1)
                    : null,
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.add,
                color:
                    eq.quantity < eq.maxQuantity
                        ? neonCyan
                        : glassWhite.withOpacity(0.3),
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
