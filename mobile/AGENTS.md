# mobile（React Native ＋ TypeScript）

ルートの AGENTS.md に加えて、mobile/ で作業するときの決まり。

## コマンド（実際のものに合わせて直す）

- 起動：npx expo start（Expo を使っている場合）
- 型チェック：npx tsc --noEmit
- lint：npx eslint .
- テスト：npm test

変更したら、型チェックと lint を通してから終わる。

## 決まり

- any は使わない。型が分からないときは unknown にして絞り込む
- Supabase へのアクセスは src/lib/supabase.ts のクライアントだけを使う。画面から直接 createClient しない
- DB の型は supabase gen types で生成した src/types/database.ts を使う。手で書かない
- アプリに入れてよい鍵は Supabase の URL と anon key だけ（Expo なら EXPO_PUBLIC_ で始まる環境変数）
- 画面は関数コンポーネントで書く。1ファイルが200行を超えたら部品に分ける
- データを取る画面は「読み込み中・空・エラー」の3つの状態を必ず作る
- フォルダ構成：（実際の構成を書く）

## よくある失敗

（追記していく）
