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
- フォルダ構成（src/ の下。画面の切り替えに Expo Router を使うと決めたら見直す）
  - screens/：画面（ログイン画面、ホーム画面など）。1画面1ファイル
  - components/：複数の画面で使い回す部品（ボタン、カードなど）
  - lib/：外部とつなぐ部品（supabase.ts など）
  - types/：型。database.ts は supabase gen types で生成して置く

## よくある失敗

## デザイン
- 見た目のルールは docs/design-rules.md、デザインのIssueの書き方は
docs/issue-rules.md にある。画面・部品・Figma・Issueに関わる作業では先に読むこと




（追記していく）
