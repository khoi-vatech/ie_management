import '../sampling_item_entity.dart';

class ComparingArgument {
  final String? title;
  final List<SamplingItemEntity> items;

  ComparingArgument({this.title = '', this.items = const []});
}
