import 'package:flutter/material.dart';

import '../../app/theme.dart';

enum LeadStatus {
  fresh('NEW', 'Yeni'),
  contacted('CONTACTED', 'İletişime geçildi'),
  qualified('QUALIFIED', 'Nitelikli'),
  proposal('PROPOSAL', 'Teklif'),
  won('WON', 'Kazanıldı'),
  lost('LOST', 'Kaybedildi');

  const LeadStatus(this.code, this.label);
  final String code, label;
}

const leadColors = {
  LeadStatus.fresh: AppTheme.lime,
  LeadStatus.contacted: Color(0xffa499ff),
  LeadStatus.qualified: Color(0xff75cfff),
  LeadStatus.proposal: Color(0xffffc872),
  LeadStatus.won: Color(0xff48d9a6),
  LeadStatus.lost: Color(0xffff8888),
};
