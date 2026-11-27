import 'package:flutter/material.dart';

import '../../app/settings.dart';
import '../../presentation/theme.dart';
import '../definition.dart';
import 'engine/model.dart';
import 'network.dart';
import 'rules.dart';
import 'session_page.dart';
import 'settings.dart';

/// Игра «Шашки» в каталоге. Карточка, правила, настройки и точка входа в партию
/// — всё здесь; главное окно, список игр, лобби и звук общие.
final checkersGame = GameDefinition(
  id: checkersGameId,
  title: 'Шашки',
  tagline: 'Бей по диагонали и доходи до дамки',
  icon: Icons.grid_view_rounded,
  accent: purple,
  rules: checkersRules,
  settings: checkersSettings,
  // Кнопка «Играть» на карточке и сетевое лобби ведут сюда. Когда друг уже
  // подключился, [network] заполнен и партия сразу открывается по сети.
  start: (context, settings, {network}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CheckersEntryPage(settings: settings, network: network),
      ),
    );
  },
  options: checkersOptions,
  parseOptions: checkersParseOptions,
  validateMove: checkersValidateMove,
  // Хост выбирает цвет жеребьёвкой (ладошки) перед созданием сетевой игры.
  // Выбор сохраняется в настройках и читается здесь — попадает в рукопожатие.
  hostSide: (settings) => settings.gameString(
    checkersGameId,
    checkersHostSideKey,
    'white',
  ),
  // Перед сетевым лобби хост выбирает вариант шашек, а потом играет в
  // жеребьёвку (GuessPage) — определяет, кем будет играть (белые или чёрные).
  // Результат сохраняется в настройках и уезжает в рукопожатие через hostSide.
  preNetwork: (context, settings) async {
    // Шаг 1: выбор варианта.
    final variant = await Navigator.of(context).push<GameVariant>(
      MaterialPageRoute<GameVariant>(
        builder: (_) =>
            CheckersVariantPage(settings: settings, forNetwork: true),
      ),
    );
    if (!context.mounted || variant == null) return;
    await settings.setGameString(
      checkersGameId,
      checkersVariantKey,
      variantKey(variant),
    );
    // Шаг 2: жеребьёвка цвета — как в оригинале.
    if (!context.mounted) return;
    final side = await Navigator.of(context).push<Side>(
      MaterialPageRoute<Side>(
        builder: (_) => GuessPage(settings: settings),
      ),
    );
    if (side == null) return;
    await settings.setGameString(
      checkersGameId,
      checkersHostSideKey,
      side == Side.white ? 'white' : 'black',
    );
  },
);
