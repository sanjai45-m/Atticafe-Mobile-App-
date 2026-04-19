import '../../app_imports.dart';

class CustomDropdownButton extends StatefulWidget {
  @override
  _CustomDropdownButtonState createState() => _CustomDropdownButtonState();
}

class _CustomDropdownButtonState extends State<CustomDropdownButton> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  void _toggleDropdown() {
    if (_overlayEntry == null) {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
    } else {
      _removeDropdown();
    }
  }

  void _removeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Size size = renderBox.size;
    Offset offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx,
        top: offset.dy - 180, // Show above the tap area
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, -size.height),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Image.asset('Assets/pay.png', width: 30),
                    title: Text("Pay with Razorpay"),
                    onTap: () {
                      _removeDropdown();
                      setState(() {
                        // update state here
                      });
                    },
                  ),
                  Divider(),
                  ListTile(
                    leading: Image.asset('Assets/gift.png', width: 30),
                    title: Text("Pay with Gift Card"),
                    subtitle: Text("Balance ₹200"),
                    onTap: () {
                      _removeDropdown();
                      setState(() {
                        // update state here
                      });
                    },
                  ),
                  Divider(),
                  ListTile(
                    leading: Image.asset('Assets/Navbar/wallet.png', width: 30),
                    title: Text("Pay with Wallet"),
                    subtitle: Text("Balance ₹500.00"),
                    onTap: () {
                      _removeDropdown();
                      setState(() {
                        // update state here
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Select Payment"),
              Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }
}
