/*
Copyright 2026.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

package controller

import (
	"context"

	corev1 "k8s.io/api/core/v1"
	apierrors "k8s.io/apimachinery/pkg/api/errors"
	"k8s.io/apimachinery/pkg/api/resource"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/apimachinery/pkg/runtime"
	ctrl "sigs.k8s.io/controller-runtime"
	"sigs.k8s.io/controller-runtime/pkg/client"
	"sigs.k8s.io/controller-runtime/pkg/log"

	examplev1 "database-operator/api/v1"
)

// DatabaseReconciler reconciles a Database object
type DatabaseReconciler struct {
	client.Client
	Scheme *runtime.Scheme
}

// +kubebuilder:rbac:groups=example.example.com,resources=databases,verbs=get;list;watch;create;update;patch;delete
// +kubebuilder:rbac:groups=example.example.com,resources=databases/status,verbs=get;update;patch
// +kubebuilder:rbac:groups=example.example.com,resources=databases/finalizers,verbs=update
// +kubebuilder:rbac:groups="",resources=pods,verbs=get;list;watch;create;update;patch;delete

// Reconcile is part of the main kubernetes reconciliation loop which aims to
// move the current state of the cluster closer to the desired state.
//
// For more details, check Reconcile and its Result here:
// - https://pkg.go.dev/sigs.k8s.io/controller-runtime@v0.21.0/pkg/reconcile
func (r *DatabaseReconciler) Reconcile(ctx context.Context, req ctrl.Request) (ctrl.Result, error) {
	logger := log.FromContext(ctx)

	// Получаем объект Database
	database := &examplev1.Database{}
	if err := r.Get(ctx, req.NamespacedName, database); err != nil {
		if apierrors.IsNotFound(err) {
			// Database удален, проверяем и удаляем Pod если существует
			logger.Info("Database удален, проверяем Pod для удаления", "name", req.Name, "namespace", req.Namespace)

			pod := &corev1.Pod{
				ObjectMeta: metav1.ObjectMeta{
					Name:      req.Name,
					Namespace: req.Namespace,
				},
			}

			if err := r.Get(ctx, client.ObjectKeyFromObject(pod), pod); err != nil {
				if apierrors.IsNotFound(err) {
					// Pod уже удален, ничего делать не нужно
					return ctrl.Result{}, nil
				}
				return ctrl.Result{}, err
			}

			// Удаляем Pod
			if err := r.Delete(ctx, pod); err != nil {
				logger.Error(err, "Ошибка при удалении Pod", "name", req.Name)
				return ctrl.Result{}, err
			}
			logger.Info("Pod успешно удален", "name", req.Name)
			return ctrl.Result{}, nil
		}
		logger.Error(err, "Ошибка при получении Database")
		return ctrl.Result{}, err
	}

	// Database существует, проверяем наличие Pod
	pod := &corev1.Pod{}
	podKey := client.ObjectKey{
		Name:      database.Name,
		Namespace: database.Namespace,
	}

	if err := r.Get(ctx, podKey, pod); err != nil {
		if apierrors.IsNotFound(err) {
			// Pod не существует, создаем его
			logger.Info("Создаем Pod для Database", "name", database.Name, "namespace", database.Namespace)

			pod = r.createPodForDatabase(database)

			// Устанавливаем owner reference для автоматического удаления Pod при удалении Database
			if err := ctrl.SetControllerReference(database, pod, r.Scheme); err != nil {
				logger.Error(err, "Ошибка при установке owner reference")
				return ctrl.Result{}, err
			}

			if err := r.Create(ctx, pod); err != nil {
				logger.Error(err, "Ошибка при создании Pod")
				return ctrl.Result{}, err
			}

			logger.Info("Pod успешно создан", "name", pod.Name)

			// Обновляем статус Database
			database.Status.Phase = "Running"
			if err := r.Status().Update(ctx, database); err != nil {
				logger.Error(err, "Ошибка при обновлении статуса Database")
				return ctrl.Result{}, err
			}

			return ctrl.Result{}, nil
		}
		logger.Error(err, "Ошибка при получении Pod")
		return ctrl.Result{}, err
	}

	// Pod существует, проверяем его состояние
	logger.V(1).Info("Pod уже существует", "name", pod.Name, "phase", pod.Status.Phase)

	// Обновляем статус Database на основе состояния Pod
	if pod.Status.Phase == corev1.PodRunning {
		database.Status.Phase = "Running"
	} else if pod.Status.Phase == corev1.PodPending {
		database.Status.Phase = "Creating"
	} else if pod.Status.Phase == corev1.PodFailed {
		database.Status.Phase = "Failed"
	}

	if err := r.Status().Update(ctx, database); err != nil {
		logger.Error(err, "Ошибка при обновлении статуса Database")
		return ctrl.Result{}, err
	}

	return ctrl.Result{}, nil
}

// createPodForDatabase создает Pod для Database
func (r *DatabaseReconciler) createPodForDatabase(database *examplev1.Database) *corev1.Pod {
	labels := map[string]string{
		"app":        "database",
		"database":   database.Name,
		"managed-by": "database-operator",
	}

	return &corev1.Pod{
		ObjectMeta: metav1.ObjectMeta{
			Name:      database.Name,
			Namespace: database.Namespace,
			Labels:    labels,
		},
		Spec: corev1.PodSpec{
			Containers: []corev1.Container{
				{
					Name:  "database",
					Image: "postgres:" + database.Spec.Version,
					Env: []corev1.EnvVar{
						{
							Name:  "POSTGRES_DB",
							Value: database.Name,
						},
						{
							Name:  "POSTGRES_PASSWORD",
							Value: "postgres",
						},
					},
					Resources: corev1.ResourceRequirements{
						Requests: corev1.ResourceList{
							corev1.ResourceCPU:    resource.MustParse("100m"),
							corev1.ResourceMemory: resource.MustParse("128Mi"),
						},
						Limits: corev1.ResourceList{
							corev1.ResourceCPU:    resource.MustParse("500m"),
							corev1.ResourceMemory: resource.MustParse("512Mi"),
						},
					},
					LivenessProbe: &corev1.Probe{
						ProbeHandler: corev1.ProbeHandler{
							Exec: &corev1.ExecAction{
								Command: []string{
									"pg_isready",
									"-U", "postgres",
									"-d", database.Name,
								},
							},
						},
						InitialDelaySeconds: 30,
						PeriodSeconds:       10,
						TimeoutSeconds:      5,
						FailureThreshold:    3,
					},
					ReadinessProbe: &corev1.Probe{
						ProbeHandler: corev1.ProbeHandler{
							Exec: &corev1.ExecAction{
								Command: []string{
									"pg_isready",
									"-U", "postgres",
									"-d", database.Name,
								},
							},
						},
						InitialDelaySeconds: 5,
						PeriodSeconds:       5,
						TimeoutSeconds:      3,
						FailureThreshold:    3,
					},
				},
			},
			RestartPolicy: corev1.RestartPolicyAlways,
		},
	}
}

// SetupWithManager sets up the controller with the Manager.
func (r *DatabaseReconciler) SetupWithManager(mgr ctrl.Manager) error {
	return ctrl.NewControllerManagedBy(mgr).
		For(&examplev1.Database{}).
		Named("database").
		Complete(r)
}
