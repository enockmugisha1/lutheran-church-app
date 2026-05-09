import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/data/hymns_data.dart';
import '../../../../core/services/hymn_service.dart' show HymnService, HymnResult, MatchType;
import '../../../../core/theme/app_colors.dart';

// ── Palette ──────────────────────────────────────────────────────────────────
const _navy   = AppColors.surface;
const _maroon = AppColors.maroon;
const _gold   = AppColors.accent;

class _P {
  // Backgrounds
  static Color bg(bool dark)      => dark ? _navy : const Color(0xFFFAF7F2);
  static Color surface(bool dark) => dark ? AppColors.card : const Color(0xFFF0EDE8);
  // Text
  static Color fg(bool dark)      => dark ? Colors.white : const Color(0xFF2D1B1B);
  static Color sub(bool dark)     => dark ? const Color(0xFF8899AA) : const Color(0xFF7A6553);
  // Dividers
  static Color divider(bool dark) => dark ? const Color(0xFF221E2A) : const Color(0xFFE4D9CE);
  // Number badge
  static Color numBg(bool dark)   => dark ? Colors.white : _maroon;
  static Color numFg(bool dark)   => dark ? _navy : Colors.white;
  // Highlight colour for search matches
  static Color accent(bool dark)  => dark ? _gold : _maroon;

  // Lyrics panel — adaptive to dark/light
  static Color lyricsPanel(bool dark)  => dark ? AppColors.surface : const Color(0xFFFAF7F2);
  static Color lyricsBorder(bool dark) => dark ? AppColors.card : _maroon.withValues(alpha: 0.18);
  static Color lyricsText(bool dark)   => dark ? Colors.white : const Color(0xFF2D1B1B);
  // Subtle watermark opacity for verse numbers / icons
  static Color lyricsWater(bool dark) =>
      dark ? Colors.white.withValues(alpha: 0.14) : _maroon.withValues(alpha: 0.10);
  static Color lyricsDim(bool dark) =>
      dark ? Colors.white.withValues(alpha: 0.35) : _maroon.withValues(alpha: 0.40);
  static Color lyricsDivider(bool dark) =>
      dark ? Colors.white.withValues(alpha: 0.07) : _maroon.withValues(alpha: 0.08);
  static Color lyricsShadow(bool dark) =>
      dark ? Colors.black.withValues(alpha: 0.45) : Colors.black.withValues(alpha: 0.07);
}

// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  Main page                                                               ║
// ╚══════════════════════════════════════════════════════════════════════════╝
class HymnsPage extends StatefulWidget {
  const HymnsPage({super.key});
  @override
  State<HymnsPage> createState() => _HymnsPageState();
}

class _HymnsPageState extends State<HymnsPage> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<List<HymnCategory>>(
      future: HymnService.categories(),
      builder: (context, snap) {
        final cats = snap.data ?? [];
        final results = _query.isNotEmpty ? HymnService.search(cats, _query) : <HymnResult>[];

        return Scaffold(
          backgroundColor: _P.bg(dark),
          body: Column(
            children: [
              _buildHeader(dark, cats),
              _buildSearchBar(dark),
              Divider(height: 1, color: _P.divider(dark)),
              Expanded(
                child: snap.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                    : snap.hasError
                        ? _ErrorWidget(error: snap.error.toString())
                        : _query.isNotEmpty
                            ? _SearchResults(results: results, dark: dark, query: _query)
                            : _CategoryList(cats: cats, dark: dark),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool dark, List<HymnCategory> cats) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 20, color: _P.fg(dark)),
            ),
            Expanded(
              child: Text(
                'Indirimbo',
                style: GoogleFonts.cinzel(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _P.fg(dark),
                ),
              ),
            ),
            if (cats.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: dark
                        ? Colors.white.withValues(alpha: 0.08)
                        : _maroon.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${HymnService.totalHymns(cats)}',
                    style: GoogleFonts.lato(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: dark ? const Color(0xFFC9A84C) : _maroon,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool dark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: _P.surface(dark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _query.isNotEmpty
                ? (dark ? _gold : _maroon).withValues(alpha: 0.4)
                : _P.divider(dark),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search_rounded, size: 20, color: _P.sub(dark)),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _ctrl,
                style: GoogleFonts.lato(fontSize: 15, color: _P.fg(dark)),
                decoration: InputDecoration(
                  hintText: 'Nimero cyangwa izina ry\'indirimbo…',
                  hintStyle: GoogleFonts.lato(fontSize: 14, color: _P.sub(dark)),
                  border: InputBorder.none,
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            if (_query.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _ctrl.clear();
                  setState(() => _query = '');
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.close_rounded, size: 18, color: _P.sub(dark)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  Category list                                                           ║
// ╚══════════════════════════════════════════════════════════════════════════╝
class _CategoryList extends StatelessWidget {
  const _CategoryList({required this.cats, required this.dark});
  final List<HymnCategory> cats;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: cats.length,
      separatorBuilder: (_, sx) => Divider(height: 1, color: _P.divider(dark)),
      itemBuilder: (context, i) => _CategoryRow(cat: cats[i], dark: dark),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.cat, required this.dark});
  final HymnCategory cat;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final first = cat.hymns.isNotEmpty ? cat.hymns.first.number : 0;
    final last  = cat.hymns.isNotEmpty ? cat.hymns.last.number  : 0;

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _HymnListPage(cat: cat, dark: dark)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            // Roman numeral badge
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _P.numBg(dark),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                cat.id,
                style: GoogleFonts.cinzel(
                  fontSize: cat.id.length > 4 ? 8 : 10,
                  fontWeight: FontWeight.w800,
                  color: _P.numFg(dark),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat.titleRw,
                    style: GoogleFonts.lato(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _P.fg(dark),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${cat.hymns.length} indirimbo  •  #$first – #$last',
                    style: GoogleFonts.lato(fontSize: 11, color: _P.sub(dark)),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: _P.sub(dark), size: 20),
          ],
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  Search results                                                          ║
// ╚══════════════════════════════════════════════════════════════════════════╝
class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.results,
    required this.dark,
    required this.query,
  });
  final List<HymnResult> results;
  final bool dark;
  final String query;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 40, color: _P.sub(dark)),
            const SizedBox(height: 12),
            Text(
              'Nta ndirimbo yabonetse',
              style: GoogleFonts.lato(fontSize: 15, color: _P.sub(dark)),
            ),
            const SizedBox(height: 6),
            Text(
              'Gerageza nimero cyangwa ijambo ryo mu izina',
              style: GoogleFonts.lato(fontSize: 12, color: _P.sub(dark)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: results.length,
      separatorBuilder: (context, i) => Divider(height: 1, color: _P.divider(dark)),
      itemBuilder: (context, i) {
        final r = results[i];
        final String subtitle;
        final String? badge;
        switch (r.matchType) {
          case MatchType.lyrics:
            subtitle = r.lyricSnippet(query) ?? r.category.titleRw;
            badge    = 'Lyrics';
          case MatchType.category:
            subtitle = r.category.titleRw;
            badge    = 'Category';
          case MatchType.title:
            subtitle = r.category.titleRw;
            badge    = null;
          case MatchType.number:
            subtitle = r.category.titleRw;
            badge    = null;
        }
        return _HymnRow(
          hymn: r.hymn,
          subtitle: subtitle,
          badge: badge,
          dark: dark,
          query: r.matchType == MatchType.lyrics ? '' : query,
        );
      },
    );
  }
}

// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  Hymn list page (inside a category)                                      ║
// ╚══════════════════════════════════════════════════════════════════════════╝
class _HymnListPage extends StatefulWidget {
  const _HymnListPage({required this.cat, required this.dark});
  final HymnCategory cat;
  final bool dark;

  @override
  State<_HymnListPage> createState() => _HymnListPageState();
}

class _HymnListPageState extends State<_HymnListPage> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;
    final normQ = _query.toLowerCase();
    final hymns = _query.isEmpty
        ? widget.cat.hymns
        : widget.cat.hymns.where((h) {
            final disp  = HymnService.displayTitle(h).toLowerCase();
            return disp.contains(normQ) || '${h.number}'.contains(_query);
          }).toList();

    return Scaffold(
      backgroundColor: _P.bg(dark),
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_ios_new_rounded,
                        size: 20, color: _P.fg(dark)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.cat.titleRw,
                          style: GoogleFonts.lato(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _P.fg(dark),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${widget.cat.hymns.length} indirimbo',
                          style: GoogleFonts.lato(fontSize: 11, color: _P.sub(dark)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: _P.surface(dark),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _P.divider(dark)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  Icon(Icons.search_rounded, size: 18, color: _P.sub(dark)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: GoogleFonts.lato(fontSize: 13, color: _P.fg(dark)),
                      decoration: InputDecoration(
                        hintText: 'Shakisha muri aka gace…',
                        hintStyle: GoogleFonts.lato(fontSize: 12, color: _P.sub(dark)),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () { _ctrl.clear(); setState(() => _query = ''); },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.close_rounded, size: 16, color: _P.sub(dark)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: _P.divider(dark)),
          Expanded(
            child: hymns.isEmpty
                ? Center(
                    child: Text(
                      'Nta ndirimbo yabonetse',
                      style: GoogleFonts.lato(color: _P.sub(dark)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    itemCount: hymns.length,
                    separatorBuilder: (_, sx) =>
                        Divider(height: 1, color: _P.divider(dark)),
                    itemBuilder: (context, i) => _HymnRow(
                      hymn: hymns[i],
                      subtitle: '',
                      dark: dark,
                      query: _query,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  Hymn row (shared in list + search)                                      ║
// ╚══════════════════════════════════════════════════════════════════════════╝
class _HymnRow extends StatelessWidget {
  const _HymnRow({
    required this.hymn,
    required this.subtitle,
    required this.dark,
    required this.query,
    this.badge,
  });
  final Hymn hymn;
  final String subtitle;
  final bool dark;
  final String query;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final cleanTitle = HymnService.displayTitle(hymn);
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HymnDetailPage(hymn: hymn)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            // Number badge
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _P.numBg(dark),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${hymn.number}',
                style: GoogleFonts.cinzel(
                  fontSize: hymn.number >= 100 ? 10 : 13,
                  fontWeight: FontWeight.w800,
                  color: _P.numFg(dark),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _HighlightText(
                          text: cleanTitle,
                          query: query,
                          style: GoogleFonts.lato(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _P.fg(dark),
                          ),
                          highlightColor: _P.accent(dark),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _P.surface(dark),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: _P.divider(dark)),
                          ),
                          child: Text(
                            badge!,
                            style: GoogleFonts.lato(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: _P.sub(dark),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.lato(fontSize: 11, color: _P.sub(dark)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: _P.sub(dark), size: 18),
          ],
        ),
      ),
    );
  }
}

// ── Highlight matching text in search results ─────────────────────────────
class _HighlightText extends StatelessWidget {
  const _HighlightText({
    required this.text,
    required this.query,
    required this.style,
    required this.highlightColor,
  });
  final String text;
  final String query;
  final TextStyle style;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) { return Text(text, style: style); }
    final lower = text.toLowerCase();
    final idx   = lower.indexOf(query.toLowerCase());
    if (idx < 0) { return Text(text, style: style); }
    return Text.rich(TextSpan(children: [
      if (idx > 0) TextSpan(text: text.substring(0, idx), style: style),
      TextSpan(
        text: text.substring(idx, idx + query.length),
        style: style.copyWith(color: highlightColor, fontWeight: FontWeight.w800),
      ),
      if (idx + query.length < text.length)
        TextSpan(text: text.substring(idx + query.length), style: style),
    ]));
  }
}

// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  Hymn detail page                                                        ║
// ╚══════════════════════════════════════════════════════════════════════════╝
class HymnDetailPage extends StatefulWidget {
  const HymnDetailPage({super.key, required this.hymn});
  final Hymn hymn;

  @override
  State<HymnDetailPage> createState() => _HymnDetailPageState();
}

class _HymnDetailPageState extends State<HymnDetailPage> {
  double _fs = 16.0;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg   = _P.bg(dark);
    final fg   = _P.fg(dark);
    final sub  = _P.sub(dark);
    final div  = _P.divider(dark);
    final cleanTitle = HymnService.cleanTitle(widget.hymn.title);

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          // ── App bar ─────────────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: bg,
            foregroundColor: fg,
            elevation: 0,
            pinned: true,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: fg),
            ),
            title: Text(
              'Indirimbo N° ${widget.hymn.number}',
              style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.w600, color: sub),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.text_decrease_rounded, color: sub, size: 20),
                tooltip: 'Mienye',
                onPressed: () { if (_fs > 13) setState(() => _fs -= 1); },
              ),
              IconButton(
                icon: Icon(Icons.text_increase_rounded, color: sub, size: 20),
                tooltip: 'Nongera',
                onPressed: () { if (_fs < 26) setState(() => _fs += 1); },
              ),
              const SizedBox(width: 4),
            ],
          ),

          // ── Title block ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _P.numBg(dark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${widget.hymn.number}',
                          style: GoogleFonts.cinzel(
                            fontSize: widget.hymn.number >= 100 ? 13 : 16,
                            fontWeight: FontWeight.w800,
                            color: _P.numFg(dark),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          cleanTitle,
                          style: GoogleFonts.cinzel(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: fg,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.hymn.source != null || widget.hymn.tuneName != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (widget.hymn.source != null)
                          _Badge(
                            text: widget.hymn.source!.replaceAll('/', '').trim(),
                            dark: dark,
                          ),
                        if (widget.hymn.tuneName != null)
                          _Badge(text: widget.hymn.tuneName!, dark: dark, italic: true),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Divider(color: div),
                ],
              ),
            ),
          ),

          // ── Empty state ─────────────────────────────────────────────────
          if (widget.hymn.verses.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.music_note_rounded, size: 40, color: sub),
                    const SizedBox(height: 12),
                    Text(
                      'Inyandiko izashyirwa vuba',
                      style: GoogleFonts.lato(fontSize: 14, color: sub),
                    ),
                  ],
                ),
              ),
            ),

          // ── Lyrics panel ────────────────────────────────────────────────
          if (widget.hymn.verses.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 48),
                child: Container(
                  decoration: BoxDecoration(
                    color: _P.lyricsPanel(dark),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _P.lyricsBorder(dark), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: _P.lyricsShadow(dark),
                        blurRadius: 32,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Panel header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.music_note_rounded,
                                color: _P.lyricsDim(dark), size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'L Y R I C S',
                              style: GoogleFonts.cinzel(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: _P.lyricsDim(dark),
                                letterSpacing: 3,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${widget.hymn.verses.length}'
                              ' ${widget.hymn.verses.length == 1 ? "strophe" : "strophes"}',
                              style: GoogleFonts.lato(
                                fontSize: 11,
                                color: _P.lyricsWater(dark),
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Divider(color: _P.lyricsBorder(dark), height: 1, thickness: 1),

                      // Chorus
                      if (widget.hymn.chorus != null) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '♪',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: _P.lyricsWater(dark),
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'R E F R E I N',
                                      style: GoogleFonts.lato(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: _P.lyricsDim(dark),
                                        letterSpacing: 2.0,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      widget.hymn.chorus!,
                                      style: GoogleFonts.lato(
                                        fontSize: _fs,
                                        height: 2.1,
                                        color: _P.lyricsText(dark),
                                        fontStyle: FontStyle.italic,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Verses
                      ...widget.hymn.verses.asMap().entries.map((entry) {
                        final i = entry.key;
                        final v = entry.value;
                        final showDivider = i > 0 || widget.hymn.chorus != null;
                        final paragraphs = v.text
                            .split('\n\n')
                            .map((p) => p.trim())
                            .where((p) => p.isNotEmpty)
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showDivider)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                                child: Divider(
                                  color: _P.lyricsDivider(dark),
                                  height: 1,
                                  thickness: 1,
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(22, 24, 22, 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 28,
                                    child: Text(
                                      '${v.number}',
                                      style: GoogleFonts.cinzel(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                        color: _P.lyricsWater(dark),
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        for (int p = 0; p < paragraphs.length; p++) ...[
                                          if (p > 0) const SizedBox(height: 16),
                                          Text(
                                            paragraphs[p],
                                            style: GoogleFonts.lato(
                                              fontSize: _fs,
                                              height: 2.1,
                                              color: _P.lyricsText(dark),
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Badge chip ────────────────────────────────────────────────────────────
class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.dark, this.italic = false});
  final String text;
  final bool dark;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _P.surface(dark),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _P.divider(dark)),
      ),
      child: Text(
        text,
        style: GoogleFonts.lato(
          fontSize: 11,
          color: _P.sub(dark),
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Error widget ──────────────────────────────────────────────────────────
class _ErrorWidget extends StatelessWidget {
  const _ErrorWidget({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 40, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              'Habayeho ikosa mu gufungura indirimbo.',
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
