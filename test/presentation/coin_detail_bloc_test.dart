import 'package:bloc_test/bloc_test.dart';
import 'package:crypto_tracker_app/core/utils/result.dart';
import 'package:crypto_tracker_app/domain/entities/coin_detail.dart';
import 'package:crypto_tracker_app/domain/entities/coin_summary.dart';
import 'package:crypto_tracker_app/domain/usecases/get_coin_detail_use_case.dart';
import 'package:crypto_tracker_app/domain/usecases/toggle_favorite_use_case.dart';
import 'package:crypto_tracker_app/domain/usecases/watch_favorite_ids_use_case.dart';
import 'package:crypto_tracker_app/presentation/coin_detail/bloc/coin_detail_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/stub_crypto_repository.dart';

void main() {
  late StubCryptoRepository repo;

  const summary = CoinSummary(
    id: 'eth',
    symbol: 'ETH',
    name: 'Ethereum',
    imageUrl: '',
    currentPriceUsd: 3000,
    priceChangePercentage24h: 1.2,
    marketCapUsd: 100,
    marketCapRank: 2,
  );

  setUp(() {
    repo = StubCryptoRepository(
      favoritesStream: Stream<Set<String>>.value(<String>{}),
    );
    repo.detailAnswer =
        (coinId, {forceRemote = false}) async => Ok(
          CoinDetail(
            summary: summary,
            descriptions: const {'en': 'Smart contracts platform'},
          ),
        );
  });

  CoinDetailBloc buildBloc() => CoinDetailBloc(
    coinId: 'eth',
    watchFavoriteIds: WatchFavoriteIdsUseCase(repo),
    getCoinDetailUseCase: GetCoinDetailUseCase(repo),
    toggleFavoriteUseCase: ToggleFavoriteUseCase(repo),
  );

  blocTest<CoinDetailBloc, CoinDetailState>(
    'loads detail on start',
    build: buildBloc,
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.isLoading, isFalse);
      expect(bloc.state.detail?.summary.symbol, 'ETH');
      expect(
        bloc.state.detail?.descriptionFor('en'),
        'Smart contracts platform',
      );
    },
  );
}
