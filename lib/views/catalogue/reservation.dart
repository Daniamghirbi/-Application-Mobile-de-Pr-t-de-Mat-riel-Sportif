import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

/// Ouvre le calendrier du matériel puis envoie la demande de prêt.
Future<void> reserverMateriel(BuildContext context, Materiel materiel) async {
  final cubit = context.read<EmpruntCubit>();
  final membre = context.read<AuthCubit>().state.membre!;
  try {
    final reserves = await cubit.joursReserves(materiel.id);
    if (!context.mounted) return;
    final aujourdhui = DateUtils.dateOnly(DateTime.now());
    final periode = await showDateRangePicker(
      context: context,
      firstDate: aujourdhui,
      lastDate: DateUtils.addDaysToDate(aujourdhui, 90),
      helpText: 'Dates du prêt (${Emprunt.dureeMaxJours} jours maximum)',
      selectableDayPredicate: (jour, _, _) => !reserves.contains(jourId(jour)),
    );
    if (periode == null) return;
    await cubit.reserver(materiel, membre, periode.start, periode.end);
    if (context.mounted) showNotice(context, 'Demande de prêt enregistrée.');
  } catch (error) {
    if (context.mounted) showNotice(context, AuthCubit.messageFor(error));
  }
}
