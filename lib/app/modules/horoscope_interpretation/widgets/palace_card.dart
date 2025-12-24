import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/palace_info.dart';

class PalaceCard extends StatelessWidget {
  const PalaceCard({
    super.key,
    required this.palace,
    required this.onTap,
    this.showFullText = false,
  });

  final PalaceInfo palace;
  final VoidCallback onTap;
  final bool showFullText;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Image section
            SizedBox(
              height: 85.h,
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      palace.backgroundColor,
                      palace.backgroundColor.withValues(alpha: 0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                  child: Image.asset(
                    palace.imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              palace.backgroundColor,
                              palace.backgroundColor.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.image,
                            size: 40.sp,
                            color: Colors.grey[400],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Text section
            Container(
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: showFullText ? 105.h : 55.h,
              ),
              padding: EdgeInsets.all(8.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: showFullText ? 42.h : null,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            palace.name,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                              height: showFullText ? 1.2 : 1.0,
                            ),
                            textAlign: TextAlign.left,
                            maxLines: showFullText ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Arrow icon
                        Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Image.asset(
                            'assets/icons/arrow-up-right.png',
                            width: 16.w,
                            color: const Color(0xFF181D27),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    palace.description,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: const Color(0xFF262626),
                      height: showFullText ? 1.3 : 1.0,
                    ),
                    textAlign: TextAlign.left,
                    maxLines: showFullText ? 3 : 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
