# 실제 사진 넣는 곳

그린 간판(임시)을 실제 사진으로 바꾸려면 여기에 `<항목id>.jpg`(png·heic도 됨)로 넣고 저장소 루트에서:

```
python3 tool/replace_photo.py --inbox --author "내 이름"
```

- 항목 id는 `content/entries/*.yaml`의 `- id:` 값(예: `bunsik`, `yakguk`).
- 직접 찍은 사진은 라이선스 `own`(기본). 다른 사람 사진은 한 장씩 `--license CC-BY-4.0 --author … --source-url …`로.
- 사진에 키워드가 또렷이 보여야 한다. 사람 얼굴·차 번호판은 흐리게.
- 처리한 파일은 `done/`으로 옮겨지고 앱 내장 팩이 다시 만들어진다. 확인 후 커밋.
- 앱에서는 카메라로 덱에 추가한 내 사진이 그 카드에 먼저 나온다(기기 안에서만).
