import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio_api/portfolio_api.dart';

import '../core/session.dart';
import '../core/ui.dart';

const pageKeys = ['home', 'about', 'services', 'projects', 'contact'];

Map<String, dynamic> initialPage(String key) {
  final title = '${key[0].toUpperCase()}${key.substring(1)}';
  return {
    'status': 'draft',
    'content': {
      key == 'home' ? 'hero' : 'intro': {
        'title': key == 'home' ? 'Build software that moves forward' : title,
        'description':
            'Review and replace this starter copy before publishing.',
      },
      if (key == 'contact')
        'form': {
          'name_label': 'Name',
          'email_label': 'Email',
          'subject_label': 'Subject',
          'message_label': 'Message',
          'submit_label': 'Send message',
          'subject_options': <String>[],
        },
      'section_headings': <String, dynamic>{},
    },
    'seo': {
      'title': '$title | Bannan Studio',
      'meta_description': 'Bannan Studio $key page.',
      'canonical_url': null,
      'robots_index': true,
      'robots_follow': true,
    },
    'og_image_media_id': null,
    'featured_entry_ids': <int>[],
  };
}

class WebsitePagesScreen extends ConsumerStatefulWidget {
  const WebsitePagesScreen({super.key});
  @override
  ConsumerState<WebsitePagesScreen> createState() => _WebsitePagesScreenState();
}

class _WebsitePagesScreenState extends ConsumerState<WebsitePagesScreen> {
  List<AdminPage>? pages;
  Object? failure;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await ref.read(apiProvider).pages();
      if (mounted) {
        setState(() {
          pages = result;
          failure = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          failure = e;
          pages ??= [];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Website pages')),
    body: SafeArea(
      child: pages == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: load,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  if (failure != null) ErrorPanel(failure!, retry: load),
                  const Text(
                    'Saving a page as draft immediately hides its published version.',
                  ),
                  const SizedBox(height: 16),
                  for (final key in pageKeys)
                    Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(label(key)),
                        subtitle: Text(
                          pages!
                                  .where((p) => p.page_key == key)
                                  .firstOrNull
                                  ?.status ??
                              'Not initialized',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await context.push('/website-pages/$key');
                          if (mounted) load();
                        },
                      ),
                    ),
                ],
              ),
            ),
    ),
  );
}

class PageEditorScreen extends ConsumerStatefulWidget {
  final String pageKey;
  const PageEditorScreen(this.pageKey, {super.key});
  @override
  ConsumerState<PageEditorScreen> createState() => _PageEditorScreenState();
}

class _PageEditorScreenState extends ConsumerState<PageEditorScreen> {
  Map<String, dynamic>? value;
  Object? failure;
  bool busy = false, missing = false, dirty = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final page = await ref.read(apiProvider).page(widget.pageKey);
      value = {
        'status': page.status,
        'content': jsonDecode(jsonEncode(page.content)),
        'seo': Map<String, dynamic>.from(page.seo)..remove('og_image'),
        'og_image_media_id': page.og_image_media_id,
        'featured_entry_ids': page.featured_entry_ids,
      };
      missing = false;
      failure = null;
    } on ApiFailure catch (e) {
      if (e.status == 404) {
        missing = true;
        value = null;
        failure = null;
      } else {
        failure = e;
      }
    } catch (e) {
      failure = e;
    }
    if (mounted) setState(() {});
  }

  void changed() => setState(() => dirty = true);

  Future<void> save() async {
    if (value == null || busy) return;
    if (value!['status'] == 'draft' &&
        !await confirm(
          context,
          'Save as draft?',
          'The currently published page will become unavailable from the public API.',
          action: 'Save draft',
        )) {
      return;
    }
    setState(() {
      busy = true;
      failure = null;
    });
    try {
      await ref
          .read(apiProvider)
          .putPage(
            widget.pageKey,
            WritePayload('PageWrite', Map<String, dynamic>.from(value!)),
          );
      dirty = false;
      await load();
      if (mounted) notice(context, 'Saved. Latest server data loaded.');
    } catch (e) {
      if (mounted) setState(() => failure = e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !dirty && !busy,
    onPopInvokedWithResult: (didPop, _) async {
      if (!didPop &&
          await confirm(
            context,
            'Discard unsaved changes?',
            'Your page edits will be lost.',
            action: 'Discard',
          ) &&
          context.mounted) {
        setState(() => dirty = false);
        Navigator.pop(context);
      }
    },
    child: Scaffold(
      appBar: AppBar(title: Text('${label(widget.pageKey)} page')),
      body: SafeArea(
        child: value == null && !missing && failure == null
            ? const Center(child: CircularProgressIndicator())
            : PageBody(
                children: [
                  if (failure != null) ErrorPanel(failure!, retry: load),
                  if (missing) ...[
                    const Text('This page has not been initialized.'),
                    FilledButton(
                      onPressed: () => setState(() {
                        value = initialPage(widget.pageKey);
                        missing = false;
                        dirty = true;
                      }),
                      child: const Text('Initialize draft'),
                    ),
                  ] else if (value != null) ...[
                    DropdownButtonFormField<String>(
                      initialValue: value!['status'] as String,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        DropdownMenuItem(value: 'draft', child: Text('Draft')),
                        DropdownMenuItem(
                          value: 'published',
                          child: Text('Published'),
                        ),
                      ],
                      onChanged: busy
                          ? null
                          : (v) {
                              value!['status'] = v;
                              changed();
                            },
                    ),
                    const SizedBox(height: 24),
                    if ([
                      'home',
                      'about',
                      'services',
                      'projects',
                      'contact',
                    ].contains(widget.pageKey))
                      _PageFieldControls(
                        pageKey: widget.pageKey,
                        content: value!['content'] as Map<String, dynamic>,
                        onChanged: changed,
                      ),
                    if ([
                      'home',
                      'about',
                      'services',
                      'projects',
                      'contact',
                    ].contains(widget.pageKey))
                      const SizedBox(height: 16),
                    _MapFields(
                      title: 'Page content',
                      value: value!['content'] as Map<String, dynamic>,
                      onChanged: changed,
                    ),
                    const SizedBox(height: 24),
                    _MapFields(
                      title: 'Search and sharing',
                      value: value!['seo'] as Map<String, dynamic>,
                      onChanged: changed,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: value!['og_image_media_id']?.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Open Graph ready media ID',
                        helperText: 'Clear to use no page-specific image.',
                      ),
                      onChanged: (v) {
                        value!['og_image_media_id'] = v.trim().isEmpty
                            ? null
                            : int.tryParse(v);
                        changed();
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: (value!['featured_entry_ids'] as List).join(
                        ', ',
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Featured entry IDs in display order',
                      ),
                      onChanged: (v) {
                        value!['featured_entry_ids'] = v
                            .split(',')
                            .map((e) => int.tryParse(e.trim()))
                            .whereType<int>()
                            .toList();
                        changed();
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : save,
                      child: Text(busy ? 'Saving…' : 'Save complete page'),
                    ),
                  ],
                ],
              ),
      ),
    ),
  );
}

class _MapFields extends StatelessWidget {
  final String title;
  final Map<String, dynamic> value;
  final VoidCallback onChanged;
  const _MapFields({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      for (final entry in value.entries.toList()) ...[
        if (entry.value is Map<String, dynamic>)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _MapFields(
                title: label(entry.key),
                value: entry.value as Map<String, dynamic>,
                onChanged: onChanged,
              ),
            ),
          )
        else if (entry.value is bool)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label(entry.key)),
            value: entry.value as bool,
            onChanged: (v) {
              value[entry.key] = v;
              onChanged();
            },
          )
        else if (entry.value is List)
          _ListField(
            name: entry.key,
            values: entry.value as List,
            onChanged: onChanged,
          )
        else
          TextFormField(
            initialValue: entry.value?.toString() ?? '',
            keyboardType: entry.value is int
                ? const TextInputType.numberWithOptions(signed: true)
                : TextInputType.text,
            maxLines: ['description', 'meta_description'].contains(entry.key)
                ? 4
                : 1,
            decoration: InputDecoration(labelText: label(entry.key)),
            onChanged: (v) {
              value[entry.key] = entry.value is int
                  ? int.tryParse(v)
                  : v.trim().isEmpty && entry.value == null
                  ? null
                  : v;
              onChanged();
            },
          ),
        const SizedBox(height: 12),
      ],
    ],
  );
}

class _ListField extends StatelessWidget {
  final String name;
  final List values;
  final VoidCallback onChanged;
  const _ListField({
    required this.name,
    required this.values,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label(name), style: Theme.of(context).textTheme.titleMedium),
      for (var i = 0; i < values.length; i++)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: values[i] is Map<String, dynamic>
                      ? _MapFields(
                          title: '${label(name)} ${i + 1}',
                          value: values[i] as Map<String, dynamic>,
                          onChanged: onChanged,
                        )
                      : TextFormField(
                          initialValue: values[i].toString(),
                          onChanged: (v) {
                            values[i] = v;
                            onChanged();
                          },
                        ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () {
                    values.removeAt(i);
                    onChanged();
                  },
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        ),
      OutlinedButton.icon(
        onPressed: () {
          values.add(
            name == 'subject_options'
                ? ''
                : <String, dynamic>{
                    'title': '',
                    'description': '',
                    'icon_key': '',
                    'label': '',
                    'value': '',
                    'period': '',
                    'url': '',
                    'sort_order': values.length,
                    'is_visible': true,
                  },
          );
          onChanged();
        },
        icon: const Icon(Icons.add),
        label: Text('Add ${label(name)} item'),
      ),
    ],
  );
}

class _PageFieldControls extends StatelessWidget {
  final String pageKey;
  final Map<String, dynamic> content;
  final VoidCallback onChanged;
  const _PageFieldControls({
    required this.pageKey,
    required this.content,
    required this.onChanged,
  });

  void add(String key, dynamic value) {
    content[key] = value;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final leadKey = pageKey == 'home' ? 'hero' : 'intro';
    final leadLabel = label(leadKey);
    final listSections = switch (pageKey) {
      'home' => const [
        'highlights',
        'metrics',
        'service_cards',
        'value_propositions',
        'process_steps',
      ],
      'about' => const [
        'highlights',
        'principles',
        'journey_phases',
        'philosophy_items',
        'specializations',
      ],
      'services' => const [
        'highlights',
        'capabilities',
        'solutions',
        'delivery_steps',
      ],
      'projects' => const ['highlights', 'delivery_steps'],
      'contact' => const <String>[],
      _ => const <String>[],
    };
    final headingSections = [
      ...listSections,
      'featured_projects',
      'team_members',
      'services',
    ];
    final lead = content[leadKey] is Map<String, dynamic>
        ? content[leadKey] as Map<String, dynamic>
        : <String, dynamic>{};
    final headings = content['section_headings'] is Map<String, dynamic>
        ? content['section_headings'] as Map<String, dynamic>
        : <String, dynamic>{};
    final actions = <Widget>[
      for (final field in ['eyebrow', 'highlighted_text'])
        if (!lead.containsKey(field))
          ActionChip(
            key: ValueKey('$pageKey-add-$leadKey-$field'),
            label: Text('Add $leadLabel ${label(field)}'),
            onPressed: () {
              lead[field] = '';
              content[leadKey] = lead;
              onChanged();
            },
          ),
      for (final field in ['primary_cta', 'secondary_cta'])
        if (lead[field] is! Map)
          ActionChip(
            key: ValueKey('$pageKey-add-$leadKey-$field'),
            label: Text('Add $leadLabel ${label(field)}'),
            onPressed: () {
              lead[field] = <String, dynamic>{'label': '', 'url': ''};
              content[leadKey] = lead;
              onChanged();
            },
          ),
      for (final section in listSections)
        if (content[section] is! List)
          ActionChip(
            key: ValueKey('$pageKey-add-$section'),
            label: Text('Add ${label(section)}'),
            onPressed: () => add(section, <Map<String, dynamic>>[]),
          ),
      if (pageKey == 'contact' && content['form'] is! Map)
        ActionChip(
          key: const ValueKey('contact-add-form'),
          label: const Text('Add Form'),
          onPressed: () => add('form', <String, dynamic>{
            'name_label': '',
            'email_label': '',
            'subject_label': '',
            'message_label': '',
            'submit_label': '',
            'sending_label': '',
            'success_message': '',
            'error_message': '',
            'confidentiality_note': '',
            'subject_options': <String>[],
          }),
        ),
      if (content['cta'] is! Map)
        ActionChip(
          key: ValueKey('$pageKey-add-cta'),
          label: const Text('Add CTA'),
          onPressed: () => add('cta', <String, dynamic>{
            'eyebrow': '',
            'title': '',
            'description': '',
            'button_label': '',
            'button_url': '',
          }),
        ),
      for (final section in headingSections)
        if (headings[section] is! Map)
          ActionChip(
            key: ValueKey('$pageKey-add-heading-$section'),
            label: Text('Add ${label(section)} heading'),
            onPressed: () {
              headings[section] = <String, dynamic>{
                'eyebrow': '',
                'title': '',
                'description': '',
              };
              content['section_headings'] = headings;
              onChanged();
            },
          ),
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add missing ${label(pageKey)} fields',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Add only the sections used by the website, then complete their required titles before saving.',
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ),
      ),
    );
  }
}
