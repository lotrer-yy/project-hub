# 星夜画阵

用 Godot 4.7.2 打开本目录的 project.godot，按 F5。Web 试玩采用无多线程导出，需 WebGL 2 和 HTTP 服务。安装对应 Godot 导出模板后，创建 build 目录，运行 `godot --headless --export-release Web build/index.html`。

点击开始守护，在下方一笔描出怪物轮廓，松手结算。起点与方向不限，竖条也接受一条竖线。首次入场、变形或受击后都有 5 秒。右上角暂停。每次画错或超时扣一颗心，怪物保留形态。主角有 5 颗心。怪物接近后停在主角前方，不额外造成碰撞伤害。

第一波阶梯形，第二波缺角方形变竖条，第三波三角形变长方形再变圆形，随后两波混合练习。上半屏为俯视 X/Z 平面，Godot 2D 的 Y 对应场景 Z。下半屏用独立的屏幕坐标绘画。

本版按参考图近似绘制轮廓。game.gd 中的 actor 负责外观，WAVES 控制形态序列。shapes.gd 提供轮廓与手势比对。字体 night.otf 为 Noto Sans CJK SC 的中文子集，授权见 OFL.txt。新增文案需补字。

运行 `godot --headless --import` 后用 `godot --headless -s tests.gd` 检查回合逻辑。尚未接入微信小游戏运行环境或做真机验证。
