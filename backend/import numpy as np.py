import numpy as np
import matplotlib.pyplot as plt
from sklearn.datasets import make_regression
from statsmodels.nonparametric.smoothers_lowess import lowess

X, y = make_regression(n_samples=100, n_features=1, noise=20)

index = np.argsort(X[:, 0])

X = X[index]
y = y[index]

y_pred = lowess(y, X[:, 0], frac=0.3)

plt.scatter(X, y, color='blue', label='Data Points')

plt.plot(y_pred[:, 0], y_pred[:, 1],
         color='red', label='LWR Curve')

plt.title("Locally Weighted Regression")
plt.xlabel("X")
plt.ylabel("Y")

plt.legend()
plt.show()