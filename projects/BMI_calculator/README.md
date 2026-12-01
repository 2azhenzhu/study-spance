# BMI Calculator 学习项目

> 来源：pyBegin 项目库 · [Mrinank-Bhowmick/python-beginner-projects → projects/BMI_calculator](https://github.com/Mrinank-Bhowmick/python-beginner-projects/tree/main/projects/BMI_calculator)
> 贡献者：[@sudipg4112001](https://github.com/sudipg4112001)
> 在线体验：<https://pybegin.pages.dev/projects/bmi/>
> 代码规模：约 81 行 · 纯 Python 入门项目

## 一句话说明

根据用户输入的身高（米）与体重（千克）计算 BMI（身体质量指数），对照参考表输出「偏瘦 / 正常 / 超重 / 肥胖」分级，并用 `tabulate` 在终端打印美化后的参考表。

## 目录结构

```
projects/BMI_calculator/
├── README.md                # 项目总览（本文件）
├── .gitignore               # Python 项目通用忽略规则
├── docs/                    # 学习文档
│   ├── 01-项目总结.md        # 项目是什么、技术栈、优缺点
│   ├── 02-学习步骤.md        # 从跑通到重构的分阶段学习路径
│   ├── 03-学习提纲.md        # 知识提纲（可当复习清单）
│   └── 04-实现步骤.md        # 从零实现 + 运行验证
├── src/                     # 源码
│   ├── bmi_calculator.py    # 主程序（原 BMI calculator.py）
│   └── bmi.csv              # 参考分级表数据
├── tests/                   # 单元测试目录（预留，练习用）
└── assets/                  # 截图、图表等素材（预留）
```

> 说明：原项目文件名带空格 `BMI calculator.py`，此处按工程规范改为 `bmi_calculator.py`；`bmi.csv` 放在脚本同目录，保证 `python bmi_calculator.py` 可直接运行。

## 快速开始

```bash
# 1. 安装依赖（仅一个第三方库）
pip install tabulate

# 2. 进入源码目录并运行
cd projects/BMI_calculator/src
python bmi_calculator.py
```

按提示输入身高、体重即可：

```
Enter your height in meters: 1.75
Enter your weight in kilograms: 68
Your BMI is 22.2, you have a normal weight.
```

## 文档导航

- [01 项目总结](docs/01-项目总结.md)：项目定位、技术栈、代码结构、亮点与不足
- [02 学习步骤](docs/02-学习步骤.md)：8 个阶段，从跑通 → 精读 → 重构 → 工程化
- [03 学习提纲](docs/03-学习提纲.md)：结构化知识清单，用于复习与自测
- [04 实现步骤](docs/04-实现步骤.md)：从零写代码 + 运行验证的完整流程

## 核心公式

$$
\mathrm{BMI} = \frac{\text{体重(kg)}}{\text{身高(m)}^2}
$$
