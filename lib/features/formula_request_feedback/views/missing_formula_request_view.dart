import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/industrial_app_bar.dart';
import '../../../core/widgets/industrial_inputs.dart';
import '../../../core/widgets/layout_chrome.dart';
import '../../../core/widgets/safety_banners.dart';
import '../../account_access/controllers/account_access_controller.dart';
import '../controllers/formula_request_feedback_controller.dart';
import '../models/formula_request_model.dart';

class MissingFormulaRequestView extends StatefulWidget {
  const MissingFormulaRequestView({super.key});
  @override
  State<MissingFormulaRequestView> createState() => _MissingFormulaRequestViewState();
}

class _MissingFormulaRequestViewState extends State<MissingFormulaRequestView> {
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _code = TextEditingController();
  final _brand = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<FormulaRequestFeedbackController>().clearPhoto());
  }

  @override
  void dispose() {
    _make.dispose();
    _model.dispose();
    _year.dispose();
    _code.dispose();
    _brand.dispose();
    super.dispose();
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FormulaRequestFeedbackController>();
    return Scaffold(
      appBar: const IndustrialAppBar(
        title: 'Request a Formula',
        subtitle: 'MISSING COLOR SUBMISSION',
      ),
      body: ResponsivePageBody(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    overline: 'VEHICLE & PAINT DETAILS',
                    title: 'Submit a missing formula request',
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Provide the vehicle details and optional paint plate photo. Track updates under Requests & Feedback.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  IndustrialTextField(
                    controller: _make,
                    label: 'Vehicle Make *',
                    hint: 'e.g. Toyota',
                    prefixIcon: Icons.factory_outlined,
                    textInputAction: TextInputAction.next,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 12),
                  IndustrialTextField(
                    controller: _model,
                    label: 'Vehicle Model *',
                    hint: 'e.g. Vios',
                    prefixIcon: Icons.directions_car_outlined,
                    textInputAction: TextInputAction.next,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 12),
                  IndustrialTextField(
                    controller: _year,
                    label: 'Model Year *',
                    hint: '2022',
                    prefixIcon: Icons.calendar_today_outlined,
                    isMonospace: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 12),
                  IndustrialTextField(
                    controller: _code,
                    label: 'Factory color code (optional)',
                    hint: 'e.g. 040, NH-731P',
                    prefixIcon: Icons.tag,
                    isMonospace: true,
                    textCapitalization: TextCapitalization.characters,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 12),
                  IndustrialTextField(
                    controller: _brand,
                    label: 'Preferred paint brand (optional)',
                    hint: 'e.g. PPG, Nippon, Standox',
                    prefixIcon: Icons.format_color_fill_outlined,
                    enabled: !c.busy,
                  ),
                  const SizedBox(height: 14),
                  ImageUploadSlot(
                    label: 'Reference photo (optional)',
                    subtitle: 'Paint plate, door sticker, or body panel photo',
                    file: c.pickedPhoto,
                    onPick: () => c.pickPhoto(),
                  ),
                  if (c.error != null) ...[
                    const SizedBox(height: 12),
                    InlineFeedbackBanner(message: c.error!, tone: FeedbackTone.error),
                  ],
                  const SizedBox(height: 18),
                  OchrePrimaryButton(
                    label: 'Submit Formula Request',
                    icon: Icons.send_outlined,
                    busy: c.busy,
                    operational: true,
                    onPressed: c.busy
                        ? null
                        : () async {
                            if (_make.text.trim().isEmpty ||
                                _model.text.trim().isEmpty ||
                                _year.text.trim().isEmpty) {
                              _toast('Make, model and year are required.');
                              return;
                            }
                            final uid = context.read<AccountAccessController>().user!.uid;
                            final ok = await c.submit(FormulaRequestModel(
                              userId: uid,
                              make: _make.text.trim(),
                              model: _model.text.trim(),
                              year: _year.text.trim(),
                              colorCode: _code.text.trim().toUpperCase(),
                              preferredBrand: _brand.text.trim(),
                            ));
                            if (ok && context.mounted) {
                              _toast('Request submitted. Track it under Requests & feedback.');
                              context.pop();
                            }
                          },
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
