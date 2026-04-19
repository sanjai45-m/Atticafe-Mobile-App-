import '../Model/CategoryModel/cart_post_model.dart';
import '../Model/DashboardModel/bestseller_recommended_productdetails_model.dart';
import '../app_imports.dart';
import '../toasterr/toasterr/toast_service.dart';
import 'app_textstyle.dart';
import 'consts.dart';

// class AnimatedButtonExample extends StatelessWidget {
//   final BuildContext context;
//   final GetBestProductDetails product;
//   final bool isAvailable;
//   final double width;
//   final double height;
//   final State state;
//   final String? CustomerIDS;
//   final int? storeid;
//   final String price;
//
//   const AnimatedButtonExample({
//     super.key,
//     required this.context,
//     required this.product,
//     required this.isAvailable,
//     required this.width,
//     required this.height,
//     required this.state,
//     required this.CustomerIDS,
//     required this.storeid,
//     required this.price,
//   });
//   @override
//   Widget build(BuildContext context) {
//     return product.stockQuantity == 0
//         ? Container(
//             child: Container(
//               padding: EdgeInsets.symmetric(
//                   horizontal: width * 0.01, vertical: height * 0.01),
//               decoration: BoxDecoration(
//                 color: const Color(0xffFFE3D4),
//                 border: Border.all(color: const Color(0xffF36D27), width: 1.5),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: InkWell(
//                 child: Center(
//                   child: Text(
//                     "Out Of Stock",
//                     style: AppTextStyles.body(
//                         color: Colors.black,
//                         fontSize: DeviceUtils.isTablet(context)
//                             ? width * 0.016
//                             : width * 0.025),
//                   ),
//                 ),
//                 onTap: () {
//                   Commonmethod.failuretoaster("Out Of Stock");
//                 },
//               ),
//             ),
//           )
//         : Provider.of<ProductCountProvider>(context).productCount != null
//             ? Provider.of<ProductCountProvider>(context)
//                         .productCount!
//                         .productCounts[product.productId] !=
//                     null
//                 ? Center(
//       child: AnimatedButton(
//         onTap: () {
//           print("animated button pressed");
//         },
//         animationDuration: Duration(milliseconds: 200),
//         buttonStyle: CustomButtonStyle(
//           primaryColor: Color(0xffF36D27),
//           secondaryColor: Color(0xffFFE3D4),
//           elevation: 6.0,
//           iconCornerRadius: 6.0,
//           counterCornerRadius: 10.0,
//           initialTextStyle:
//           TextStyle(fontSize: 20, color: Colors.white),
//         ),
//         initialCounter: Provider.of<ProductCountProvider>(
//             context,
//             listen: false)
//             .productCount!
//             .productCounts[product.productId]!,
//         onCounterChanged: (newCount) {
//           if (!isAvailable) return;
//
//           Provider.of<ProductCountProvider>(context, listen: false)
//               .productCount!
//               .productCounts[product.productId] = newCount;
//
//           Future.microtask(() async {
//             final addToCartProvider =
//             Provider.of<NonAddToCartProvider>(context, listen: false);
//
//             if (newCount == 0) {
//               await addToCartProvider.addNonCustomizableToCart(
//                 customerId: int.parse(CustomerIDS.toString()),
//                 storeId: int.parse(storeid.toString()),
//                 productId: product.productId,
//                 price: 0,
//                 quantity: 0,
//               );
//               Provider.of<ProductCountProvider>(context, listen: false)
//                   .productCount!
//                   .productCounts
//                   .remove(product.productId);
//             } else {
//               await addToCartProvider.addNonCustomizableToCart(
//                 customerId: int.parse(CustomerIDS.toString()),
//                 storeId: int.parse(storeid.toString()),
//                 productId: product.productId,
//                 price: newCount * product.productPrice,
//                 quantity: newCount,
//               );
//             }
//
//             state.setState(() {}); // Refresh UI if needed
//           });
//         },
//         maxCount: product.stockQuantity,
//       ),
//     )
//                 : _buildInitialAddButton(context)
//             : _buildInitialAddButton(context);
//   }
//
//   Widget _buildInitialAddButton(BuildContext context) {
//     return Center(
//       child: Material(
//         elevation: 6.0,
//         borderRadius: BorderRadius.circular(6.0),
//         child: InkWell(
//           onTap: isAvailable
//               ? () async {
//             if (!isAvailable) return;
//             if (Commonmethod.CustomerId.isNotEmpty) {
//               triggerVibration();
//               final addToCartProvider = Provider.of<AddToCartProvider>(
//                   context,
//                   listen: false);
//               bool isAdded = await addToCartProvider.addToCart(
//                 int.parse(CustomerIDS!),
//                 storeid!,
//                 AddToCartRequest(
//                   products: [
//                     Productadd(
//                       productId: product.productId,
//                       cartProductMapId: 0,
//                       productPrice: product.productPrice,
//                       sizeMappingIds: product.isCustomizable
//                           ? product.sizeDetails
//                           .where((e) => e.isDefault)
//                           .map((e) => e.sizeMappingId)
//                           .toList()
//                           : [],
//                       quantity: 1,
//                       toppingMapIds: [],
//                     )
//                   ],
//                   price: product.productPrice,
//                 ),
//               );
//               Provider.of<ProductCountProvider>(context, listen: false)
//                   .fetchProductCount(
//                   int.parse(Commonmethod.CustomerId));
//             } else {
//               Navigator.pushReplacementNamed(context, '/Login');
//             }
//           }
//               : null,
//           child: AnimatedContainer(
//             duration: Duration(milliseconds: 200),
//             width: 25,
//             height: 25,
//             decoration: BoxDecoration(
//               color: Color(0xffFFE3D4),
//               border: Border.all(
//                   color: isAvailable ? Color(0xffF36D27) : Colors.grey),
//               borderRadius: BorderRadius.circular(6.0),
//             ),
//             child: Center(
//               child: Icon(
//                 Icons.add,
//                 size: 20,
//                 color: isAvailable ? Color(0xffF36D27) : Colors.grey,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class AnimatedButton extends StatefulWidget {
//   final CustomButtonStyle buttonStyle;
//   final Duration animationDuration;
//   final VoidCallback onTap;
//   final int initialCounter;
//   final Function(int) onCounterChanged;
//   final int? maxCount;
//   AnimatedButton({
//     required this.animationDuration,
//     required this.buttonStyle,
//     required this.onTap,
//     required this.initialCounter,
//     required this.onCounterChanged,
//     this.maxCount,
//   });
//   @override
//   _AnimatedButtonState createState() => _AnimatedButtonState();
// }
//
// class _AnimatedButtonState extends State<AnimatedButton>
//     with TickerProviderStateMixin {
//   late AnimationController _controller;
//   late ButtonState _currentState;
//   late int _counter;
//   @override
//   void initState() {
//     super.initState();
//     _currentState = widget.initialCounter > 0
//         ? ButtonState.SHOW_ONLY_ICON
//         : ButtonState.SHOW_ONLY_ICON;
//     _counter = widget.initialCounter;
//     _controller =
//         AnimationController(vsync: this, duration: widget.animationDuration);
//     _controller.addStatusListener((status) {
//       if (status == AnimationStatus.completed) {
//         setState(() {
//           _currentState = ButtonState.SHOW_COUNTER;
//         });
//         widget.onTap();
//       }
//     });
//     if (widget.initialCounter > 0) {
//       _controller
//           .forward(); // Trigger animation if restoring from counter state
//     }
//   }
//
//   @override
//   void didUpdateWidget(AnimatedButton oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.initialCounter != widget.initialCounter) {
//       setState(() {
//         _counter = widget.initialCounter;
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     double iconStateWidth = 25;
//     double iconStateHeight = 25;
//     double counterStateWidth = 70;
//     double counterStateHeight = 30;
//     return Material(
//       color: Colors.transparent,
//       elevation: widget.buttonStyle.elevation,
//       borderRadius: BorderRadius.all(
//         Radius.circular(
//           _currentState == ButtonState.SHOW_ONLY_ICON
//               ? widget.buttonStyle.iconCornerRadius
//               : widget.buttonStyle.counterCornerRadius,
//         ),
//       ),
//       child: InkWell(
//         onTap: () {
//           if (_currentState == ButtonState.SHOW_ONLY_ICON) {
//             setState(() {
//               _counter = 1;
//             });
//             _controller.forward(); // Start animation
//             widget.onCounterChanged(_counter);
//           }
//         },
//
//         child: AnimatedContainer(
//             duration: widget.animationDuration,
//             height: _currentState == ButtonState.SHOW_ONLY_ICON
//                 ? iconStateHeight
//                 : counterStateHeight,
//             width: _currentState == ButtonState.SHOW_ONLY_ICON
//                 ? iconStateWidth
//                 : counterStateWidth,
//             decoration: BoxDecoration(
//               color: _currentState == ButtonState.SHOW_ONLY_ICON
//                   ? widget.buttonStyle.secondaryColor
//                   : widget.buttonStyle.primaryColor,
//               border: Border.all(
//                   color: _currentState == ButtonState.SHOW_ONLY_ICON
//                       ? widget.buttonStyle.primaryColor
//                       : Colors.transparent),
//               borderRadius: BorderRadius.all(
//                 Radius.circular(
//                   _currentState == ButtonState.SHOW_ONLY_ICON
//                       ? widget.buttonStyle.iconCornerRadius
//                       : widget.buttonStyle.counterCornerRadius,
//                 ),
//               ),
//             ),
//             child: AnimatedSwitcher(
//               duration: widget.animationDuration,
//               child: _currentState == ButtonState.SHOW_ONLY_ICON
//                   ? _buildIconOnlyWidget()
//                   : _buildCounterWidget(),
//             )),
//       ),
//     );
//   }
//
//   Widget _buildIconOnlyWidget() {
//     return Center(
//       key: ValueKey("icon_only"),
//       child: Icon(
//         Icons.add,
//         size: 20,
//         color: widget.buttonStyle.primaryColor,
//       ),
//     );
//   }
//
//   Widget _buildCounterWidget() {
//     return FittedBox(
//       key: ValueKey("counter_widget"),
//       fit: BoxFit.scaleDown,
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           InkWell(
//             onTap: () {
//               setState(() {
//                 _counter--;
//                 if (_counter == 0) {
//                   _currentState = ButtonState.SHOW_ONLY_ICON;
//                   widget.onCounterChanged(_counter);
//                 } else {
//                   widget.onCounterChanged(_counter);
//                 }
//               });
//             },
//             child: Padding(
//               padding: const EdgeInsets.all(4),
//               child: Icon(
//                 Icons.remove,
//                 color: Colors.white,
//                 size: 20,
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 6.0),
//             child: Text(
//               '$_counter',
//               style: TextStyle(fontSize: 18, color: Colors.white),
//             ),
//           ),
//           InkWell(
//             onTap: () {
//               if (widget.maxCount != null && _counter >= widget.maxCount!) {
//                 Commonmethod.failuretoaster("Out Of Stock");
//                 return;
//               }
//               setState(() {
//                 _counter++;
//                 widget.onCounterChanged(_counter);
//               });
//             },
//             child: Padding(
//               padding: const EdgeInsets.all(4),
//               child: Icon(
//                 Icons.add,
//                 color: Colors.white,
//                 size: 20,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class CustomButtonStyle {
//   final TextStyle initialTextStyle;
//   final Color primaryColor, secondaryColor;
//   final double elevation;
//   final double iconCornerRadius, counterCornerRadius;
//   CustomButtonStyle({
//     required this.primaryColor,
//     required this.secondaryColor,
//     required this.initialTextStyle,
//     required this.elevation,
//     required this.iconCornerRadius,
//     required this.counterCornerRadius,
//   });
// }
//
// enum ButtonState {
//   SHOW_ONLY_ICON,
//   SHOW_COUNTER,
// }

class AddButtonOrCounterWidget extends StatelessWidget {
  final BuildContext context;
  final GetBestProductDetails product;
  final bool isAvailable;
  final double width;
  final double height;
  final State state;
  final String? CustomerIDS;
  final int? storeid;
  final String price;

  const AddButtonOrCounterWidget({
    super.key,
    required this.context,
    required this.product,
    required this.isAvailable,
    required this.width,
    required this.height,
    required this.state,
    required this.CustomerIDS,
    required this.storeid,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return  product.stockQuantity == 0
        ? Container(
      child: Container(
        padding:  EdgeInsets.symmetric(horizontal: width * 0.01, vertical: height * 0.01),
        decoration: BoxDecoration(
          color: const Color(0xffFFE3D4),
          border: Border.all(color: const Color(0xffF36D27), width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          child: Center(
            child: Text(
              "Out Of Stock",
              style: AppTextStyles.body(color: Colors.black, fontSize:DeviceUtils.isTablet(context) ?width * 0.016: width * 0.025),
            ),
          ),
          onTap: () {ToastService.showError(context,"Out Of Stock");},
        ),
      ),
    )
        : Provider.of<ProductCountProvider>(context).productCount != null
        ? Provider.of<ProductCountProvider>(context).productCount!.productCounts[product.productId] != null
        ? Transform.translate (
        offset:  const Offset(-6, 0),
        child: SizedBox(
          child: Container(
            padding:  const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            decoration: BoxDecoration(
              color:  const Color(0xffFFE3D4),
              border: Border.all(color:  const Color(0xffF36D27), width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                    onTap: () async {
                      triggerVibration();
                      if (!isAvailable) return;
                      int currentCount = Provider.of<ProductCountProvider>(context, listen: false)
                          .productCount!.productCounts[product.productId] ?? 0;
                      if (currentCount > 1) {
                        final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                        await addToCartProvider.addNonCustomizableToCart(
                          customerId: int.parse(CustomerIDS.toString()),
                          storeId: int.parse(storeid.toString()),
                          productId: product.productId,
                          price: (currentCount - 1) *  product.productPrice,
                          quantity: currentCount - 1,
                        );

                        Provider.of<ProductCountProvider>(context, listen: false)
                            .productCount!.productCounts[product.productId] = currentCount - 1;
                      }
                      else if (currentCount == 1) {
                        final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                        await addToCartProvider.addNonCustomizableToCart(
                          customerId: int.parse(CustomerIDS.toString()),
                          storeId: int.parse(storeid.toString()),
                          productId: product.productId,
                          price: 0, quantity: 0,
                        );
                        Provider.of<ProductCountProvider>(context, listen: false)
                            .productCount!.productCounts.remove(product.productId);
                      }
                      state.setState(() {});
                    },
                    child:  Padding(padding: const EdgeInsets.all(1),
                      child: Icon(Icons.remove, color: Colors.black, size: DeviceUtils.isTablet(context) ? 25 :20 ),
                    )),
                Text(
                  Provider.of<ProductCountProvider>(context, listen: false).productCount!.productCounts[product.productId].toString(),
                  style: AppTextStyles.body(color: const Color(0xffF36D27),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                InkWell(
                    onTap: () async {
                      triggerVibration();
                      if (!isAvailable) return;
                      int currentCount = Provider.of<ProductCountProvider>(context, listen: false).productCount!.productCounts[product.productId] ?? 0;

                      if (currentCount >= product.stockQuantity!) {
                        ToastService.showError(context,"Out Of Stock");
                        return;
                      }

                      final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);

                      await addToCartProvider.addNonCustomizableToCart(
                        customerId: int.parse(CustomerIDS.toString()),
                        storeId: int.parse(storeid.toString()),
                        productId: product.productId,
                        price: (currentCount + 1) *  product.productPrice,
                        quantity: currentCount + 1,
                      );
                      Provider.of<ProductCountProvider>(context, listen: false).productCount!.productCounts[product.productId] = currentCount + 1;
                      state.setState(() {});
                    },
                    child:Padding(
                      padding: const EdgeInsets.all(1),
                      child: Icon(Icons.add,
                        color: Colors.black,
                        size: DeviceUtils.isTablet(context) ? 25 :20 ,),
                    )),
              ],
            ),
          ),
        ))
        : _buildInitialAddButton(context)
        : _buildInitialAddButton(context);

  }

  Widget _buildInitialAddButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: width * 0.06,
          top: height * 0.001),
      child: GestureDetector(
        onTap: isAvailable
            ? () async {
          if (!isAvailable) return;
          if (Commonmethod.CustomerId.isNotEmpty) {
            triggerVibration();
            final addToCartProvider = Provider.of<AddToCartProvider>(context, listen: false);
            bool isAdded = await addToCartProvider.addToCart(
              int.parse(CustomerIDS!), storeid!,
              AddToCartRequest(
                products: [
                  Productadd(
                    productId: product.productId,
                    cartProductMapId: 0,
                    productPrice:  product.productPrice,
                    toppingMapIds: [],
                    sizeMappingIds: product.isCustomizable ? product.sizeDetails.where((e) => e.isDefault).map((e) => e.sizeMappingId).toList() : [],
                    quantity: 1,
                  )
                ], price:  product.productPrice,),
            );
            Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(Commonmethod.CustomerId));
          } else {
            Navigator.pushReplacementNamed(context, '/Login');}
        }: null,
        child: Icon(
          Icons.add_circle_rounded,
          color: isAvailable ? const Color(0xFFF36D27) : Colors.grey,
          size:DeviceUtils.isTablet(context)?width * 0.05 : width * 0.075,
        ),
      ),
    );
  }
}