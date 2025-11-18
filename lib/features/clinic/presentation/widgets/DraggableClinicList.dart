import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vedika_healthcare/core/constants/colorpalette/DoctorConsultationColorPalette.dart';
import 'package:vedika_healthcare/core/navigation/AppRoutes.dart';
import 'package:vedika_healthcare/core/navigation/MainScreen.dart'
    show MainScreenNavigator;
import 'package:vedika_healthcare/features/Vendor/DoctorConsultationVendor/Models/DoctorClinicProfile.dart';
import 'package:vedika_healthcare/features/orderHistory/presentation/view/OrderHistoryPage.dart' show OrderHistoryNavigation;

class DraggableClinicList extends StatelessWidget {
  final List<DoctorClinicProfile> clinics;
  final List<bool> expandedItems;
  final Function(int, double, double) onClinicTap;

  DraggableClinicList({
    required this.clinics,
    required this.expandedItems,
    required this.onClinicTap,
  });

  Future<void> _makeCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        // Handle error - could show a snackbar or dialog
      }
    } catch (e) {
      // Handle error
    }
  }

  void _navigateToMyOrders(BuildContext context) {
    // Set bridge for MainScreen-integrated OrderHistory
    OrderHistoryNavigation.initialTab = 5; // Clinic tab index
    Navigator.pushNamed(
      context,
      AppRoutes.orderHistory,
      arguments: {'initialTab': 5}, // Clinic tab index
    );
  }

  Widget buildDetailRow(IconData icon, String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon,
                  color: DoctorConsultationColorPalette.primaryBlue, size: 16),
              SizedBox(width: 8),
              Text(
                key,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: DoctorConsultationColorPalette.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: DoctorConsultationColorPalette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSpecializationChip(String specialization) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: EdgeInsets.only(right: 8, bottom: 8),
      decoration: BoxDecoration(
        color: DoctorConsultationColorPalette.backgroundCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: DoctorConsultationColorPalette.borderLight,
        ),
      ),
      child: Text(
        specialization,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: DoctorConsultationColorPalette.textPrimary,
        ),
      ),
    );
  }

  LatLng _getLatLngFromLocation(String location) {
    try {
      final parts = location.split(',');
      if (parts.length == 2) {
        final lat = double.parse(parts[0].trim());
        final lng = double.parse(parts[1].trim());
        return LatLng(lat, lng);
      }
    } catch (e) {
      print("Error parsing location: $e");
    }
    // Default to a fallback location if parsing fails
    return LatLng(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.3,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (_, controller) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: DoctorConsultationColorPalette.shadowLight,
                blurRadius: 8,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 6,
                  margin: EdgeInsets.only(top: 4, bottom: 6),
                  decoration: BoxDecoration(
                    color: DoctorConsultationColorPalette.borderMedium,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Nearby Clinics",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: DoctorConsultationColorPalette.textPrimary,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _navigateToMyOrders(context),
                    icon: Icon(Icons.history, size: 16),
                    label: Text("My Orders"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DoctorConsultationColorPalette.primaryBlue,
                      side: BorderSide(color: DoctorConsultationColorPalette.primaryBlue),
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
              if (clinics.isEmpty || clinics.length != expandedItems.length)
                Flexible(
                  child: Center(
                    child: Text(
                      "No clinics found nearby or matching your search.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: DoctorConsultationColorPalette.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    controller: controller,
                    itemCount: clinics.length,
                    itemBuilder: (_, index) {
                      var clinic = clinics[index];
                      bool isExpanded = expandedItems[index];

                      // Get location data
                      final latLng = _getLatLngFromLocation(clinic.location);

                      return GestureDetector(
                        onTap: () => onClinicTap(
                            index, latLng.latitude, latLng.longitude),
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          padding: EdgeInsets.all(16),
                          margin: EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color:
                                DoctorConsultationColorPalette.backgroundCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: DoctorConsultationColorPalette.borderLight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    DoctorConsultationColorPalette.shadowLight,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.1),
                                                blurRadius: 4,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: (clinic.profilePicture.isNotEmpty && 
                                              (clinic.profilePicture.startsWith('http://') || 
                                               clinic.profilePicture.startsWith('https://')))
                                              ? ClipOval(
                                                  child: Image.network(
                                                    clinic.profilePicture,
                                                    width: 56,
                                                    height: 56,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (context, error, stackTrace) {
                                                      return Container(
                                                        width: 56,
                                                        height: 56,
                                                        decoration: BoxDecoration(
                                                          shape: BoxShape.circle,
                                                          color: DoctorConsultationColorPalette.backgroundCard,
                                                        ),
                                                        child: Icon(
                                                          Icons.person,
                                                          color: DoctorConsultationColorPalette.primaryBlue,
                                                          size: 28,
                                                        ),
                                                      );
                                                    },
                                                    loadingBuilder: (context, child, loadingProgress) {
                                                      if (loadingProgress == null) return child;
                                                      return Container(
                                                        width: 56,
                                                        height: 56,
                                                        decoration: BoxDecoration(
                                                          shape: BoxShape.circle,
                                                          color: DoctorConsultationColorPalette.backgroundCard,
                                                        ),
                                                        child: Center(
                                                          child: CircularProgressIndicator(
                                                            strokeWidth: 2.5,
                                                            value: loadingProgress.expectedTotalBytes != null
                                                                ? loadingProgress.cumulativeBytesLoaded /
                                                                    loadingProgress.expectedTotalBytes!
                                                                : null,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                )
                                              : Container(
                                                  width: 56,
                                                  height: 56,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: DoctorConsultationColorPalette.backgroundCard,
                                                  ),
                                                  child: Icon(
                                                    Icons.person,
                                                    color: DoctorConsultationColorPalette.primaryBlue,
                                                    size: 28,
                                                  ),
                                                ),
                                        ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                clinic.doctorName,
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: DoctorConsultationColorPalette.textPrimary,
                                                ),
                                              ),
                                              if (clinic.clinicName != null && clinic.clinicName!.isNotEmpty) ...[
                                                SizedBox(height: 2),
                                                Text(
                                                  clinic.clinicName!,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: DoctorConsultationColorPalette.textSecondary,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                    color: DoctorConsultationColorPalette.primaryBlue,
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: DoctorConsultationColorPalette
                                        .primaryBlue,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      clinic.address,
                                      style: TextStyle(
                                        color: DoctorConsultationColorPalette
                                            .textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (isExpanded) ...[
                                Divider(
                                    color: DoctorConsultationColorPalette
                                        .borderLight),
                                buildDetailRow(
                                    Icons.phone, "Phone:", clinic.phoneNumber),
                                buildDetailRow(
                                    Icons.monetization_on,
                                    "Consultation Fee:",
                                    "₹${clinic.consultationFeesRange}"),
                                buildDetailRow(
                                    Icons.calendar_today,
                                    "Available Days:",
                                    clinic.consultationDays.join(", ")),
                                buildDetailRow(Icons.access_time, "Experience:",
                                    "${clinic.experienceYears} years"),
                                Divider(
                                    color: DoctorConsultationColorPalette
                                        .borderLight),
                                SizedBox(height: 10),
                                // 1. Specializations
                                Text(
                                  "Specializations",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: DoctorConsultationColorPalette
                                        .textPrimary,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Wrap(
                                  children: clinic.specializations.isNotEmpty
                                      ? clinic.specializations
                                          .map<Widget>((spec) =>
                                              buildSpecializationChip(spec))
                                          .toList()
                                      : [
                                          Text(
                                            "Not specified",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: DoctorConsultationColorPalette
                                                  .textSecondary,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                ),
                                SizedBox(height: 16),
                                // 2. Educational Qualifications
                                Text(
                                  "Education",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: DoctorConsultationColorPalette
                                        .textPrimary,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Wrap(
                                  children: clinic.educationalQualifications.isNotEmpty
                                      ? clinic.educationalQualifications
                                          .map<Widget>((edu) =>
                                              buildSpecializationChip(edu))
                                          .toList()
                                      : [
                                          Text(
                                            "Not specified",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: DoctorConsultationColorPalette
                                                  .textSecondary,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                ),
                                SizedBox(height: 16),
                                // 3. Language Proficiency
                                Text(
                                  "Languages",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: DoctorConsultationColorPalette
                                        .textPrimary,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Wrap(
                                  children: clinic.languageProficiency.isNotEmpty
                                      ? clinic.languageProficiency
                                          .map<Widget>((lang) =>
                                              buildSpecializationChip(lang))
                                          .toList()
                                      : [
                                          Text(
                                            "Not specified",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: DoctorConsultationColorPalette
                                                  .textSecondary,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                ),
                                SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.bookClinicAppointment,
                                            arguments: clinic,
                                          );
                                        },
                                        icon: Icon(Icons.bookmark_outline_sharp,
                                            color: Colors.white),
                                        label: Text("Book Appointment"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              DoctorConsultationColorPalette
                                                  .primaryBlue,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 12, horizontal: 16),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    ElevatedButton.icon(
                                      onPressed: () => _makeCall(clinic.phoneNumber),
                                      icon: Icon(Icons.phone, color: Colors.white),
                                      label: Text("Call"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 12, horizontal: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
