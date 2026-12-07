# -*- coding: utf-8 -*-
"""前置部分（题目 / 摘要 / 关键词）与第 1、2 章正文。"""

TITLE_CN = "基于SpringBoot+Vue+Android的个性化健身管理系统设计与实现"
TITLE_EN = ("Design and Implementation of a Personalized Fitness Management System "
            "Based on Spring Boot, Vue and Android")

ABSTRACT_CN = (
    "随着全民健身意识的提升，健身类应用已成为普通人管理身材与体能的重要工具，但现有产品多以课程视频和运动记录为主，"
    "训练计划难以贴合个人身体条件。针对这一问题，本文设计并实现了一套个性化健身管理系统。"
    "系统采用前后端分离架构，后端基于Spring Boot与MySQL实现业务接口，管理端与教练端使用Vue 3开发，"
    "移动端使用Kotlin与Jetpack Compose，围绕身体数据采集、训练计划生成、每日打卡与周期复测构建训练闭环。"
    "在推荐策略上，系统从身体数据中提取主目标、体能等级、重点部位、伤病禁忌与场地器械限制五个要素，"
    "按伤病排除、场地器械排除、难度排除三步从动作库中筛选动作，并生成组数、次数与间歇，"
    "同时把推荐依据写入推荐记录，保证推荐结果可解释、可复现。测试结果表明，系统能够稳定完成建档、推荐、打卡与统计的全过程，"
    "推荐结果与用户的伤病及环境限制一致，达到了预期的设计目标。"
)

KEYWORDS_CN = "个性化健身；训练计划推荐；Spring Boot；Vue；Android"

ABSTRACT_EN = (
    "With the growth of national fitness awareness, fitness applications have become important tools for managing body shape "
    "and physical capacity. However, most products focus on course videos and simple logging, so training plans are hard to fit "
    "individual conditions. This paper designs and implements a personalized fitness management system. The system adopts a "
    "front-end and back-end separated architecture: the back end is built on Spring Boot with MySQL, the administration and "
    "coach portals use Vue 3, and the mobile client uses Kotlin and Jetpack Compose, forming a loop of body data collection, "
    "plan generation, daily check-in and periodic re-measurement. For recommendation, five factors are extracted from the "
    "profile, namely primary goal, fitness level, focus parts, injury contraindications and site or equipment limits, and a "
    "three-step exclusion method filters the exercise library and generates sets, repetitions and rest intervals, while the "
    "recommendation evidence is written into a log so that results remain explainable. Tests show that the system completes the "
    "whole process of profile building, recommendation, check-in and statistics stably, and that recommendation results are "
    "consistent with user injuries and environment limits."
)

KEYWORDS_EN = "personalized fitness; training plan recommendation; Spring Boot; Vue; Android"

BLOCKS = [
    ("h1", "1 绪论"),
    ("h2", "1.1 课题背景"),
    ("p", "《“健康中国2030”规划纲要》与“全民健身”战略推进以来，运动健身成了日常需求，健身类应用也成为运动健康的主要入口。"
          "但普通人开始训练时常见三个问题：不清楚自己的体能基础适合多大强度，练轻了没效果、练重了容易受伤；"
          "拿到的计划面向所有人，没考虑重点部位、可支配时间和场地器械；练完没有评价，身体数据与计划之间也没建立联系。"),
    ("p", "技术上前后端分离、移动端原生开发与关系型数据库都已成熟：Spring Boot能较快搭出接口，Vue 3适合做管理界面，"
          "Android在定位与计时上更稳定。本文因此选择“个性化健身管理系统”作为课题，"
          "重点解决计划如何贴合个人条件、训练过程如何被记录与反馈。"),
    ("h2", "1.2 目的及意义"),
    ("p", "本课题实现一套面向普通用户的个性化健身管理系统，把“身体数据—训练计划—每日打卡—周期复测”串成闭环："
          "首次使用填一份建档问卷，系统据此从动作库筛选动作、生成四周计划；按天打卡统计完成度与连续天数；"
          "重录身体数据后重算评分并调整难度。"),
    ("p", "意义在应用与工程两处。应用上，把原本靠教练经验的排计划过程规则化，没有专业指导的人也能拿到强度适中、"
          "避开禁忌动作的安排。工程上，计划不是后台配好的模板，而是按统一规则实时生成，"
          "能说清为什么选这些动作、为什么排除那些动作。与商业应用相比，本系统不追求课程数量，"
          "重点在推荐逻辑与训练闭环是否完整。"),
    ("h2", "1.3 研究现状"),
    ("p", "国外应用起步早。Strong、Fitbod训练库完整，能按历史数据推荐重量与组数；Nike Training Club等以视频课程为主，"
          "高级功能多需付费。其计划多由内容团队预先编排，个性化只体现在难度分级。"),
    ("p", "国内以Keep、薄荷健康、咕咚为代表。成康等对比主流健身APP后指出，功能不断扩张但界面臃肿、广告多、"
          "关键计划需付费[14]；梁清清用KANO模型分析需求，认为“个性化计划”与“简洁记录”尚未被满足[8]；"
          "娄有全主张个性化应建立在身体数据与训练记录的积累上[15]。"),
    ("p", "移动端实现已有不少：于冰融用姿态识别实时纠正动作[1]；唐文龙等讨论运动数据的采集、存储与展示[2]；"
          "肖利把体能与形态测评搬到手机端[3]；张向阳的户外运动APP验证了定位与轨迹记录[4]；"
          "姚佳旭把记录与统计迁移到手机端[13]；田翔宇用小程序管理大学生体测数据[9]。"
          "刘上元等发现Keep课程能改善中职学生体质[7]，施晓红等发现运动APP影响高校学生运动习惯[10]，"
          "都说明“有计划的推送”比“自由记录”更容易坚持。"),
    ("p", "工程上，朱敏等用SpringBoot整合SSM完成健身管理平台[5]，桑冉航等实现健身房管理系统[11]，"
          "袁江琛解决教练排期与预约冲突[6]；胡荣等总结前后端分离要点[16]，贾文强等把Spring Boot与Vue结合[17]，"
          "吕志强讨论Vue前端的组件划分[12]。"),
    ("p", "现有工作有两处不足：多数系统把计划当作人工配置，与身体数据只有粗粒度关联，伤病、场地与器械难以体现；"
          "各类数据分散在不同模块，缺少“录入—推荐—打卡—复测”的闭环，推荐结果也说不清依据。本文即针对这两点。"),

    ("h1", "2 相关技术简介"),
    ("h2", "2.1 Spring Boot框架"),
    ("p", "Spring Boot是在Spring基础上发展的快速开发框架，核心思想是“约定优于配置”，通过自动配置推断组件、"
          "通过起步依赖打包常用依赖、以内嵌容器让应用独立运行。本系统后端基于Spring Boot 3.5.8构建，"
          "用依赖注入分离控制层、业务层与数据访问层，参数校验与异常处理由框架统一接管。"),
    ("h2", "2.2 Vue 3与Element Plus"),
    ("p", "Vue是构建用户界面的渐进式框架，Vue 3的组合式API把同一逻辑的状态与副作用集中组织，"
          "单文件组件把模板、脚本与样式封装在一起。管理端与教练端使用Vue 3与Vite构建，控件来自Element Plus，"
          "图表由ECharts绘制，路由守卫依据令牌与角色隔离两类页面。"),
    ("h2", "2.3 Android与Jetpack Compose"),
    ("p", "移动端采用Kotlin与Jetpack Compose开发。Compose以可组合函数描述界面，状态变化时只重组受影响部分；"
          "网络层使用Retrofit与OkHttp并统一附加令牌；状态由ViewModel配合StateFlow管理，"
          "运动记录借助前台服务与定位在后台持续采集轨迹。"),
    ("h2", "2.4 MyBatis-Plus与MySQL数据库"),
    ("p", "MyBatis-Plus提供通用Mapper、条件构造器与逻辑删除等能力，常规单表操作无需编写SQL，主键由雪花算法生成。"
          "MySQL 8负责数据存储，字符集为utf8mb4，表结构遵循第三范式；打卡表对用户、计划明细与训练日期建立唯一键，"
          "从数据库层面保证同一任务当天只能打卡一次。"),
    ("h2", "2.5 JWT与Spring Security"),
    ("p", "JWT是无状态令牌规范，由头部、载荷与签名组成，客户端在认证头中携带、服务端验签即可识别身份，无需保存会话。"
          "系统以Spring Security搭建认证体系，自定义JWT过滤器在请求进入控制器前写入安全上下文，"
          "接口按USER、COACH、ADMIN角色授权，认证失败与越权分别返回401与403。"),
]