# demo/

A minimal example of what a `memory/` folder looks like after a few `/mem save` calls.

몇 번의 `/mem save` 호출 후 `memory/` 폴더가 어떻게 보이는지에 대한 최소 예시.

> Note: this is a sanitized example. In real projects, `memory/` is auto-registered in `.gitignore` so secrets/notes stay local.
>
> 실제 프로젝트에서는 `memory/`가 `.gitignore`에 자동 등록되어 비밀번호/메모가 로컬에만 머무릅니다.

## Structure

```
my-project/
└── memory/
    ├── README.md                  ← always-fresh index
    ├── 01-deployment.md           ← deployment flow
    ├── 02-auth-providers.md       ← OAuth setup notes
    └── 03-gotchas.md              ← repeated traps
```

Open `sample-memory/` to see the actual file contents.

`sample-memory/` 폴더를 열면 실제 파일 내용을 볼 수 있습니다.
