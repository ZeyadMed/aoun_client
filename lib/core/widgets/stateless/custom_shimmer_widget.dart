part of '../widgets.dart';

class CustomShimmerWidget extends StatelessWidget {
  final double? height;
  final double? width;
  final Color? baseColor;
  final Color? highlightColor;
  final BoxShape? shape;
  final double? radius;

  const CustomShimmerWidget({
    super.key,
    this.height = 50,
    this.shape = BoxShape.rectangle,
    this.width = double.infinity,
    this.baseColor,
    this.highlightColor,
    this.radius,
  });

  const CustomShimmerWidget.circular({
    super.key,
    this.baseColor,
    this.highlightColor,
    double dimension = 20,
  }) : height = dimension,
       width = dimension,
       radius = null,
       shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    final Color effectiveBaseColor = baseColor ?? AppColors.bgTertiary;
    final Color effectiveHighlightColor =
        highlightColor ?? AppColors.bgSecondary;

    return Shimmer.fromColors(
      baseColor: effectiveBaseColor,
      highlightColor: effectiveHighlightColor,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: effectiveBaseColor,
          shape: shape!,
          borderRadius: shape == BoxShape.circle
              ? null
              : BorderRadius.circular(radius ?? 10),
        ),
      ),
    );
  }
}
