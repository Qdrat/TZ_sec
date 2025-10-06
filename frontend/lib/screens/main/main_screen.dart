import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_button.dart';

class MainScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Главная'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authServiceProvider).logout();
              ref.invalidate(authStateProvider);
            },
          ),
        ],
      ),
      body: authState.when(
        data: (user) => _buildMainContent(context, user),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Ошибка: $error'),
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, user) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Приветствие
          _buildWelcomeSection(user),
          
          SizedBox(height: 32.h),
          
          // Основные функции
          _buildMainActions(context),
          
          SizedBox(height: 32.h),
          
          // Информация о приложении
          _buildAppInfo(context),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(user) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Добро пожаловать!',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          
          SizedBox(height: 8.h),
          
          Text(
            'Ремонт и чистка — как посылка',
            style: TextStyle(
              fontSize: 16.sp,
              color: AppColors.white.withOpacity(0.9),
            ),
          ),
          
          SizedBox(height: 16.h),
          
          Text(
            'Сдавайте технику и одежду в любом ПВЗ.\nЗабирайте там же через пару дней.',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Основные функции',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        
        SizedBox(height: 16.h),
        
        _buildActionCard(
          icon: Icons.add_circle_outline,
          title: 'Создать заказ',
          subtitle: 'Сдать технику или одежду в ремонт/чистку',
          onTap: () {
            // TODO: Переход к созданию заказа
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Функция в разработке')),
            );
          },
        ),
        
        SizedBox(height: 12.h),
        
        _buildActionCard(
          icon: Icons.list_alt,
          title: 'Мои заказы',
          subtitle: 'Отслеживайте статус ваших заказов',
          onTap: () {
            // TODO: Переход к списку заказов
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Функция в разработке')),
            );
          },
        ),
        
        SizedBox(height: 12.h),
        
        _buildActionCard(
          icon: Icons.location_on,
          title: 'Найти ПВЗ',
          subtitle: 'Поиск ближайших пунктов приема',
          onTap: () {
            // TODO: Переход к карте ПВЗ
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Функция в разработке')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                icon,
                size: 24.w,
                color: AppColors.primary,
              ),
            ),
            
            SizedBox(width: 16.w),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  
                  SizedBox(height: 4.h),
                  
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            
            Icon(
              Icons.arrow_forward_ios,
              size: 16.w,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 20.w,
                color: AppColors.accent,
              ),
              
              SizedBox(width: 8.w),
              
              Text(
                'О приложении',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 12.h),
          
          Text(
            'Сервис "Ремонт как посылка" позволяет сдавать технику и одежду в ремонт или чистку через сеть пунктов выдачи-заказа.',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
            ),
          ),
          
          SizedBox(height: 16.h),
          
          CustomButton(
            text: 'Узнать больше',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Функция в разработке')),
              );
            },
            backgroundColor: AppColors.accent,
            isOutlined: true,
          ),
        ],
      ),
    );
  }
}
